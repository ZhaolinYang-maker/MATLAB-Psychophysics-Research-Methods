%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%
%                                           %
%  PSYC484 Piloting for Emotion Refinement  %                                          %
%                                           %
%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%

clear;
clc;

%% GENERAL PILOTING AND STIMULUS REFINEMENT STRATEGY
%
% The piloting procedure follows an iterative round-based approach
% to stimulus evaluation and refinement.
%
% Within each round, all participants are tested using the same
% set of actors, emotions, stimuli and experimental parameters.
%
% After data collection, across-participant comparisons are
% conducted within the corresponding round to examine the
% consistency of recognition accuracy, perceptual sensitivity
% (d') and response criterion (C) across actors, emotions
% and SNR levels.
%
% If certain actors or emotion combinations are identified as
% unsuitable for the purpose of the experiment, corresponding
% stimuli may be replaced or modified before the next round.
%
% Actor numbers serve only as indices rather than permanent
% actor identities. Therefore, an unsuitable actor can be
% replaced by another candidate actor while maintaining the
% original actor number and stimulus naming convention.
%
% Before initiating a new round, all results from the previous
% round should be moved to a separate round-specific folder.
%
% Each round-specific folder should contain:
%
% 1. Experimental parameters and stimulus materials.
% 2. Original actor identities and corresponding actor indices.
% 3. Individual participant results.
% 4. Across-participant comparisons.
% 5. A research log documenting observations, identified problems,
%    refinement decisions and their corresponding rationale.
% 6. The corresponding versions of the experimental scripts.
%
% Results from different rounds should not be directly pooled
% when different stimulus sets or experimental parameters are used.
%
% After archiving the previous round, modified stimuli can be
% processed again through batch.m, and a new round of piloting
% can be initiated using the same experimental pipeline.
%
% This approach separates experimental execution from research
% decision-making, allowing the same MATLAB scripts to be reused
% throughout the iterative stimulus refinement process while
% maintaining research transparency and reproducibility.
%
% Round-specific documentation and research decisions are managed
% externally rather than implemented within the experimental code.

%% STEP1 PARAMETERS INITIALIZATION
% Considering potential participant fatigue and experimental feasibility,
% we initially limit the experiment to one session with one emotion pair.
%
% However, the number of actors and sentences used to express each
% emotion can be adjusted depending on the piloting results.
%
% Initial design: 4 Actors * 2 Sentences * 2 Emotions

actors = 3; 
% Actors are not restricted to specific blocks.
% The number of blocks is determined by the total number of trials.

sentences = 2;

repetitions = 1; 
% Each emotional sentence is repeated 4 times at each SNR level.
% Given two sentences, each participant experiences 8 trials
% per emotion, per SNR level, for each actor across all blocks.

SNRs_levels = [0 -5 -10 -15]; 
SNRs = numel(SNRs_levels);

emotions_labels = {'SAD','FEAR'}; % Emotion pair 
% emotion_labels can be altered as change of emotion pair

emotions = numel(emotions_labels); 

numTrials_perParticipant_perBlock = 16;
% Each participant is expected to experience 32 trials per block.
% Trials from all actors are randomized together before block division.

numTrials_perParticipants_totalBlock = actors * sentences * emotions * repetitions * SNRs;
% Total trials one participant will experience in the whole piloting

numBlocks = ceil(numTrials_perParticipants_totalBlock / numTrials_perParticipant_perBlock);
% The number of blocks is independent of the number of actors.
% The final block may contain fewer trials if the total is not divisible by 80.

%% STEP2 PARICIPANT INFORMATION COLLECTION
% Obtain a unique participant ID for each individual.
% Based on the participant ID, a corresponding folder will be
% automatically created to store individual experimental data
% and subsequent analytical results.

participant_ID = strtrim(input('Enter an Unique Participant ID: ', 's'));

if isempty(participant_ID) == 1 % If the input is empty
    error('Please Enter Valid ID')
end

ExperimentFolder = fileparts(mfilename('fullpath'));
% Firstly extract the full path of the current piloting .m file, 
% then extract the path of the folder where the file is located.

RootOutputFolder = fullfile(ExperimentFolder, 'results');
ParticipantResultsFolder = fullfile(RootOutputFolder, participant_ID);

if isfolder(ParticipantResultsFolder) == 1 % If the specific folder has existed...
    error('Participant ID has already existed') 

else 
    mkdir(ParticipantResultsFolder)

end 
% The results of each individual participant will be stored
% within the corresponding participant folder (e.g., "ZY01").
%
% Separate subfolders will then be created to organize:
% 1. Raw trial-level data.
% 2. Derived SDT-related measures (e.g., d' and criterion).
% 3. Visualization outputs (e.g., psychometric curves).
%
% This organization will facilitate subsequent
% across-participant comparisons for any refinement decision

% Create subfolders for raw results, SDT estimates and visualization.

SubfolderNames = {'Participant Raw Results', ...
    'SDT-relevant Estimates', 'visualization'};

for i = 1:numel(SubfolderNames)

    CurrentFolder = fullfile(ParticipantResultsFolder, SubfolderNames{i});

    mkdir(CurrentFolder);

    if i == 2

        for a = 1:actors

            % Construct the actor-specific folder path.
            ActorSpecificFolder = fullfile(CurrentFolder, ...
                sprintf('Actor_%d', a));

            for s = 1:SNRs

                % Construct the SNR-specific folder path
                % within the corresponding actor folder.
                SNRSpecificSDTEstimate = fullfile(ActorSpecificFolder, ...
                    sprintf('%+g_dB', SNRs_levels(s)));

                mkdir(SNRSpecificSDTEstimate);

            end

        end

    end

end

%% STEP3 STIMULUS INITIALIZATION & VALIDAITION

stimulusFolder = fullfile(ExperimentFolder, 'Processed_A');
% Registering raw auditory stimulus with SNR degradation as raw stimulus
% We register the folder including all SNR-processed auditory stimulus

if isfolder(stimulusFolder) == 0
    error('Raw Stimulus Folder Does Not Exist')

end

% Preallocation
numStimulus = actors * sentences * emotions * SNRs;

Actor = zeros(numStimulus, 1);
Sentence = zeros(numStimulus, 1);
Emotion = strings(numStimulus, 1);
SNR = zeros(numStimulus, 1);
StimulusPath = strings(numStimulus, 1);

stimulusIndex = 0;

for actor = 1:actors
    
    for sentence = 1:sentences
        
        for e = 1:emotions
            
            for s = 1:SNRs

                currentEmotion = emotions_labels{e};
                currentSNR = SNRs_levels(s);

                % Auditory file name example: A1_S1_SAD_SNR-4.wav

                stimulusFileName = sprintf('A%d_S%d_%s_SNR%+g.wav',...
                    actor, sentence, currentEmotion, currentSNR);


                currentStimulusFile = fullfile(stimulusFolder, stimulusFileName);

                if isfile(currentStimulusFile) == 0
                    error('Processed Auditory Stimulus File Does Not Exist')

                end

                stimulusIndex = stimulusIndex + 1;
                
                % Store the current stimulus information in the corresponding row
                % of the preallocate arrays using the updated stimulusIndex.
                Actor(stimulusIndex) = actor;
                Sentence(stimulusIndex) = sentence;
                Emotion(stimulusIndex) = string(currentEmotion);
                SNR(stimulusIndex) = currentSNR;
                StimulusPath(stimulusIndex) = string(currentStimulusFile);
                
            end
        end
    end
end

% Combine the five completed column vectors into a single
% stimulus table, with each row representing one unique stimulus.
stimulusTable = table(Actor, Sentence, Emotion, SNR, StimulusPath);

%% STEP 4 EXPERIMENT SETTING PREPARATION & INITIALIZATION

% Define the visual appearance of the experimental interface.

% Parameter Preparation
backgroundColor = [0 0 0]; % Black screen background
fixationColor = [1 1 1]; % White fixation
fixationDuration = 0.5;

ExperimentWindowScreen = figure(1);
clf(ExperimentWindowScreen);

set(ExperimentWindowScreen, ...
    'Color', backgroundColor, ...
    'MenuBar', 'none', ...
    'ToolBar', 'none', ...
    'WindowState', 'fullscreen'); % Parameter specification for figure(1)

ExperimentScreenAxes = axes(...
    'parent',ExperimentWindowScreen,...
    'position',[0 0 1 1],...
    'XLim',[0 1],...
    'YLim',[0 1],...
    'visible', 'off');
% The basic experiment environment has been initialized

set(ExperimentScreenAxes, ...
    'DefaultTextColor', fixationColor, ...
    'DefaultTextFontSize', 30, ...
    'DefaultTextHorizontalAlignment', 'center', ...
    'DefaultTextVerticalAlignment', 'middle');

SignalKey = 'f'; % Fixing "f" for "signal" emotion stimulus across the piloting
NoiseKey = 'j'; % Fixing "j" for "noise" emotion stimulus across the piloting

InstructionTitle = text(ExperimentScreenAxes,...
    0.5, 0.8, 'Auditory Emotion Recognition Task',...
    'FontSize',50);
    
InstructionText = text(ExperimentScreenAxes,...
    0.5, 0.6, {'Listen carefully to each auditory stimulus', ...
    'and identify the emotion expressed by the speaker.'});

InstructionResponse = text(ExperimentScreenAxes, ...
    0.5, 0.4, ...
    {sprintf('Press F if you perceive %s.', emotions_labels{1}), ...
    sprintf('Press J if you perceive %s.', emotions_labels{2})});

InstructionStart = text(ExperimentScreenAxes, ...
    0.5, 0.2, 'Press Any Key to begin.');

drawnow

waitforbuttonpress

cla(ExperimentScreenAxes)

%% STEP5 PILOTING PARAMETERS SETTING AND INITIALIZATION TRIALS EXECUTION


BlockResults = cell(numBlocks, 1);

PalamedesFolder = fullfile(ExperimentFolder, 'Palamedes');
addpath(genpath(PalamedesFolder));
% generate paths for all folders and files within Palamedes;
% And then simultaneously registering them into the current MATLAB
% Palamedes here is used for estimation of SDT-related measures

% Randomization of all presented trials across actors before block division.
%% BLOCK-BALANCED RANDOMIZATION

rng('shuffle');

totaltrialTableUnrandomized = ...
    repmat(stimulusTable, repetitions, 1);

% Identify groups based on Emotion × SNR
groupID = findgroups(...
    totaltrialTableUnrandomized.Emotion, ...
    totaltrialTableUnrandomized.SNR);

numGroups = max(groupID);

trialsPerGroupPerBlock = ...
    numTrials_perParticipant_perBlock / numGroups;

assert(mod(numTrials_perParticipant_perBlock, numGroups) == 0, ...
    'Block size must be divisible by the number of groups.');

GroupIndices = cell(numGroups, 1);

% Randomize trials independently within each group
for g = 1:numGroups

    idx = find(groupID == g);

    GroupIndices{g} = idx(randperm(numel(idx)));

    assert(numel(idx) == numBlocks * trialsPerGroupPerBlock, ...
        'Conditions cannot be evenly distributed across blocks.');

end

RandomizedIndices = [];

for b = 1:numBlocks

    BlockIndices = [];

    for g = 1:numGroups

        first = (b-1)*trialsPerGroupPerBlock + 1;
        last = b*trialsPerGroupPerBlock;

        BlockIndices = [BlockIndices; ...
            GroupIndices{g}(first:last)];

    end

    % Randomize trials within the current block
    BlockIndices = BlockIndices(...
        randperm(numel(BlockIndices)));

    RandomizedIndices = [RandomizedIndices; BlockIndices];

end

TotalTrialTableRandomized = ...
    totaltrialTableUnrandomized(RandomizedIndices, :);

% Create a separate folder for the raw results of each mixed-actor block.
RawResultsFolder = fullfile(ParticipantResultsFolder, ...
    SubfolderNames{1});
BlockRawResultsFolder = fullfile(RawResultsFolder, 'Block Raw Results');
mkdir(BlockRawResultsFolder);

for b = 1:numBlocks

    % Extract the corresponding trials from the randomized set for each block.
    firstTrial = (b - 1) * numTrials_perParticipant_perBlock + 1;
    lastTrial = min(b * numTrials_perParticipant_perBlock, ...
        height(TotalTrialTableRandomized));

    BlockTotalTrialTableRandomized = TotalTrialTableRandomized(firstTrial:lastTrial, :);

    % Preallocate space for response-related variables for each trial.
    BlockTotalTrialTableRandomized.Response = strings(height(BlockTotalTrialTableRandomized), 1);
    BlockTotalTrialTableRandomized.Accuracy = nan(height(BlockTotalTrialTableRandomized), 1);
    BlockTotalTrialTableRandomized.Block = repmat(b, height(BlockTotalTrialTableRandomized), 1);
    % Record the block identity for each trial.

    for t = 1:height(BlockTotalTrialTableRandomized) % For the specific trial in the randomized set

        currentTrials = BlockTotalTrialTableRandomized(t, :); % Extract the current trial

        % Extract the stimulus path for subsequent auditory presentation
        % and the actual emotion for subsequent response evaluation.
        currentStimulusPath = currentTrials.StimulusPath;
        currentStimulusEmotion = currentTrials.Emotion;

        % Load the auditory waveform and its sampling frequency
        % from the corresponding stimulus file for the current trial.

        % Fixation persisting before and during the playing of auditory clips 
        FixationCross = text(ExperimentScreenAxes,...
            0.5, 0.5, '+',...
            'FontSize',50,...
            'Color',fixationColor);

        drawnow;

        pause(fixationDuration);

        % Play the auditory stimulus using macOS native audio player
        % while maintaining the fixation cross.

        [PlaybackStatus, PlaybackMessage] = system( ...
            sprintf('/usr/bin/afplay "%s"', char(currentStimulusPath)));

        if PlaybackStatus ~= 0
            error('Audio playback failed: %s', PlaybackMessage);
        end

        cla(ExperimentScreenAxes);

        ResponseOptionScreen = text(ExperimentScreenAxes,...
            0.5, 0.5,...
            {sprintf('F - %s', emotions_labels{1}),...
            sprintf('J - %s', emotions_labels{2})}, ...
            'FontSize', 35);

        drawnow;

        while true

            KeyPressResponse = waitforbuttonpress;

            if KeyPressResponse == 1 % When there is botton press

                pressedKey = get(ExperimentWindowScreen, 'CurrentCharacter');

                if strcmpi(pressedKey, SignalKey)
                    currentResponse = string(emotions_labels{1});
                    break

                elseif strcmpi(pressedKey, NoiseKey)
                    currentResponse = string(emotions_labels{2});
                    break
                end

            end

        end

        BlockTotalTrialTableRandomized.Response(t) = currentResponse;
        BlockTotalTrialTableRandomized.Accuracy(t) = ...
            strcmpi(currentResponse, currentTrials.Emotion);

        % Record response and its accuracy (0 = inaccurate; 1 = accurate)

        % Clear the response screen before proceeding to the next trial.
        cla(ExperimentScreenAxes);
        drawnow;

    end

    BlockResults{b} = BlockTotalTrialTableRandomized;
    % Plug the results back into the corresponding block-specific cell.
    
    % Store the results into corresponding folder 
    ParticipantSpecificBlockResults = sprintf(...
        'Block_%d_RawResults.csv', b);

    SpecificBlockRawResultFile = fullfile(...
        BlockRawResultsFolder, ParticipantSpecificBlockResults);

    writetable(BlockResults{b}, SpecificBlockRawResultFile);

   %%  BETWEEN-BLOCK BREAK
   
   if b < numBlocks

       cla(ExperimentScreenAxes);

       BreakTitle = text(ExperimentScreenAxes, ...
           0.5, 0.7, ...
           sprintf('Block %d of %d completed.', b, numBlocks), ...
           'FontSize', 40);

       BreakInstruction = text(ExperimentScreenAxes, ...
           0.5, 0.5, 'Please take a short break.');

       BreakContinue = text(ExperimentScreenAxes, ...
           0.5, 0.3, 'Press any key when you are ready to continue.');

       drawnow;
 
       waitforbuttonpress;

       cla(ExperimentScreenAxes);

       % When all blocks are finished, the piloting finishes and then quit
   else

       StopTitle = text(ExperimentScreenAxes,...
           0.5, 0.5,...
           {'THANK YOU! ' ...
           'You have finished the whole experiment'},...
           'FontSize', 50,...
           'Color', [1 1 1]);

       drawnow;
       pause(3)

   end

end

close(ExperimentWindowScreen); % Close all

%% STEP6 ACTOR-SPECIFIC DATA ORGANIZATION & ANALYSIS

% Combine the raw results from all blocks into one trial-level table.
TotalTrialResults = vertcat(BlockResults{:});

% Actor-specific analysis is conducted after the entire piloting session.
% For each actor, extract the corresponding trials across all blocks.
for currentActor = 1:actors

    ActorSpecificResults = TotalTrialResults(...
        TotalTrialResults.Actor == currentActor, :);

    % Store the actor-specific results into corresponding folder
    ParticipantSpecificActorResults = sprintf(...
        'Actor_%d_RawResults.csv', currentActor);

    SpecificActorRawResultFile = fullfile(...
        RawResultsFolder, ParticipantSpecificActorResults);

    writetable(ActorSpecificResults, SpecificActorRawResultFile);

   %% 6.1 SDT-RELATED ESTIMATES INITIALIZATION
   
   for s = 1:SNRs

       currentSNR = SNRs_levels(s);

       SNRSpecificResults = ActorSpecificResults(...
           ActorSpecificResults.SNR == currentSNR, :);
       % Fix the actor identity and extract all trial-level
       % responses corresponding to the current SNR level.
       
       %%  6.2 D-PRIME & CRITERION ESTIMATE

       % Given one actor, for each SNR, the response patterns can be
       % collected and then confusion matrix, d' & criterion bias can be
       % estimated, indicating perceptual discriminability toward physical
       % state of "EmotionA" and :EmotionB" given SNR level. 

       nHit = 0; % When physical fact is SAD and response is also SAD
       nFalseAlarm = 0; % When physical fact is FEAR but response is SAD

       n_signal = 0;
       n_noise = 0;

       signalEmotion = string(emotions_labels{1});
       noiseEmotion = string(emotions_labels{2});
       % Here, when emotion pair is sad and fear, the signal is sad, noise is fear
       % The generalized codes indicates that the first emotion {1} in
       % emotion labels is defined to be signal, while another one is noise
       % We always keep one session, only one emotion pair, two emotions
       % This setting is fixed across the whole piloting

       for j = 1:height(SNRSpecificResults)

           if SNRSpecificResults.Emotion(j) == signalEmotion

               n_signal = n_signal + 1;

               if SNRSpecificResults.Response(j) == signalEmotion

                   nHit = nHit + 1; % % When actual emotion and response are both Signal
   
               
               end
           
           elseif SNRSpecificResults.Emotion(j) == noiseEmotion

               n_noise = n_noise + 1;

               if SNRSpecificResults.Response(j) == signalEmotion

                   nFalseAlarm = nFalseAlarm + 1; % When actual emotion is Noise but response is Signal
               
               end  
           end
       end

       HitRate = (nHit + 0.5)/(n_signal+1);
       FalseAlarmRate = (nFalseAlarm + 0.5)/(n_noise +1);
       nCorrectRejection = n_noise - nFalseAlarm; % Actually B and response also B
       nMiss = n_signal - nHit; % Actually A but response B
       CorrectRejectionRate = 1 - FalseAlarmRate;
       MissRate = 1 - HitRate;

       SignalAccuracy = nHit / n_signal;
       NoiseAccuracy = nCorrectRejection / n_noise;

       % Calculate the observed recognition accuracy for
       % each emotion without log-linear correction.
       % Compute the corrected hit rate and false alarm rate
       % for subsequent estimation of d' and response criterion
       % using the Palamedas Toolbox through submitting these measures to it

       % Estimate sensitivity (d') and response criterion (C)
       % for the current actor × SNR condition of the participant.
       [dp, C, lnB, Pc] = PAL_SDT_1AFC_PHFtoDP([HitRate FalseAlarmRate]);

       % Analysis and estimates result summary

       SDTEstimatesSummaryTable = table(...
           currentActor, currentSNR, ...
           signalEmotion, noiseEmotion, ...
           n_signal, n_noise, nHit, nFalseAlarm, ...
           nCorrectRejection, nMiss, ...
           HitRate, MissRate, FalseAlarmRate, CorrectRejectionRate, ...
           SignalAccuracy, NoiseAccuracy, dp, C);
       
       % Save the SDT estimates result summary
       SDTResultsFolder = fullfile(ParticipantResultsFolder, SubfolderNames{2});

       SNRSpecificSDTEstimatesFolder = fullfile(...
           SDTResultsFolder, ...
           sprintf('Actor_%d', currentActor), ...
           sprintf('%+g_dB', currentSNR));

       SNRSpecificSDTEstimatesFile = sprintf('%s_SDT Estimate Table_SNR%+g.csv', ...
           participant_ID, currentSNR);

       SNRSpecificSDTEstimatesFilePath = fullfile(...
           SNRSpecificSDTEstimatesFolder, SNRSpecificSDTEstimatesFile);

       writetable(SDTEstimatesSummaryTable, SNRSpecificSDTEstimatesFilePath);
       % Save the SDT estimates summary table to the
       % corresponding Actor × SNR folder

   end

   %% 6.3 PSYCHOMETRIC CURVE & SDT-RELATED ESTIMATES CURVES FITTING

   % Individual-level Fitting & Visualization
   % Psychometric curve for each emotion given actor visualization
   % Changing pattern of d' and C visualization

   % Psychometric Curve Fitting Preallocation
   SignalCorrectCountsAcrossSNRs = zeros(1,SNRs);
   NoiseCorrectCountsAcrossSNRs = zeros(1,SNRs);
   SignalTrialCountsAcrossSNRs = zeros(1,SNRs);
   NoiseTrialCountsAcrossSNRs = zeros(1,SNRs);
   SensitivityAcrossSNRs = zeros(1,SNRs);
   CriterionAcrossSNRs = zeros(1,SNRs);

   for s = 1:SNRs

       currentSNR = SNRs_levels(s);

       SNRsSpecificSDTEstimatePath = fullfile(SDTResultsFolder, ...
           sprintf('Actor_%d', currentActor), ...
           sprintf('%+g_dB', currentSNR), ...
           sprintf('%s_SDT Estimate Table_SNR%+g.csv', participant_ID, currentSNR));

       SNRsSpecificMeasure = readtable(SNRsSpecificSDTEstimatePath);

       SignalCorrectCountsAcrossSNRs(s) = SNRsSpecificMeasure.nHit;
       NoiseCorrectCountsAcrossSNRs(s) = SNRsSpecificMeasure.nCorrectRejection;
       SignalTrialCountsAcrossSNRs(s) = SNRsSpecificMeasure.n_signal;
       NoiseTrialCountsAcrossSNRs(s) = SNRsSpecificMeasure.n_noise;
       SensitivityAcrossSNRs(s) = SNRsSpecificMeasure.dp;
       CriterionAcrossSNRs(s) = SNRsSpecificMeasure.C;

   end
  
   % Note: Signal represents the first emotion (emotions_labels{1}).
   % Noise represents the second emotion (emotions_labels{2}).
   % Calculate observed recognition accuracy across all SNR levels.
   AccuracySignalEmotionAcrossSNRs = SignalCorrectCountsAcrossSNRs ./ SignalTrialCountsAcrossSNRs;
   AccuracyNoiseEmotionAcrossSNRs = NoiseCorrectCountsAcrossSNRs ./ NoiseTrialCountsAcrossSNRs;

   %% PSYCHOMETRIC CURVE FITTING
   % Statistics and Machine Learning Toolbox is required
  
   x_min = min(SNRs_levels);
   x_max = max(SNRs_levels);
   n = 500;
   x = linspace(x_min, x_max, n);

   stimLevels = SNRs_levels(:);

   % SAD emotion fitting
   SignalParamsValues = glmfit( ...
       stimLevels, ...
       [SignalCorrectCountsAcrossSNRs(:), ...
       SignalTrialCountsAcrossSNRs(:)], ...
       'binomial', 'link', 'logit');

   % FEAR emotion fitting
   NoiseParamsValues = glmfit( ...
       stimLevels, ...
       [NoiseCorrectCountsAcrossSNRs(:), ...
       NoiseTrialCountsAcrossSNRs(:)], ...
       'binomial', 'link', 'logit');

   % Generate fitted psychometric curves
   SignalEmotionFit = glmval( ...
       SignalParamsValues, x(:), 'logit');

   NoiseEmotionFit = glmval( ...
       NoiseParamsValues, x(:), 'logit');

   %% STEP7 VISUALIZATION AND STORAGE

   VisualizationFolder = fullfile(ParticipantResultsFolder, SubfolderNames{3});
   SignalEmotionColor = [1 0 0]; % red
   NoiseEmotionColor = [0 0 1]; % blue
   
   %% STEP7.1 VISUALIZATION OF PSYCHOMETRIC CURVES FITTING
   PsychometricFigure = figure('Visible', 'off');

   plot(SNRs_levels, AccuracySignalEmotionAcrossSNRs, 'o', ...
       'LineWidth', 1.5, 'MarkerSize', 8,...
       'Color', SignalEmotionColor);
   hold on;

   plot(SNRs_levels, AccuracyNoiseEmotionAcrossSNRs, 's', ...
       'LineWidth', 1.5, 'MarkerSize', 8,...
       'Color',NoiseEmotionColor);

   plot(x, SignalEmotionFit, '-', 'LineWidth', 2,...
       'Color', SignalEmotionColor);
   plot(x, NoiseEmotionFit, '--', 'LineWidth', 2,...
       'Color',NoiseEmotionColor);

   xlabel('SNR Level (dB)');
   ylabel('Recognition Accuracy');
   title(sprintf('Actor %d Psychometric Curves', currentActor));

   legend(...
       sprintf('%s Observed', emotions_labels{1}), ...
       sprintf('%s Observed', emotions_labels{2}), ...
       sprintf('%s Fitted', emotions_labels{1}), ...
       sprintf('%s Fitted', emotions_labels{2}), ...
       'Location', 'best');

   xlim([min(SNRs_levels), max(SNRs_levels)]);
   xticks(sort(SNRs_levels));
   set(gca, 'FontSize', 16);

   ylim([0 1])
   grid on;

   set(gca, 'XDir', 'reverse');

   % Storage of the visualization results
   % Save the psychometric figure as an editable MATLAB figure.

   PsychometricFigureName = sprintf('Actor_%d_PsychometricCurves.fig', currentActor);
   PsychometricFigurePath = fullfile(VisualizationFolder, PsychometricFigureName);
   savefig(PsychometricFigure, PsychometricFigurePath);

   close(PsychometricFigure);

   %% STEP7.2 VISUALIZATION OF SENSITIVITY(D') CHANGE PATTERN ACROSS SNRS
   
   SensitivityFigure = figure('Visible', 'off');

   plot(SNRs_levels, SensitivityAcrossSNRs, '-o', ...
       'LineWidth', 2, 'MarkerSize', 8,...
       'Color', [0 0 0]);

   xlabel('SNR Level (dB)');
   ylabel('Sensitivity (d'')');
   yline(0, '--k', 'LineWidth', 1);
   title(sprintf('Actor %d Sensitivity Across SNR Levels', currentActor));

   xlim([min(SNRs_levels), max(SNRs_levels)]);
   xticks(sort(SNRs_levels));
   set(gca, 'FontSize', 16);

   grid on;
   set(gca, 'XDir', 'reverse');

   SensitivityFigureName = sprintf('Actor_%d_Sensitivity.fig', currentActor);
   SensitivityFigurePath = fullfile(VisualizationFolder, SensitivityFigureName);
   savefig(SensitivityFigure, SensitivityFigurePath);
   
   close(SensitivityFigure);

   %% STEP7.3 VISUALIZATION OF CRITERION(C) CHANGE PATTERN ACROSS SNRS

   CriterionFigure = figure('Visible', 'off');

   plot(SNRs_levels, CriterionAcrossSNRs, '-o', ...
       'LineWidth', 2, 'MarkerSize', 8,...
       'Color',[0 0 0]);

   xlabel('SNR Level (dB)');
   ylabel('Response Criterion (C)');
   yline(0, '--k', 'LineWidth', 1);
   title(sprintf('Actor %d Criterion Across SNR Levels', currentActor));

   xlim([min(SNRs_levels), max(SNRs_levels)]);
   xticks(sort(SNRs_levels));
   set(gca, 'FontSize', 16);

   grid on;
   set(gca, 'XDir', 'reverse');

   CriterionFigureName = sprintf('Actor_%d_Criterion.fig', currentActor);
   CriterionFigurePath = fullfile(VisualizationFolder, CriterionFigureName);
   savefig(CriterionFigure, CriterionFigurePath);
   
   close(CriterionFigure)
end









