
%% PSYC484D - Batch Auditory SNR Processing
% 4 Actors x 2 Sentence x 2 Emotions
% Uses the original mix_together.m

clear; clc;

%% 1. Locate original mixing function

% Registering the folder into search path for later recruitment of .m file within the folder
addpath('/Users/zhaolinyang/Desktop/PSYC484D/scripts/Degradation_A');


%% 2. Original auditory stimulus folder

% Folder location including the raw material are stored in rootFolder
% Then later fullfile can be used to localize and recruit specific files (raw auditory files)
rootFolder = ...
    '/Users/zhaolinyang/Desktop/PSYC484D/3A-2S-2E（piloting candidate)/Original_A';

%% 3. Output folder

% output folder where processed auditory files will be stored
outputFolder = '/Users/zhaolinyang/Desktop/PSYC484D/3A-2S-2E（piloting candidate)/Processed_A';

%% 4. Choose babble noise ONCE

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

