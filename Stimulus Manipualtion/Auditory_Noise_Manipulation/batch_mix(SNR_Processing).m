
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

emotions = {'SAD', 'FEAR'}; % Total number of emotion each actor will express

SNRs = [0 -5 -10 -15]; % SNR levels 

sentences = 1:2; % Number of sentences each actor will emotionally express given one emotion

expectedFiles = numel(actors) * numel(emotions) * numel(sentences);
% It is expected that in total 18 auditory files in total

fprintf('Expected original stimuli: %d\n', expectedFiles);
fprintf('Expected processed stimuli: %d\n', ...
    expectedFiles * numel(SNRs)); % It is expected that in total 64 processed files will be generated 

%% 6. Process auditory stimuli

count = 0;

for a = actors % for loop for actor 1:4 

    for e = 1:numel(emotions) 

        for s = 1:numel(sentences)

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

            fprintf('[%d/64] Completed: %s\n', ...
                count, outputName)
        end
        end
    end
end

%% 7. Finish

fprintf('\nBatch processing completed!\n');
fprintf('Generated %d WAV files.\n', count);
fprintf('Saved to: %s\n', outputFolder);

