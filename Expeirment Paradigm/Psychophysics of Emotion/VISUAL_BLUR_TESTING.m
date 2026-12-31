%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%
% PSYC484 Visual Piloting for Emotion Refinement
%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%

% Adapted from the actual desktop-project AO_PILOTING.m (2026-12-26).
% See source/AO_PILOTING_actual_source.m in the delivery folder.
% MATLAB figure/VideoReader PILOT: nominal native-FPS playback, not
% refresh-synchronized formal experimental timing.
% VideoReader supplies image frames ONLY, so embedded audio is never played.
% Run this complete script beside Processed_V, or edit ExperimentFolder.
clear;
clc;

%% STEP1 PARAMETER INITIALIZATION
clear;
clc;
close all;

Actors = 3;

Sentences = 2;

Repetitions = 2; % Modifiable parameter

EmotionLabels = {'SAD', 'FEAR'};

EmotionNumber = numel(EmotionLabels);

CPFLevels = [Inf, 6.7, 4, 2.7]; % Modifiable parameter

VisualLevelNumber = numel(CPFLevels);

TrialsPerActor = Sentences *  EmotionNumber * Repetitions * VisualLevelNumber;
TotalStmulusPerCPFLevel = Actors * Sentences * EmotionNumber;
TotalStimulusAcrossCPFLevels = TotalStmulusPerCPFLevel * VisualLevelNumber;
% Considering we do not want to change emotion labels number, repetition
% and CPF levels as independent variable
% The expected trials for one actor should be 16 trials

TotalTrials = TrialsPerActor * Actors;
% The expected total trials experienced by one participant should be 

FixationDuration = 0.5;

%% STEP2 STIMULUS PARAMETER INITIALIZATION

%% STEP2.1 TOTAL TRIALS

ExperimentFolder = fileparts(mfilename('fullpath'));

AllProcessedMaterialsFolder = fullfile(ExperimentFolder,...
    'Processed_V', 'BlurredClipsFolder');

if isfolder(AllProcessedMaterialsFolder) == 0
    error('Blurred Stimulus Do not Exist');

end

ActorColumn = zeros(TotalStimulusAcrossCPFLevels,1);
SentencesColumn = zeros(TotalStimulusAcrossCPFLevels,1);
EmotionColumn = strings(TotalStimulusAcrossCPFLevels,1);
CPFLevelsColumn = zeros(TotalStimulusAcrossCPFLevels,1);
StimulusPathColumn = strings(TotalStimulusAcrossCPFLevels,1);

TrialIndex = 1;

for L = 1:VisualLevelNumber

    FolderCurrentCPFLevel = fullfile(AllProcessedMaterialsFolder,...
        sprintf('%g', CPFLevels(L)));

    if isfolder(FolderCurrentCPFLevel) == 0
        error('Folder For The Specific Blur Level Does Not Exist');
    end

    % Retrieve all processed video clips within the current CPF level folder
    AllCurrentCPFLevelClips = dir(fullfile(...
        FolderCurrentCPFLevel, '*.mp4'));

    if numel(AllCurrentCPFLevelClips) ~= TotalStmulusPerCPFLevel
        error('Wrong Number of Clips for CPF = %g', CPFLevels(L));

    end


    for N = 1:numel(AllCurrentCPFLevelClips)

        CurrentStimulusFileName = AllCurrentCPFLevelClips(N).name;

        [~, MainStimulusFileName, ~] = fileparts(CurrentStimulusFileName);

        CurrentStimulusComponent = split(string(MainStimulusFileName), "_");
        % Construct a matrix
        % including extracted actor number, emotion labels & sentence

        CurrentStimulusActorNumber = str2double(erase(...
            CurrentStimulusComponent(1), "A"));

        CurrentStimulusEmotion = CurrentStimulusComponent(2);

        CurrentStimulusSentence = str2double(erase(...
            CurrentStimulusComponent(3), "S"));

        CurrentStimulusPath = fullfile(AllCurrentCPFLevelClips(N).folder,...
            AllCurrentCPFLevelClips(N).name);

        ActorColumn(TrialIndex) = CurrentStimulusActorNumber;
        SentencesColumn(TrialIndex) = CurrentStimulusSentence;
        EmotionColumn(TrialIndex) = CurrentStimulusEmotion;
        CPFLevelsColumn(TrialIndex) = CPFLevels(L);
        StimulusPathColumn(TrialIndex) = CurrentStimulusPath;

        TrialIndex = TrialIndex + 1;

    end
end

UnrandomizedTotalTrialsPerRepetition = table(...
    ActorColumn,SentencesColumn,EmotionColumn,...
    CPFLevelsColumn, StimulusPathColumn,...
    'VariableNames', {'Actor', 'Sentence', 'Emotion', ...
    'CPF', 'StimulusPath'});

%% STEP 2.2 RANDOMIZATION

UnrandomizedTotalRawTrials = repmat(UnrandomizedTotalTrialsPerRepetition, Repetitions, 1);

RandomizedTrialIndex = randperm(height(UnrandomizedTotalRawTrials));

RandomizedTotalTrials = UnrandomizedTotalRawTrials(RandomizedTrialIndex, :);
% Randomization of total 240 trials

% Check analysis dependencies before starting participant trials.
PalamedesFolder = fullfile(ExperimentFolder, 'Palamedes');
if ~isfolder(PalamedesFolder)
    error('VO:MissingPalamedes', 'Palamedes folder does not exist: %s', PalamedesFolder);
end
addpath(genpath(PalamedesFolder));
if exist('PAL_SDT_1AFC_PHFtoDP', 'file') == 0 || exist('glmfit', 'file') == 0
    error('VO:MissingAnalysisTools', 'Palamedes and glmfit must be available.');
end

%% STEP3 PARTICIPANT REGISTRATION

%% STEP3.1 PARTICIPANT REGISTRATION

ParticipantID = input('Enter Participant ID: ', 's');

if isempty(regexp(ParticipantID, '^[A-Za-z0-9][A-Za-z0-9_-]*$', 'once'))
    error('VO:InvalidParticipantID', 'Use letters, digits, underscores or hyphens for Participant ID.');
end
RootOutputFolder = fullfile(ExperimentFolder, 'VO_results');
ParticipantResultsFolder = fullfile(RootOutputFolder, ParticipantID);
if exist(ParticipantResultsFolder, 'file') ~= 0
    error('VO:ParticipantExists', 'Participant results already exist: %s', ParticipantResultsFolder);
end


%% STEP 4 FORMAL PILOTING NITIALIZATION & IMPLEMENTATION

%% STEP4.1 EXPERIMENT SETTING PREPARATION & INITIALIZATION

% Define the visual appearance of the experimental interface

backgroundColor = [0 0 0];
fixationColor = [1 1 1];

ExperimentWindowScreen = figure(1);
clf(ExperimentWindowScreen);

set(ExperimentWindowScreen, ...
    'Color', backgroundColor, ...
    'MenuBar', 'none', ...
    'ToolBar', 'none', ...
    'WindowState', 'fullscreen');

ExperimentScreenAxes = axes(...
    'Parent', ExperimentWindowScreen, ...
    'Position', [0 0 1 1], ...
    'XLim', [0 1], ...
    'YLim', [0 1], ...
    'Visible', 'off');

set(ExperimentScreenAxes, ...
    'DefaultTextColor', fixationColor, ...
    'DefaultTextFontSize', 30, ...
    'DefaultTextHorizontalAlignment', 'center', ...
    'DefaultTextVerticalAlignment', 'middle');

SignalKey = 'f';
NoiseKey = 'j';

%% STEP 4.2INSTRUCTION SCREEN

InstructionTitle = text(ExperimentScreenAxes, ...
    0.5, 0.8, 'Visual Emotion Recognition Task', ...
    'FontSize', 50);

InstructionText = text(ExperimentScreenAxes, ...
    0.5, 0.6, ...
    {'Watch each video carefully', ...
    'and identify the emotion expressed by the person.'});

InstructionResponse = text(ExperimentScreenAxes, ...
    0.5, 0.4, ...
    {sprintf('Press F if you perceive %s.', EmotionLabels{1}), ...
    sprintf('Press J if you perceive %s.', EmotionLabels{2})});

InstructionStart = text(ExperimentScreenAxes, ...
    0.5, 0.2, 'Press any key to begin.');

drawnow;

waitforbuttonpress;

cla(ExperimentScreenAxes);

%% STEP5 TRIAL EXECUTION & VIDEO PRESENTATION

%% STEP5.1 BLOCK INITIALIZATION

TrialsPerBlock = 32;

NumBlocks = ceil(TotalTrials / TrialsPerBlock);

BlockResults = cell(NumBlocks, 1);

for B = 1:NumBlocks

    FirstTrial = (B - 1) * TrialsPerBlock + 1;

    LastTrial = min(B * TrialsPerBlock, ...
        height(RandomizedTotalTrials));

    BlockTrialTable = RandomizedTotalTrials( ...
        FirstTrial:LastTrial, :);

    %% STEP5.2 EXPERIMENT PREPARATION

    % Response preallocation

    BlockTrialTable.Response = ...
        strings(height(BlockTrialTable), 1);

    BlockTrialTable.Accuracy = ...
        zeros(height(BlockTrialTable), 1);

    BlockTrialTable.Block = ...
        repmat(B, height(BlockTrialTable), 1);

    for T = 1:height(BlockTrialTable)

        CurrentTrial = BlockTrialTable(T, :);

        CurrentStimulusPath = CurrentTrial.StimulusPath;

        CurrentStimulusEmotion = CurrentTrial.Emotion;

        CurrentVideoClip = VideoReader(CurrentStimulusPath);
        % Registration of video as current trial content

        % Present fixation cross

        FixationCross = text(ExperimentScreenAxes, ...
            0.5, 0.5, '+', ...
            'FontSize', 50, ...
            'Color', fixationColor);

        drawnow;

        pause(FixationDuration);

        cla(ExperimentScreenAxes);

        %% STEP5.2 TRIAL CLIP PRESENTATION
        % Establish a separate axes for video presentation

        VideoAxes = axes(...
            'Parent', ExperimentWindowScreen, ...
            'Position', [0 0 1 1], ...
            'Visible', 'off', ...
            'Color', 'none');

        FrameDuration = 1 / CurrentVideoClip.FrameRate;

        FrameIndex = 0;

        PlaybackTimer = tic;

        while hasFrame(CurrentVideoClip)

            CurrentFrame = readFrame(CurrentVideoClip);

            if FrameIndex == 0

                VideoImage = image( ...
                    'Parent', VideoAxes, ...
                    'CData', CurrentFrame);

                axis(VideoAxes, 'image');
                axis(VideoAxes, 'off');

                set(VideoAxes, 'YDir', 'reverse');

            else

                set(VideoImage, 'CData', CurrentFrame);

            end

            drawnow;

            FrameIndex = FrameIndex + 1;

            RemainingTime = FrameIndex * FrameDuration ...
                - toc(PlaybackTimer);

            if RemainingTime > 0
                pause(RemainingTime);
            end

        end

        delete(VideoAxes);

        %% STEP 5.3 TRIAL-SPECIFIC RESPONSE COLLECTION

        ResponseOptionScreen = text(ExperimentScreenAxes, ...
            0.5, 0.5, ...
            {sprintf('F - %s', EmotionLabels{1}), ...
            sprintf('J - %s', EmotionLabels{2})}, ...
            'FontSize', 35);

        drawnow;


        while true

            KeyPressResponse = waitforbuttonpress;

            if KeyPressResponse == 1

                PressedKey = get(ExperimentWindowScreen, ...
                    'CurrentCharacter');

                if strcmpi(PressedKey, SignalKey)

                    CurrentResponse = string(EmotionLabels{1});
                    break;

                elseif strcmpi(PressedKey, NoiseKey)

                    CurrentResponse = string(EmotionLabels{2});
                    break;

                end

            end

        end


        BlockTrialTable.Response(T) = CurrentResponse;
        % Response to emotion identification for the current trial

        BlockTrialTable.Accuracy(T) = ...
            strcmpi(CurrentResponse, CurrentStimulusEmotion);
        % if matching, then output 1 as "CORRECT" for the trial-specific response
        % if mismatching, then output 0 as "INCORRECT" for the trial-specific response

        cla(ExperimentScreenAxes);

        drawnow;

    end

    %% STEP 5.4 BLOCK RESULTS & BETWEEN-BLOCK BREAK
    BlockResults{B} = BlockTrialTable;

    if B < NumBlocks

        cla(ExperimentScreenAxes);

        BreakTitle = text(ExperimentScreenAxes, ...
            0.5, 0.7, ...
            sprintf('Block %d of %d completed.', B, NumBlocks), ...
            'FontSize', 40);

        BreakInstruction = text(ExperimentScreenAxes, ...
            0.5, 0.5, 'Please take a short break.');

        BreakContinue = text(ExperimentScreenAxes, ...
            0.5, 0.3, ...
            'Press any key when you are ready to continue.');

        drawnow;

        waitforbuttonpress;

        cla(ExperimentScreenAxes);

    else

        text(ExperimentScreenAxes, ...
            0.5, 0.5, ...
            {'THANK YOU!', ...
            'You have finished the whole experiment.'}, ...
            'FontSize', 50);

        drawnow;

        pause(3);

    end

end
% Generation of a overall matrix recording both response and accuracy
% to corresponding trial

close(ExperimentWindowScreen);

%% STEP6 ACTOR-SPECIFIC RESPONSE REORGANIZATION

%% STEP 6.1 GENERATION OF FOLDERS STORING DIFFERENT ANALYZING RESULTS

RootOutputFolder = fullfile(ExperimentFolder, 'VO_results');

ParticipantResultsFolder = fullfile( ...
    RootOutputFolder, ParticipantID);

RawResultsFolder = fullfile( ...
    ParticipantResultsFolder, 'Participant Raw Results');

SDTResultsFolder = fullfile( ...
    ParticipantResultsFolder, 'SDT-relevant Estimates');

VisualizationFolder = fullfile( ...
    ParticipantResultsFolder, 'visualization');

if exist(ParticipantResultsFolder, 'file') ~= 0
    error('VO:ParticipantExists', 'Participant results already exist: %s', ParticipantResultsFolder);
end

mkdir(RawResultsFolder);
mkdir(SDTResultsFolder);
mkdir(VisualizationFolder);

% Initialize Palamedes Toolbox for later SDT-related measures estimates
% and psychometric curve fitting
PalamedesFolder = fullfile(ExperimentFolder, 'Palamedes');
addpath(genpath(PalamedesFolder));

SDTResults = cell(Actors, VisualLevelNumber);

%% STEP 6.2 EXTRACTION ACTOR-SPECIFIC RESPONSES

TotalTrialResults = vertcat(BlockResults{:});

for A = 1:Actors

    ActorSpecificResults = TotalTrialResults( ...
        TotalTrialResults.Actor == A, :);
    % Extract actor-specific response results

    ActorSpecificFileName = sprintf( ...
        'Actor_%d_RawResults.csv', A);

    writetable(ActorSpecificResults, ...
        fullfile(RawResultsFolder, ActorSpecificFileName));
    % Actor-specific overall responses for all trials are recorded

    % given actor, estimating sensitivity to emotion expressed by
    % the actor's face in specific Gaussian blur level
    for L = 1:VisualLevelNumber

        CurrentCPF = CPFLevels(L);

        CPFSpecificResults = ActorSpecificResults( ...
            ActorSpecificResults.CPF == CurrentCPF, :);

        %% STEP 7 MEASURES ESTIMATES AND ANALYSIS

        %% STEP 7.1 SDT-RELATED MEASURES ESTIMATES

        % Given one actor, for the specific Gaussian Blur Level, the response patterns can be
        % collected and then confusion matrix, d' & criterion bias can be
        % estimated, indicating perceptual discriminability toward physical
        % state of "EmotionA" and :EmotionB" (facial expression) given Gaussian blur level.

        nHit = 0;
        nFalseAlarm = 0;

        n_signal = 0;
        n_noise = 0;

        signalEmotion = string(EmotionLabels{1});
        noiseEmotion = string(EmotionLabels{2});

        for J = 1:height(CPFSpecificResults)

            if CPFSpecificResults.Emotion(J) == signalEmotion

                n_signal = n_signal + 1;

                if CPFSpecificResults.Response(J) == signalEmotion

                    nHit = nHit + 1;

                end

            elseif CPFSpecificResults.Emotion(J) == noiseEmotion

                n_noise = n_noise + 1;

                if CPFSpecificResults.Response(J) == signalEmotion

                    nFalseAlarm = nFalseAlarm + 1;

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

        OverallAccuracy = (nHit + nCorrectRejection) / ...
            (n_signal + n_noise);
        % Overall Accuracy here represents the accuracy of response
        % in the specific Gaussian blur level, given the actor

        % SDT estimation using Palamedes

        [dp, C, lnB, Pc] = PAL_SDT_1AFC_PHFtoDP([HitRate FalseAlarmRate]);

        SDTEstimatesSummaryTable = table(...
            A, CurrentCPF, ...
            signalEmotion, noiseEmotion, ...
            n_signal, n_noise, nHit, nFalseAlarm, ...
            nCorrectRejection, nMiss, ...
            HitRate, MissRate, FalseAlarmRate, CorrectRejectionRate, ...
            SignalAccuracy, NoiseAccuracy, OverallAccuracy, dp, C);

        % Save the SDT estimates result summary


        CPFSpecificSDTEstimatesFolder = fullfile(...
            SDTResultsFolder, ...
            sprintf('Actor_%d', A), ...
            sprintf('%g_CPF', CurrentCPF));

        CPFSpecificSDTEstimatesFile = sprintf(...
            '%s_SDT Estimate Table_CPF%g.csv', ...
            ParticipantID, CurrentCPF);

        CPFSpecificSDTEstimatesFilePath = fullfile(...
            CPFSpecificSDTEstimatesFolder, ...
            CPFSpecificSDTEstimatesFile);

        if ~isfolder(CPFSpecificSDTEstimatesFolder)
            mkdir(CPFSpecificSDTEstimatesFolder);
        end

        writetable(SDTEstimatesSummaryTable, ...
            CPFSpecificSDTEstimatesFilePath);

    end

    %% STEP7.2 PSYCHOMETRIC CURVE FITTING PREPARATION

    SignalCorrectCountsAcrossCPFs = zeros(1, VisualLevelNumber);
    NoiseCorrectCountsAcrossCPFs = zeros(1, VisualLevelNumber);
    SignalTrialCountsAcrossCPFs = zeros(1, VisualLevelNumber);
    NoiseTrialCountsAcrossCPFs = zeros(1, VisualLevelNumber);
    SensitivityAcrossCPFs = zeros(1, VisualLevelNumber);
    CriterionAcrossCPFs = zeros(1, VisualLevelNumber);

    for L = 1:VisualLevelNumber

        CurrentCPF = CPFLevels(L);

        CPFSpecificSDTEstimatePath = fullfile(SDTResultsFolder, ...
            sprintf('Actor_%d', A), ...
            sprintf('%g_CPF', CurrentCPF), ...
            sprintf('%s_SDT Estimate Table_CPF%g.csv', ...
            ParticipantID, CurrentCPF));

        CPFSpecificMeasure = readtable(CPFSpecificSDTEstimatePath);

        SignalCorrectCountsAcrossCPFs(L) = CPFSpecificMeasure.nHit;
        NoiseCorrectCountsAcrossCPFs(L) = CPFSpecificMeasure.nCorrectRejection;
        SignalTrialCountsAcrossCPFs(L) = CPFSpecificMeasure.n_signal;
        NoiseTrialCountsAcrossCPFs(L) = CPFSpecificMeasure.n_noise;
        SensitivityAcrossCPFs(L) = CPFSpecificMeasure.dp;
        CriterionAcrossCPFs(L) = CPFSpecificMeasure.C;

    end

    % Calculate observed recognition accuracy across all CPF levels.

    AccuracySignalEmotionAcrossCPFs = ...
        SignalCorrectCountsAcrossCPFs ./ SignalTrialCountsAcrossCPFs;

    AccuracyNoiseEmotionAcrossCPFs = ...
        NoiseCorrectCountsAcrossCPFs ./ NoiseTrialCountsAcrossCPFs;
    % Generation of vector matrix storing accuracy for emotionA and
    % emotionB in different CPF levels and subsequently usable for
    % psychometric curve fitting and SDT-related measures across
    % Gaussian blur given specific Actor visualization

    %% STEP7.3 PSYCHOMETRIC CURVE FITTING
    % Statistics and Machine Learning Toolbox is required

    ReferenceFaceSize = 400;

    GaussianSigmas = ReferenceFaceSize * sqrt(log(2)) ./ ...
        (sqrt(2) * pi * CPFLevels);

    x_min = min(GaussianSigmas);
    x_max = max(GaussianSigmas);

    n = 500;
    x = linspace(x_min, x_max, n);

    stimLevels = GaussianSigmas(:);
    % Along x-dimension, larger Gaussian Sigma means higher blur
    % correspondingly lower CPF level
    % Conceptual equivalently to lower SNR level, higher auditory
    % ambiguity

    % Signal emotion fitting (SAD)

    SignalParamsValues = glmfit( ...
        stimLevels, ...
        [SignalCorrectCountsAcrossCPFs(:), ...
        SignalTrialCountsAcrossCPFs(:)], ...
        'binomial', 'link', 'logit');

    % Noise emotion fitting (FEAR)

    NoiseParamsValues = glmfit( ...
        stimLevels, ...
        [NoiseCorrectCountsAcrossCPFs(:), ...
        NoiseTrialCountsAcrossCPFs(:)], ...
        'binomial', 'link', 'logit');

    % Generate fitted psychometric curves

    SignalEmotionFit = glmval( ...
        SignalParamsValues, x(:), 'logit');

    NoiseEmotionFit = glmval( ...
        NoiseParamsValues, x(:), 'logit');

    %% STEP8 MEASURE VISUALIZATION & STORGAE


    if ~isfolder(VisualizationFolder)
        mkdir(VisualizationFolder);
    end

    SignalEmotionColor = [1 0 0]; % Red
    NoiseEmotionColor = [0 0 1];  % Blue

    CPFLabels = string(CPFLevels);

    %% STEP8.1 VISUALIZATION OF PSYCHOMETRIC CURVES FITTING

    PsychometricFigure = figure('Visible', 'off');

    plot(GaussianSigmas, AccuracySignalEmotionAcrossCPFs, 'o', ...
        'LineWidth', 1.5, 'MarkerSize', 8, ...
        'Color', SignalEmotionColor);

    hold on;

    plot(GaussianSigmas, AccuracyNoiseEmotionAcrossCPFs, 's', ...
        'LineWidth', 1.5, 'MarkerSize', 8, ...
        'Color', NoiseEmotionColor);

    plot(x, SignalEmotionFit, '-', ...
        'LineWidth', 2, ...
        'Color', SignalEmotionColor);

    plot(x, NoiseEmotionFit, '--', ...
        'LineWidth', 2, ...
        'Color', NoiseEmotionColor);

    xlabel('Spatial Frequency Cutoff (CPF; sigma-scaled axis)');
    ylabel('Recognition Accuracy');

    title(sprintf('Actor %d Psychometric Curves', A));

    legend(...
        sprintf('%s Observed', EmotionLabels{1}), ...
        sprintf('%s Observed', EmotionLabels{2}), ...
        sprintf('%s Fitted', EmotionLabels{1}), ...
        sprintf('%s Fitted', EmotionLabels{2}), ...
        'Location', 'best');

    xlim([min(GaussianSigmas), max(GaussianSigmas)]);

    xticks(GaussianSigmas);
    xticklabels(CPFLabels);

    set(gca, 'FontSize', 16);

    ylim([0 1]);
    grid on;

    % Storage of psychometric visualization

    PsychometricFigureName = sprintf(...
        'Actor_%d_PsychometricCurves.fig', A);

    PsychometricFigurePath = fullfile(...
        VisualizationFolder, PsychometricFigureName);

    savefig(PsychometricFigure, PsychometricFigurePath);

    close(PsychometricFigure);


    %% STEP8.2 VISUALIZATION OF SENSITIVITY (D') ACROSS CPFS

    SensitivityFigure = figure('Visible', 'off');

    plot(GaussianSigmas, SensitivityAcrossCPFs, '-o', ...
        'LineWidth', 2, 'MarkerSize', 8, ...
        'Color', [0 0 0]);

    xlabel('Spatial Frequency Cutoff (CPF; sigma-scaled axis)');
    ylabel('Sensitivity (d'')');

    yline(0, '--k', 'LineWidth', 1);

    title(sprintf('Actor %d Sensitivity Across CPF Levels', A));

    xlim([min(GaussianSigmas), max(GaussianSigmas)]);

    xticks(GaussianSigmas);
    xticklabels(CPFLabels);

    set(gca, 'FontSize', 16);

    grid on;

    % Storage of sensitivity visualization

    SensitivityFigureName = sprintf(...
        'Actor_%d_Sensitivity.fig', A);

    SensitivityFigurePath = fullfile(...
        VisualizationFolder, SensitivityFigureName);

    savefig(SensitivityFigure, SensitivityFigurePath);

    close(SensitivityFigure);


    %% STEP8.3 VISUALIZATION OF CRITERION (C) ACROSS CPFS

    CriterionFigure = figure('Visible', 'off');

    plot(GaussianSigmas, CriterionAcrossCPFs, '-o', ...
        'LineWidth', 2, 'MarkerSize', 8, ...
        'Color', [0 0 0]);

    xlabel('Spatial Frequency Cutoff (CPF; sigma-scaled axis)');
    ylabel('Response Criterion (C)');

    yline(0, '--k', 'LineWidth', 1);

    title(sprintf('Actor %d Criterion Across CPF Levels', A));

    xlim([min(GaussianSigmas), max(GaussianSigmas)]);

    xticks(GaussianSigmas);
    xticklabels(CPFLabels);

    set(gca, 'FontSize', 16);

    grid on;

    % Storage of criterion visualization

    CriterionFigureName = sprintf(...
        'Actor_%d_Criterion.fig', A);

    CriterionFigurePath = fullfile(...
        VisualizationFolder, CriterionFigureName);

    savefig(CriterionFigure, CriterionFigurePath);

    close(CriterionFigure);

end % End of actor-specific analysis loop

%% END OF VISUAL-ONLY PILOTING












































