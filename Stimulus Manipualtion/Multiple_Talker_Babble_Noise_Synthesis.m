
%% AUTOMATIC 8-TALKER BABBLE GENERATOR

clear; clc;
rng(42);  % Reproducibility

%% 1. PARAMETERS

inputFolder = '/Users/zhaolinyang/Desktop/Babble Noise Raw Material';
outputFile = '/Users/zhaolinyang/Desktop/Noise(multiple_talker)/8_talker_babble.wav';

Fs = 44100;           % Common sampling rate
durationSec = [];     % [] = shortest recording
                      % Or specify length, e.g., 30 seconds

outputRMS = 0.10;     % Desired overall babble RMS
crossfadeMs = 20;     % Crossfade for repeated recordings

%% Find all FLAC and WAV recordings in subfolders

filesFLAC = dir(fullfile(inputFolder, '**', '*.flac'));
filesWAV  = dir(fullfile(inputFolder, '**', '*.wav'));

files = [filesFLAC; filesWAV];

assert(numel(files) == 6, ...
    'Exactly 8 audio files are required.');

fprintf('Found %d talker recordings.\n', numel(files));
%% 

for k = 1:8

    path = fullfile(files(k).folder, files(k).name);

    [x, originalFs] = audioread(path);

    % Stereo to mono
    x = mean(x, 2);

    % Resample to common frequency
    if originalFs ~= Fs
        x = resample(x, Fs, originalFs);
    end

    % Remove DC offset
    x = x - mean(x);

    % Identify active speech using 20-ms RMS envelope
    envelope = sqrt(movmean(x.^2, ...
        max(1, round(0.020 * Fs))));

    threshold = max(envelope) * 10^(-35/20);

    active = find(envelope > threshold);

    if isempty(active)
        error('No active speech in %s', files(k).name);
    end

    % Trim leading/trailing silence
    margin = round(0.03 * Fs);

    first = max(1, active(1)-margin);
    last = min(length(x), active(end)+margin);

    x = x(first:last);

    talkers{k} = x;
    lengths(k) = length(x);

    fprintf('Talker %d loaded: %.2f seconds\n', ...
        k, lengths(k)/Fs);

end

%% 3. AUTOMATIC DURATION MATCHING

if isempty(durationSec)
    % Default: longest duration without repetition
    N = min(lengths);
else
    N = round(durationSec * Fs);
end

assert(N > 0, 'Output duration must be positive.');

fprintf('\nOutput duration: %.2f seconds\n', N/Fs);

%% 4. GENERATE MULTI-TALKER BABBLE

babble = zeros(N,1);

for k = 1:8

    x = talkers{k};

    % Match recording length to desired duration
    x = matchDuration(x, N, Fs, crossfadeMs);

    % Remove DC offset
    x = x - mean(x);

    % Equalize RMS over active speech
    envelope = sqrt(movmean(x.^2, ...
        max(1, round(0.020 * Fs))));

    active = envelope > ...
        max(envelope) * 10^(-35/20);

    xRMS = sqrt(mean(x(active).^2));

    if xRMS < 1e-10
        error('Talker %d has insufficient speech.', k);
    end

    x = x / xRMS;

    % Sum eight independent voices
    babble = babble + x / sqrt(8);

end

%% 5. FINAL NORMALIZATION

% Remove DC offset
babble = babble - mean(babble);

% Short onset/offset fades
fadeN = min(round(0.01 * Fs), floor(N/2));

if fadeN > 1
    fadeIn = sin(linspace(0, pi/2, fadeN)').^2;

    babble(1:fadeN) = ...
        babble(1:fadeN) .* fadeIn;

    babble(end-fadeN+1:end) = ...
        babble(end-fadeN+1:end) .* flipud(fadeIn);
end

% Normalize overall RMS
currentRMS = sqrt(mean(babble.^2));

babble = babble * (outputRMS / currentRMS);

% Prevent clipping
peak = max(abs(babble));

if peak > 0.98
    babble = babble * (0.98 / peak);
end

%% 6. EXPORT

audiowrite(outputFile, babble, Fs, ...
    'BitsPerSample', 24);

fprintf('\nBabble generated successfully.\n');
fprintf('Duration: %.2f sec\n', length(babble)/Fs);
fprintf('Sampling rate: %d Hz\n', Fs);
fprintf('Final RMS: %.4f\n', sqrt(mean(babble.^2)));
fprintf('Peak amplitude: %.4f\n', max(abs(babble)));

% Listen
soundsc(babble, Fs);

%% ===== HELPER FUNCTION =====

function y = matchDuration(x, N, Fs, crossfadeMs)

    L = length(x);

    % If long enough, select random continuous segment
    if L >= N
        startIndex = randi(L-N+1);
        y = x(startIndex:startIndex+N-1);
        return;
    end

    % Otherwise repeat with crossfades
    overlap = min(round(crossfadeMs/1000*Fs), ...
                  floor(L/4));

    if overlap < 2
        error('Recording is too short for crossfade.');
    end

    y = x;

    u = linspace(0,1,overlap)';
    fadeIn = sin(pi/2*u).^2;
    fadeOut = 1-fadeIn;

    while length(y) < N

        y(end-overlap+1:end) = ...
            y(end-overlap+1:end).*fadeOut + ...
            x(1:overlap).*fadeIn;

        y = [y; x(overlap+1:end)];

    end

    y = y(1:N);

end