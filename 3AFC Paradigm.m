% % % % % % % % % % % % % % % % %
% % 3AFC Contrast Oddity Task % %
% % % % % % % % % % % % % % % % %

%% PART 1: Stimulus and Corresponding Contrasts Setting (3AFC)
n_reps = 2; % Number of repetition of trials; modifiable parameter and it directly determins the number of trials
baseline = 0.5; % the brightness of baseline; modifiable parameter and it determines the brightness of backgrounfd
rf_contrast = 0.2; % The contrast of reference stimulus (20%) which is fixed and identical for 2 refernce stimulus across later task; modifiable parameter

bg_tone = repmat(baseline, 1, 3); % Setting background color
rf_tone = bg_tone + bg_tone * rf_contrast; 
% contrast definition: the difference between the brightness of the object and the background against which it is viewed, divided by the background brightness.
% i.e., contrast = (stimulus - background) / background
% Therefore: stimulus = background + contrast * background
% And here I used baseline + bg_tone * rf_contrast because the results should be equivalent to  baseline + baseline * rf_contrast in terms of row vector 

contrast = [.0025 .005 .01, .02, .04, .08, .16 .20] + rf_contrast; % I add one extra contrast value (0.2) and with addition of rf_contrast, it guarantees that the target stimulus is always brighter than reference stimulus

trials = repmat(contrast, 1, n_reps); % Total 16 trials and each contrast is guaranteed to appear for 2 equally 
trials_rnd = randsample(trials, length(trials)); % Randomization of presence of trials

% Response Collection
resp = nan(1, length(trials_rnd));
% Correct Response Collection
correct_resp = nan(1, length(trials_rnd));

% Initializing the figure for the task
figure(1), clf, hold on

set(gcf, 'Color', bg_tone,...
    'Position', [400, 120, 1000, 800]) 
set(gca, 'Color', bg_tone,...
    'xlim', [-2, 2],...
    'ylim', [-1, 3])
axis off

% Create three circles, but make them invisible firstly before the trials
% starts for setting
left = plot(-1, 0, 'o', 'MarkerSize',150, 'MarkerEdgeColor', 'none', 'MarkerFaceColor', bg_tone); hold on
middle = plot(0, 2, 'o', 'MarkerSize',150, 'MarkerEdgeColor', 'none', 'MarkerFaceColor', bg_tone); hold on
right = plot(1, 0, 'o', 'MarkerSize',150, 'MarkerEdgeColor', 'none', 'MarkerFaceColor', bg_tone);

%% PART2: Start the 3AFC Task
% Start the task (with the FOR loop)
for trial = 1:length(trials)

    % Determination if the target stimulus is left, middle, or right
    s = randi([1, 3]); % For each single trial, randomly picking one number from 1 - 3 across the looping

    % Stimulus = background + background * contrast
    target_shade = baseline + baseline * trials_rnd(trial);
    target_tone = repmat(target_shade, 1, 3);

    % Change the brightness of circles depending on S (left/middle/right)
    if s == 1
        set(left, 'MarkerFaceColor', target_tone)
        set(middle, "MarkerFaceColor", rf_tone)
        set(right, 'MarkerFaceColor', rf_tone), shg

    elseif s == 2
        set(left, 'MarkerFaceColor', rf_tone)
        set(middle, "MarkerFaceColor", target_tone)
        set(right, 'MarkerFaceColor', rf_tone), shg
    
    else
        set(left, 'MarkerFaceColor', rf_tone)
        set(middle, "MarkerFaceColor", rf_tone)
        set(right, 'MarkerFaceColor', target_tone), shg
    
    end  

    resp(trial) = input("Which circle is lighter? (From left/middle/right - 1/2/3): ");

    % Display if participants response accurate or not
    if resp(trial) == s
        disp(['Correct! ' num2str(s) ' was brighter.'])
        correct_resp(trial) = 1;
    else
        disp(['Incorrect! ' num2str(s) ' was brighter.'])
        correct_resp(trial) = 0;
    end

    % While next trial starts, "turn off" the circles
    set(left, 'MarkerFaceColor', bg_tone)
    set(middle, 'MarkerFaceColor', bg_tone)
    set(right, 'MarkerFaceColor', bg_tone)

    pause(1)
    clc
end % Run FOR loop until 16 trials have all been presented and tested

% Calculation for participants' accuracy, determining the proportion of correct response at the experiment's conclusion 
% Specifically, here, accuracy= accurate response trial/total trials

number_accurate_response = sum(correct_resp == 1); % Sum of all correct response across trials
score_accuracy = 100 * number_accurate_response / length(correct_resp);

disp(['Your accuracy is ' num2str(score_accuracy) '%'])

% ------END-----%
