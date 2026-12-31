# PSYCHOPHYSICS OF EMOTION
## OVERVIEW & BACKGROUND
In this folder, I have constructed several experimental paradigms for the study of emotion psychophysics, allowing for the examination of how individuals subjectively perceive and interpret physically presented emotional information, and how such perceptual processes may differ depending on different conditions in terms of the conveyed emotional information or the perceivers themselves.

Here, different experimental paradigms are implemented to systematically manipulate the physical properties of emotional stimuli and examine corresponding changes in subjective perceptual performance.

## CONCEPTUAL & METHODOLOGICAL BACKGROUND
NOTICE: In this folder, all MATLAB scripts are primarily intended to examine emotional information processing from a psychophysical perspective. Therefore, the current implementations specifically serve emotion perception studies and may not be directly applicable to other research domains, such as language comprehension or other forms of sensory perception, without corresponding modifications. However, the underlying experimental logic and methodological approaches are derived from general principles of psychophysics.

Specifically, here, several complementary methodological approaches are introduced, allowing for the examination of individual perceptual performance from different perspectives.

### (1) Recognition Accuracy
* How accurately can an individual identify the physically presented emotional information? This approach focuses on objectively quantifiable performance (e.g., recognition accuracy) in identifying physically presented stimuli across different experimental conditions.

NOTICE: Not all psychophysical studies are necessarily interested in recognition accuracy. Depending on the research purpose, some studies may instead focus on the proportion of a particular response.

The latter focuses on examining how individuals utilize and the available physical stimulus information evidence when making subjective perceptual interpretation, and how such response patterns may differ across experimental conditions or across individuals.

### (2) Psychometric Functions
Depending on the research purpose, psychometric functions can be utilized to address different research questions. Nevertheless, the general idea is to establish a mathematical relationship between the physical properties of stimuli and individuals' behavioral responses (e.g., recognition accuracy or the proportion of a particular response), thereby connecting objectively measurable stimulus properties with subjective perceptual processes.

Through the construction and comparison of psychometric functions, researchers can further examine how such relationships may differ across experimental conditions or across individuals.

For more information about psychometric functions, please refer to Psychophysics https://cim.mcgill.ca/~langer/546/13-psychophysics-notes.pdf Psychophysics-COMP 546 Lecture Notes, McGill University (Langer, 2018).

### (3) Signal-Detection-Theory (SDT)
SDT provides an approach to dissociating perceptual sensitivity from response bias. Specifically, SDT allows for the separate examination of an individual's ability to perceptually discriminate between distinct physical stimulus states (i.e., sensitivity, d') and the individual's tendency to make one particular response over another (i.e., response bias, quantified by criterion C).

One particularly interesting aspect of SDT is that, although conventionally introduced in the context of detection tasks in psychophysics, its underlying logic can also be applied to other domains of psychophysical research. Here, depending on the research purpose, "signal" and "noise" can be operationally defined to represent two distinct physical stimulus states. In this way, researchers can examine individual perceptual discriminability separately from response bias under the assumptions of SDT.

In the psychophysics of emotion paradigms constructed here, SDT-related measures are specifically used to provide complementary information about individual perception of emotional information and how such perceptual performance may change across different experimental conditions, such as with the introduction of sensory interference.

For more information about SDT, please refer to Signal Detection Theory (David Heeger, New York University).

## Experimental Paradigms

Following the conceptual and methodological background introduced above, the two MATLAB scripts, `AUDITORY_NOISE_TESTING.m` and `VISUAL_BLUR_TESTING.m`, provide examples of how these approaches can be incorporated into experimental paradigms examining emotion perception under different sensory conditions.

Specifically, `AUDITORY_NOISE_TESTING.m` examines auditory emotion recognition across different signal-to-noise ratios (SNRs), while `VISUAL_BLUR_TESTING.m` examines visual emotion recognition across different levels of Gaussian blur. In both paradigms, participants are required to identify the emotion expressed by a person following the presentation of each stimulus.

The general idea is to manipulate the available sensory information and examine how individual behavioral responses change with such manipulation. Here, recognition accuracy describes performance at each degradation level, psychometric functions describe its relationship with the physical stimulus manipulation, and SDT-related measures provide complementary information about perceptual sensitivity and response bias.

### (1) Why Are These Paradigms Included?

Depending on the research purpose, these paradigms can serve two related purposes.

First, they can be used to investigate the relationship between sensory degradation and individual emotion recognition performance. For example, researchers may be interested in whether identifying one emotion becomes more difficult than identifying another when auditory information is masked by noise or visual information is blurred.

Second, they can be used for piloting, manipulation checks, and subsequent stimulus selection or refinement. Here, the purpose is to examine whether the selected degradation levels produce useful differences in performance and whether such patterns differ across actors. In this way, researchers can use the behavioral results to inform the selection of stimuli and conditions for a subsequent experiment.

**NOTICE:** The scripts organize and analyze the collected responses, but they do not automatically determine which stimuli should be retained. Such decisions depend on the research question and the intended experimental design. Likewise, a change in accuracy alone does not establish which perceptual or decision processes produced that change.

### (2) Shared Experimental Procedure

Both scripts implement a single-stimulus, two-category identification task. The current emotion pair is `SAD` and `FEAR`, with one pair used throughout each session.

Each trial consists of:

1. Presentation of a fixation cross for 0.5 seconds.
2. Presentation of an auditory clip or a visual clip.
3. Presentation of the two response alternatives after the clip has finished.
4. Collection of the participant's response and evaluation of its accuracy.

Participants press **F** for the first emotion label and **J** for the second. With the current settings, these correspond to `SAD` and `FEAR`, respectively. The response mapping remains fixed throughout the session, and participants can take a self-paced break between blocks.

Here, accuracy is coded as `1` when the response matches the stimulus emotion label and `0` when it does not. The scripts wait for a valid F or J response; they do not impose a response deadline or record reaction time.

Although `AUDITORY_NOISE_TESTING.m` describes the task as `2AFC,` each trial presents only one stimulus for classification into two categories. This distinction is relevant to the analysis: both scripts use the Palamedes function `PAL_SDT_1AFC_PHFtoDP` with hit and false-alarm rates, rather than an SDT conversion for a two-interval comparison task.

### (3) Auditory Emotion Recognition Across SNR Levels — `AUDITORY_NOISE_TESTING.m`

`AUDITORY_NOISE_TESTING.m` presents previously processed auditory stimuli at different SNR levels. The noise manipulation is already contained in the audio files; `AUDITORY_NOISE_TESTING.m` does not mix noise into the stimuli during the experiment.

The current SNR levels are `0`, `-5`, `-10`, and `-15` dB. Lower SNR indicates less signal relative to noise. Here, the purpose is to examine how emotion recognition changes as the auditory information becomes more difficult to distinguish from the added noise. The 0 dB condition is an equal signal-to-noise ratio, rather than a noise-free baseline.

Trials are grouped by **Emotion × SNR**, randomized within each group, allocated equally across blocks, and then randomized within each block. In this way, each block contains the same number of trials from each Emotion × SNR condition. Actor and sentence identities are mixed, but their distribution is not explicitly balanced within each block.

**NOTICE:** Randomization in `AUDITORY_NOISE_TESTING.m` requires exact block balance. The block size must be divisible by the number of Emotion × SNR combinations, and each combination must contain enough trials for equal allocation across all blocks. Although `AUDITORY_NOISE_TESTING.m` calculates the number of blocks using `ceil`, its balance checks do not permit an arbitrary shorter final block.

During presentation, fixation remains visible while the audio plays. Playback uses the macOS command `/usr/bin/afplay`, and the response alternatives appear after that command finishes. Therefore, `AUDITORY_NOISE_TESTING.m` requires macOS unless the playback section is adapted for another operating system.

### (4) Visual Emotion Recognition Across Blur Levels — `VISUAL_BLUR_TESTING.m`

Before visual testing, the stimuli are first normalized to a common reference face size of 400 pixels and then processed with Gaussian blur at the selected CPF levels. Here, the purpose of normalization is to establish a common spatial reference before introducing different levels of visual degradation. In this way, the subsequent blur manipulation is defined relative to the same reference face size across stimuli.

`VISUAL_BLUR_TESTING.m` follows this stimulus preparation stage by reading and presenting the already processed video clips. The normalization and blur processing are therefore completed before testing, while `ReferenceFaceSize = 400` in the testing script carries the same spatial reference into the analysis. Specifically, this value is used to convert CPF levels into Gaussian sigma for psychometric curve fitting and visualization; it does not resize or blur the videos during the testing session.

`VISUAL_BLUR_TESTING.m` presents previously processed video clips at different spatial-frequency cutoff levels, represented in `VISUAL_BLUR_TESTING.m` as CPF. The current levels are `Inf`, `6.7`, `4`, and `2.7`.

Here, lower finite CPF values represent stronger Gaussian blur in the intended stimulus manipulation. The `Inf` condition represents the intended no-added-blur baseline and is mapped to a Gaussian sigma of zero in the analysis. These condition labels should be checked against the actual preprocessing procedure, since `VISUAL_BLUR_TESTING.m` reads existing clips rather than applying or verifying their blur.

Unlike `AUDITORY_NOISE_TESTING.m`, `VISUAL_BLUR_TESTING.m` randomizes the complete trial table once and then divides it into blocks. Therefore, conditions are balanced across the complete session when the input stimulus set is complete, but equal numbers of each Emotion × CPF condition are not guaranteed within each block. A shorter final block is supported.

`VISUAL_BLUR_TESTING.m` uses MATLAB `VideoReader` to read image frames and displays them in a figure. Embedded audio is not played. Frame presentation is paced using the video's nominal frame rate and elapsed playback time. This provides a visual-only piloting procedure, but it does not guarantee synchronization with the monitor refresh rate; slow decoding or drawing can extend playback.

### (5) Current Experimental Settings

The following values reflect the executable parameter assignments in the supplied scripts. Some comments retain trial counts from earlier settings.

| Setting | `AUDITORY_NOISE_TESTING.m` | `VISUAL_BLUR_TESTING.m` |
|---|---|---|
| Actors | 3 | 3 |
| Sentences per actor and emotion | 2 | 2 |
| Emotion labels, in response order | SAD, FEAR | SAD, FEAR |
| Degradation levels | 0, −5, −10, −15 dB | Inf, 6.7, 4, 2.7 CPF |
| Repetitions of each unique stimulus | 1 | 2 |
| Unique stimulus files | 48 | 48 |
| Total trials per participant | 48 | 96 |
| Trials per block | 16 | 32 |
| Number of blocks | 3 | 3 |
| Trials per actor × emotion × degradation level | 2 | 4 |

For both paradigms, total trial number is calculated as:

`Actors × Sentences × Emotions × Degradation levels × Repetitions`

These parameters can be modified depending on the research purpose. However, changes should also be reflected in the available stimulus files, their naming conventions, and, for `AUDITORY_NOISE_TESTING.m`, the block-balancing constraints. Both scripts currently assume exactly two response categories.

## Common Analytical Framework

After the experimental session, responses are combined across blocks and reorganized by actor. Analyses are then conducted separately for each participant and actor, with sentences and repetitions pooled within each degradation level.

### (1) Recognition Accuracy and SDT-Related Measures

The first emotion label is operationally defined as the **signal** category, while the second is defined as the **noise** or reference category. With the current settings, the response patterns are organized as follows:

| Presented emotion | Participant response | SDT classification |
|---|---|---|
| SAD | SAD | Hit |
| SAD | FEAR | Miss |
| FEAR | SAD | False alarm |
| FEAR | FEAR | Correct rejection |

**NOTICE:** “Noise“ in this SDT classification refers to the reference emotion category. It should be distinguished from the physical auditory noise added to the sound files. A FEAR stimulus still contains emotional information.

For each actor and degradation level, both scripts calculate emotion-specific recognition accuracy from the uncorrected counts. For the signal emotion, this is the number of hits divided by the number of signal trials; for the reference emotion, it is the number of correct rejections divided by the number of reference trials. `VISUAL_BLUR_TESTING.m` additionally saves overall accuracy for that actor × CPF condition.

For SDT estimation, both scripts apply the following correction:

`HitRate = (nHit + 0.5) / (n_signal + 1)`

`FalseAlarmRate = (nFalseAlarm + 0.5) / (n_noise + 1)`

These corrected rates are passed to Palamedes to estimate sensitivity (`dp`, or d′) and response criterion (`C`). The saved miss and correct-rejection rates are complements of the corrected rates, while the saved emotion-specific accuracy values remain uncorrected proportions. Therefore, these columns need not be numerically identical even when they describe related response outcomes.

Under the SDT convention used here, a positive criterion indicates a tendency away from the first, signal-category response, while a negative criterion indicates a tendency toward it. These estimates should be interpreted with the category assignment and model assumptions in mind, rather than as a complete separation of underlying psychological processes.

### (2) Psychometric Curve Fitting

For each actor, the scripts fit a separate binomial logistic regression for each emotion using the number of correct responses and the total number of trials at each degradation level. MATLAB `glmfit` estimates the model, and `glmval` generates the fitted curve.

In `AUDITORY_NOISE_TESTING.m`, the predictor is SNR in dB. In `VISUAL_BLUR_TESTING.m`, CPF is converted to Gaussian sigma using:

`sigma = 400 × sqrt(log(2)) / (sqrt(2) × pi × CPF)`

Here, as aformentioned, `400` is the reference face size assumed in `VISUAL_BLUR_TESTING.m`. Its correspondence with stimulus preprocessing should be verified before interpreting the scale. The regression in `VISUAL_BLUR_TESTING.m` is fitted against **sigma**, while the figures display the corresponding **CPF labels** at sigma-based positions. It is therefore not a logistic regression directly on CPF.

The figures generated by `AUDITORY_NOISE_TESTING.m` reverse the SNR axis, and those generated by `VISUAL_BLUR_TESTING.m` increase sigma from left to right. With the current settings, both displays consequently progress toward stronger degradation from left to right.

These fits describe **emotion-specific recognition accuracy**, rather than the overall proportion of SAD responses. They use a standard logistic model without a fixed 0.5 lower asymptote or a lapse parameter. The scripts do not automatically estimate perceptual thresholds, confidence intervals, goodness-of-fit statistics, or group-level effects. The d′ and criterion figures connect the estimates across conditions; they are not additional fitted psychometric models.

## Requirements and Running the Scripts

Both scripts require MATLAB with a graphical desktop, the Statistics and Machine Learning Toolbox for `glmfit` and `glmval`, and a local `Palamedes` folder containing the required SDT function. `AUDITORY_NOISE_TESTING.m` additionally requires macOS `afplay`; `VISUAL_BLUR_TESTING.m` requires video files that MATLAB `VideoReader` can decode.

Place the scripts and their supporting folders in the following arrangement:

```text
experiment/
├── AUDITORY_NOISE_TESTING.m
├── VISUAL_BLUR_TESTING.m
├── Palamedes/
├── Processed_A/
│   ├── A1_S1_SAD_SNR+0.wav
│   ├── A1_S1_SAD_SNR-5.wav
│   └── ...
└── Processed_V/
    └── BlurredClipsFolder/
        ├── Inf/
        ├── 6.7/
        ├── 4/
        └── 2.7/
            ├── A1_SAD_S1.mp4
            └── ...
```

Auditory filenames follow `A{actor}_S{sentence}_{emotion}_SNR{signed level}.wav`. The explicit plus sign in `SNR+0` is required by the filename construction. Visual filenames are parsed using their first three underscore-separated components: actor, emotion, and sentence, as in `A1_SAD_S1.mp4`. Each CPF folder must contain the expected number of MP4 files—12 with the current settings.

Before running a session, check that each intended actor × sentence × emotion combination appears exactly once at every degradation level. `VISUAL_BLUR_TESTING.m` checks file counts, but this alone does not establish that all combinations are present or correctly labeled.

Run the complete selected script and enter a new participant ID when prompted. Using letters, digits, underscores, and hyphens is suitable for both scripts; `VISUAL_BLUR_TESTING.m` explicitly validates this format and requires the first character to be a letter or digit. Existing participant result folders are rejected to prevent reuse.

`VISUAL_BLUR_TESTING.m` checks for Palamedes and `glmfit` before participant trials begin. `AUDITORY_NOISE_TESTING.m` adds the Palamedes folder to the MATLAB path but does not perform the equivalent dependency checks, so its analysis requirements should be verified beforehand.

## Data Organization and Outputs

Results from `AUDITORY_NOISE_TESTING.m` are stored under `results/<ParticipantID>/`, while results from `VISUAL_BLUR_TESTING.m` are stored under `VO_results/<ParticipantID>/`, relative to the corresponding script.

| Output | `AUDITORY_NOISE_TESTING.m` | `VISUAL_BLUR_TESTING.m` |
|---|---|---|
| Actor-specific raw CSV files | Saved after the session | Saved after the session |
| Separate block-level raw CSV files | Saved after each completed block | Not exported |
| SDT summary CSV files | One per actor × SNR | One per actor × CPF |
| Overall accuracy column in SDT summary | Not included | Included |
| Editable MATLAB figures | Three per actor | Three per actor |

Raw trial tables contain actor, sentence, emotion, degradation level (`SNR` or `CPF`), stimulus path, response, accuracy, and block number. SDT summaries contain the category assignments, trial and response counts, corrected rates, emotion-specific accuracy, d′, and criterion.

Both scripts organize these outputs into `Participant Raw Results`, `SDT-relevant Estimates`, and `visualization` folders. The three figures for each actor show emotion-specific observed and fitted accuracy, sensitivity across degradation levels, and criterion across degradation levels. Figures are saved as editable `.fig` files; PNG/PDF figures and regression coefficient tables are not automatically exported. Palamedes also returns `lnB` and `Pc`, but these values are not included in the saved summaries.

## Methodological and Practical Considerations

The current settings provide only two auditory trials or four visual trials per emotion within each actor × degradation condition. These are small denominators for individual SDT estimates and curve fitting. The rate correction prevents exact zero or one inputs to the SDT calculation, but it does not remove uncertainty caused by limited observations. Depending on the research purpose, more trials and a suitable uncertainty analysis may be needed.

The two paradigms also differ in repetitions and block randomization. Their outputs share an analytical structure, but numerical SNR and CPF values do not establish equivalent perceptual difficulty across modalities. Any direct comparison should consider these design differences and the observed behavioral performance.

Both implementations use MATLAB figures and ordinary playback or drawing routines. Neither records verified stimulus-onset timestamps or provides refresh-synchronized presentation. Playback, display, and response behavior should therefore be checked on the intended equipment, especially if precise timing is central to the research question.

`AUDITORY_NOISE_TESTING.m` calls `rng('shuffle')`; `VISUAL_BLUR_TESTING.m` uses the current MATLAB random-number state. Neither saves the initial random-number state. Exported raw tables preserve the realized trial order within their saved subsets, but reproducing a session's randomization would require additional recording of the seed or state and the complete trial schedule.

Finally, the scripts differ in protection against interrupted sessions. `AUDITORY_NOISE_TESTING.m` saves each completed block, although an unfinished block is not saved. `VISUAL_BLUR_TESTING.m` holds block results in memory and begins writing files only after all trials finish, so an interrupted session may leave no raw data on disk. Neither script currently provides automatic session recovery. These behaviors should be considered when adapting the paradigms from piloting to a longer data-collection procedure.