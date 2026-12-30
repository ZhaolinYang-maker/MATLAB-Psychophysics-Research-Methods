
function [xn,fs,resc] = mix_together(signal_file,noise_file,SNR,out_file)
% Defining a function in mix_together for later directly calling
% The function receives input of 
% signal (auditory track; the auditory target track), 
% noise_file(background noise auditory track; Here, Synthesized babble noise), 
% SNR (levels of customized SNR, or vector including multiple SNR levels)
% out_file (the location where the output of function stores with specified file names

% PSYC484D - Speech + Babble Noise Mixing
% Speech RMS held constant across SNR conditions

RMS = @(z) sqrt(mean(z(:).^2));
% Define an anonymous function and store it in the variable 'RMS'.
% Once defined, RMS(x) can be directly called to calculate the Root Mean Square.
% (Here, 'x' represents the raw audio waveform data of a specific track）
% Simply, the RMS(x) receive inputs as specific auditory track
% It returns a mathematical index quantifying the average acoustic energy of the auditory track 
% Defining a function RMS(x) returing a indicator meaning this specific audio file's raw acoustic energy
% Normalization/standardization target requires a fixed acoustic energy 
% Then, having target acoustic energy and  audio file original acoustic energy, a factor can be computed
% to adjust acoustic energy of the audio file to target acoustic energy

%% 1. Read files
[x,fs] = audioread(signal_file); % [x, fs] where x is the waveform data, fs means sampling rate of the auditory information track
[n,fs_n] = audioread(noise_file); % [n, fs_n] where n is the waveform data, fs_n means sampling rate of the background  noise 
% [] used for extraction of audio data and sampling rate from selected input auditory files (signal or noise_file)

%% 2. Match sampling rate
if fs_n ~= fs % when sampling rate of auditory background noise is unequal to that of auditory signal
    n = resample(n,fs,fs_n); 
end % all auditory signal tracks fs and fs_n are compared and checked
% for any fs, fs = fs_n == 44100Hz; No need for matching processing

%% 3. Match channels
if size(x,2)==1 && size(n,2)>1
    n = mean(n,2);
elseif size(x,2)==2 && size(n,2)==1
    n = [n n];
end

%% 4. Match duration
if size(n,1)<size(x,1)
    n = repmat(n,ceil(size(x,1)/size(n,1)),1);
end

start = randi(size(n,1)-size(x,1)+1);
n = n(start:start+size(x,1)-1,:);

%% 5. Normalization Processing  
target_normalized_RMS = 0.01; % Target normalized RMS for noise and auditory target track
% target normalized RMS means normalization processing for equalization:
% Equalizing the RMS of the auditory information and background noise 
% TO this target normalized RMS value

% (1) Normalization Processing of Auditory Signal to Target RMS
x = x / RMS(x) * target_normalized_RMS; % Acoustic energy normalization
% RMS(x) computes the raw acoustic energy (a scalar value) of the selected auditory track (x).
% Dividing x by RMS(x) scales the current audio so its energy becomes exactly 1.
% Multiplying by the target index (target_normalized_RMS) ensures the final RMS(x) equals target RMS.
% 

% (2) Normalization Processing of Auditory Noise to Target RMS
targetNoiseRMS = target_normalized_RMS * 10^(-SNR/20);

n = n / RMS(n) * targetNoiseRMS; % Noise normalization

%% 6. Mix speech and noise
xn = x + n;

%% 7. Check for clipping
peak = max(abs(xn(:)));

if peak >= 0.99
    error(['Peak = %.4f. Reduce speechRMS for ALL ' ...
        'stimuli and regenerate.'],peak);
end

% No individual rescaling applied
resc = false;

%% 8. Verify achieved SNR
actualSNR = 20*log10(RMS(x)/RMS(n));

fprintf('Target SNR: %.2f dB\n',SNR);
fprintf('Actual SNR: %.2f dB\n',actualSNR);
fprintf('Speech RMS: %.4f\n',RMS(x));
fprintf('Peak amplitude: %.4f\n',peak);

%% 9. Save output
out_folder = fileparts(out_file);

if ~isempty(out_folder) && ~isfolder(out_folder)
    mkdir(out_folder);
end

audiowrite(out_file,xn,fs);

fprintf('Saved to: %s\n',out_file);

end
