
%% Batch Auditory SNR Processing
% Uses the original mix_together.m

clear; clc;

%% 1. Locate original mixing function

scriptFolder = fileparts(mfilename('fullpath'));
% Directory in which the MATLAB script is located

addpath(scriptFolder);
% NOTICE normally, mix_together.m and batch_mix.m should be located
% in the same folder when downloaded from the repository.
% However, if MATLAB fails to locate mix_together.m,
% please place it in the same folder as batch_mix.m.


%% 2. Original auditory stimulus folder

rootFolder = fullfile(scriptFolder, 'Original_A');
% Users should create a folder named 'Original_A'
% containing the original auditory stimuli.

%% 3. Output folder

outputFolder = fullfile(scriptFolder, 'Processed_A');

if ~isfolder(outputFolder)
    mkdir(outputFolder);
end
% MATLAB automatically creates the output folder
% if it does not already exist.

%% 4. Choose babble noise ONCE
% Choose the babble noise file 
% that you may just synthesize use Multiple_Taer_Babble_Noise_Synthesis.m file

% Select synthesized babble noise file
[noiseName, noisePath] = uigetfile('*.wav', ...
    'Select Babble Noise'); 
% After selection the specific file, the output will be separated to two
% parts and stored; 
% (1); noiseName as the babble-noise file name
% (2); noisePath as the file path of the file

noise_file = fullfile(noisePath, noiseName); 
% Fullfile subsequently combine 

%% 5. Experiment parameters

% Total auditory files needed for processing
actors = 1:3; % Total number of actor

emotions = {'SAD', 'FEAR'}; % Emotion categories
% NOTICE: Emotion labels are included here because the original
% auditory stimuli were designed for emotion recognition research.
%
% For other research purposes, such as language comprehension,
% emotion labels may be replaced with other stimulus categories
% (e.g., words expressed by the actors).
%
% Alternatively, this parameter and its corresponding for-loop
% may be removed if no such categorical distinction is required.
% In this case, the corresponding file naming and file number
% calculation should also be adjusted.

SNRs = [0 -5 -10 -15]; % SNR levels 

sentences = 1:2; % Number of sentences each actor will emotionally express given one emotion
% Number or IDs of sentences expressed by each actor
% under each emotion condition.
%
% For other research purposes, this parameter may be removed
% if multiple sentences are not involved in the experimental design.
% The corresponding for-loop, file naming, and file number
% calculation should be adjusted accordingly.

expectedFiles = numel(actors) * numel(emotions) * numel(sentences);

fprintf('Expected original stimuli: %d\n', expectedFiles);
fprintf('Expected processed stimuli: %d\n', ...
    expectedFiles * numel(SNRs)); 

%% 6. Process auditory stimuli

count = 0;

for a = actors 
% Iterate through the specified actors

    for e = 1:numel(emotions) 

        for s = sentences

        emotion = emotions{e}; % taking the content of e position in emotion variable and stored as emotion in this time
        % For example, when e = 1, emotion = emotions{1} = "SAD"

        % Original file:
        % Actor 1/AUDITORY TRACK/CALM.wav

        signal = fullfile( ...
            rootFolder, ...
            sprintf('A%d', a), ...
            sprintf('%s_S%d.wav', emotion, s));

        %% Apply each SNR level

        for j = 1:numel(SNRs)

            SNR = SNRs(j);

            % Example: A1_S1_CALM_SNR-4.wav

            outputName = sprintf( ...
                'A%d_S%d_%s_SNR%+g.wav', ...
                a, s, emotion, SNR);

            out_file = fullfile(outputFolder, outputName);

            % Call original mixing function
            [xn, fs, resc] = mix_together( ...
                signal, noise_file, SNR, out_file);

            % Save processed WAV
            audiowrite(out_file, xn, fs);

            count = count + 1;

            fprintf('[%d/%d] Completed: %s\n', ...
                     count, expectedFiles * numel(SNRs), outputName);
        end
        end
    end
end

%% 7. Finish

fprintf('\nBatch processing completed!\n');
fprintf('Generated %d WAV files.\n', count);
fprintf('Saved to: %s\n', outputFolder);

