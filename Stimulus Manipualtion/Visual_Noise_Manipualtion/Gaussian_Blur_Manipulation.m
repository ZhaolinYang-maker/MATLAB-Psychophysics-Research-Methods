%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%
%                                                  %
%  PSYC484 Visual Piloting for Emotion Refinement  %                                          %
%                                                  %
%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%
close all;
clc;

%% STEP1 PARAMETER INITIALIZATION

Actors = 3;

Sentences = 2;

EmotionLabels = {'SAD', 'FEAR'};

EmotionNumber = numel(EmotionLabels);

ClipWidth = 1280;
ClipHeight = 720;
% As RAVDESS suggests, all video clips are equally with resolution 1280*720
% Therefore, no need for checking resolution of video clips

TargetActorFaceSize = 400;

NumVisualBlurLevel = 4;
% Unfiltered, 6.7cpf, 4cpf, 2.7cpf -- 4 levels of blurness 

%% STEP2 FOLDER & FILES REIGSTRATION

ExperimentFolder = fileparts(mfilename('fullpath'));

OriginalClipsFolder = fullfile(ExperimentFolder, 'Original_V');

if isfolder(OriginalClipsFolder) == 0
    error('Original Visual Clips Folder Does Not Exist');
end % Checking the existence of original folder including all raw emotional visual clips materials

NormalizationClipsFolder = fullfile(ExperimentFolder, 'Processed_V',...
    'Normalization_Visual_Clips');
BlurredClipsFolder = fullfile(ExperimentFolder, 'Processed_V',...
    'BlurredClipsFolder');

if isfolder(NormalizationClipsFolder) == 0
    mkdir(NormalizationClipsFolder);
end

if isfolder(BlurredClipsFolder) == 0
    mkdir(BlurredClipsFolder);
end

% Checking for number of original visual clips files one by one
ExpectedClipsFilesPerActor = Sentences * EmotionNumber; 

for A = 1:Actors

    ActorFolder = fullfile(OriginalClipsFolder, sprintf('A%d', A));

    SpecificActorClipsNum = numel(dir(fullfile(ActorFolder, '*.mp4')));

    if SpecificActorClipsNum ~= ExpectedClipsFilesPerActor

        error('The number of visual clips for Actor %d is not as required.', A);
    end

end

%% STEP3 FACIAL SIZE MEASUREMENT & SCALLING FACTORS

% (1) Measure the facial width of each visual clip
%     for each actor and calculate the actor-specific
%     mean facial width.

% (2) Based on the mean facial width of each actor,
%     calculate the corresponding actor-specific
%     scaling factor for subsequent resizing.

% (3) Apply the same actor-specific scaling factor
%     to all visual clips of the corresponding actor
%     to normalize the mean facial width to the
%     expected value (400 pixels).

% (4) Maintain the original video resolution
%     (1280 x 720) through cropping or padding
%     after proportional resizing.

% Preallocation 
FacialSizeMeasuresSummary = zeros(Actors, ExpectedClipsFilesPerActor);

for A = 1:Actors

    ActorFolder = fullfile(OriginalClipsFolder, sprintf('A%d', A));

    SpecificActorClips = dir(fullfile(ActorFolder,'*.mp4'));
    % Registering all video clips of the specific actors
    % and stored them in a matrix form for later recruitment

    for C = 1:numel(SpecificActorClips)

        CurrentFilePath = fullfile(SpecificActorClips(C).folder,...
            SpecificActorClips(C).name);

        CurrentVideo = VideoReader(CurrentFilePath);
        % recruitment of video clips of the specific actor one by one

        if CurrentVideo.Width ~= 1280 || CurrentVideo.Height  ~= 720
            
            error('Unexpected resolution for Actor %d, Clip %s.', A,...
                SpecificActorClips(C).name);
        
        end

        CurrentVideo.CurrentTime = CurrentVideo.Duration / 2;

        CurrentFrame = readFrame(CurrentVideo);

        imshow(CurrentFrame);
        
        % Starting measuring width of the specific faces of the specific actor in the specific video clip
        title(sprintf('Actor %d | %s - Click both facial edges', ...
            A, SpecificActorClips(C).name), ...
            'Interpreter', 'none');

        [x, ~] = ginput(2);

        FacialSizeMeasuresSummary(A, C) = abs(x(2) - x(1));
        % Plug the facial size measure into corresponding cell within the
        % facial size summary matrix
    end
end

% Calculation of facial size mean for each actors across clips
ClipFacialSizeMean = zeros(Actors, 1);

for A = 1:Actors

    ClipFacialSizeMean(A) = mean(FacialSizeMeasuresSummary(A,:));

end

ActorSpecificScalingFactor = TargetActorFaceSize ./ ClipFacialSizeMean;

%% STEP4 FORMAL NORMALIZATION

for A = 1:Actors

    CurrentScalingFactor = ActorSpecificScalingFactor(A);

    ActorSpecificFolder = fullfile(OriginalClipsFolder,...
        sprintf('A%d', A));

    SpecificActorVideoClips = dir(fullfile(ActorSpecificFolder, '*.mp4'));

    for N = 1:numel(SpecificActorVideoClips)

        CurrentResizingVideoPath = fullfile(SpecificActorVideoClips(N).folder,...
            SpecificActorVideoClips(N).name);

        CurrentResizingVideo = VideoReader(CurrentResizingVideoPath);

        OutputClipName = sprintf('A%d_%s', ...
            A, SpecificActorVideoClips(N).name);

        OutputClipPath = fullfile(NormalizationClipsFolder, ...
            OutputClipName);

        OutputVideo = VideoWriter(OutputClipPath, 'MPEG-4');

        OutputVideo.FrameRate = CurrentResizingVideo.FrameRate;

        OutputVideo.Quality = 95;

        open(OutputVideo);

        while hasFrame(CurrentResizingVideo) == 1

            CurrentFrame = readFrame(CurrentResizingVideo);

            ResizedFrame = imresize(CurrentFrame, ...
                CurrentScalingFactor, 'bicubic');

            [H, W, Channels] = size(ResizedFrame);

            % Horizontal adjustment (width adjustment)
            % for ensure unchanged clip resolution (1280 * 720)
            % after resizing adjustment
            if W > ClipWidth
                
                StartColumn = floor((W - ClipWidth) / 2) + 1;

                EndColumn = StartColumn + ClipWidth - 1;

                ResizedFrame = ResizedFrame(:, StartColumn:EndColumn, :);
            
            elseif W < ClipWidth

                PadLeft = floor((ClipWidth - W) / 2);

                PadRight = ClipWidth - W - PadLeft;

                ResizedFrame = padarray(ResizedFrame, ...
                    [0, PadLeft], 'replicate', 'pre');

                ResizedFrame = padarray(ResizedFrame, ...
                    [0, PadRight], 'replicate', 'post');
            end

            % Vertical adjustment (Height adjustment)
            % for ensure unchanged clip resolution (1280 * 720)
            % after resizing adjustment
            if H > ClipHeight

                StartRow = floor((H - ClipHeight) / 2) + 1;

                EndRow =  StartRow + ClipHeight - 1;

                ResizedFrame = ResizedFrame(StartRow:EndRow, :, :);

            elseif H < ClipHeight

                PadUpward = floor((ClipHeight - H) / 2);
                PadDownward = ClipHeight - PadUpward - H;

                ResizedFrame = padarray(ResizedFrame,...
                    [PadUpward, 0], 'replicate', 'pre');

                ResizedFrame = padarray(ResizedFrame,...
                    [PadDownward, 0], 'replicate', 'post');
            end
            % It is expected that for each video frame, the resolution should be controlled

            % Combine single adjusted frames together back to a coherent adjusted video clip
            writeVideo(OutputVideo, ResizedFrame);

        end

            close(OutputVideo);

            fprintf('Normalization completed: %s\n', ...
                OutputClipName);
     end
end


%% STEP5 NORMALIZATION VERIFICATION

% Re-measure the facial width of each normalized visual clip
% and verify whether the actor-specific mean facial width
% approximates the expected facial width (400 pixels).

NormalizedFacialSizeMeasurements = ...
    zeros(Actors, ExpectedClipsFilesPerActor);

figure;

for A = 1:Actors

    SpecificActorNormalizedClips = dir(fullfile( ...
        NormalizationClipsFolder, ...
        sprintf('A%d_*.mp4', A)));


    for N = 1:numel(SpecificActorNormalizedClips)

        CurrentNormalizedClipPath = fullfile( ...
            SpecificActorNormalizedClips(N).folder, ...
            SpecificActorNormalizedClips(N).name);

        CurrentNormalizedVideo = VideoReader(CurrentNormalizedClipPath);

        CurrentNormalizedVideo.CurrentTime = ...
            CurrentNormalizedVideo.Duration / 2;

        CurrentNormalizedFrame = readFrame(CurrentNormalizedVideo);

        imshow(CurrentNormalizedFrame);

        title(sprintf('Actor %d | %s', ...
            A, SpecificActorNormalizedClips(N).name), ...
            'Interpreter', 'none');

        % Measure normalized facial width

        [x, ~] = ginput(2);

        NormalizedFacialSizeMeasurements(A, N) = ...
            abs(x(2) - x(1));

    end

end

%% Calculate actor-specific normalized mean facial width

NormalizedFacialSizeMean = ...
    mean(NormalizedFacialSizeMeasurements, 2);

% Calculate deviation from the expected facial width

NormalizationDeviation = NormalizedFacialSizeMean - 400;

%% Summarize normalization results

NormalizationVerificationSummary = table( ...
    (1:Actors)', ...
    ClipFacialSizeMean, ...
    ActorSpecificScalingFactor(:), ...
    NormalizedFacialSizeMean, ...
    NormalizationDeviation, ...
    'VariableNames', ...
    {'Actor', ...
    'OriginalMean', ...
    'ScalingFactor', ...
    'NormalizedMean', ...
    'Deviation'});

disp(NormalizationVerificationSummary);
%% STEP6 GAUSSIAN BLURENESS APPLICATION

%% STEP6.1 PARAMETERS INITIALIZATION
ReferenceFaceSize = 400;

CPFLevels = [Inf, 6.7, 4, 2.7];

GaussianSigmas = ReferenceFaceSize * sqrt(log(2)) ./ ...
    (sqrt(2) * pi * CPFLevels);
% The Gaussian sigma conversion formula was adopted
% from the visual stimulus manipulation code provided
% by Yoshihara et al. (2026).

VisualManipulationLevelNumber = numel(CPFLevels);

disp(GaussianSigmas);

for L = 1:VisualManipulationLevelNumber

    CurrentSigma = GaussianSigmas(L);

    CurrentLevelFolder = fullfile(BlurredClipsFolder,...
        sprintf('%g', CPFLevels(L)));

    if isfolder(CurrentLevelFolder) == 0
        mkdir(CurrentLevelFolder);
    end

    NormalizedClips = dir(...
        fullfile(NormalizationClipsFolder, '*.mp4'));
    
        for N = 1:numel(NormalizedClips)

            CurrentClipPath = fullfile(NormalizedClips(N).folder,...
                NormalizedClips(N).name);

            CurrentVideoClip = VideoReader(CurrentClipPath);

            OutputClipPath = fullfile(CurrentLevelFolder,...
                NormalizedClips(N).name);

            OutputVideo = VideoWriter(OutputClipPath, 'MPEG-4');

            OutputVideo.FrameRate = CurrentVideoClip.FrameRate;

            OutputVideo.Quality = 95;

            open(OutputVideo);

            while hasFrame(CurrentVideoClip) == 1
                
                CurrentFrame = readFrame(CurrentVideoClip);

                if CurrentSigma == 0 % When unfiltered level

                    BlurredFrame = CurrentFrame;
                
                else

                    BlurredFrame = imgaussfilt(CurrentFrame, CurrentSigma);
                end
       
                writeVideo(OutputVideo,BlurredFrame);
            end
         
         close(OutputVideo)

         fprintf('CPF %g completed: %s\n', ...
             CPFLevels(L), NormalizedClips(N).name);
        end
end

%END


           















       
    

       

         
              

               

           






        


            










       
       

