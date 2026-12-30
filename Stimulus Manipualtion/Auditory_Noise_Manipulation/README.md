# Auditory Stimulus Noise & SNR Implementation 

## OVERVIEW & BACKGROUND

A reduction in the reliability or clarity of auditory information can impair auditory perception, potentially resulting in increased perceptual ambiguity and greater difficulty in discriminating target auditory information in the presence of competing auditory signals (Shojaei et al., 2016).

In diverse domains of psychophysical research, such as language comprehension and emotion identification, background noise is introduced and systematically manipulated so that corresponding changes in perceptual performance can be observed and analyzed.

A complete noise-based manipulation of auditory information essentially involves two steps:

(1) **The introduction of background noise:** What type of background noise should be introduced to the target auditory message?

(2) **The manipulation of background noise intensity:** How should the relative strength of the background noise be manipulated to make the target auditory message more or less reliable or clear?

Here, in the folder `Auditory_Noise_Manipulation`, a series of MATLAB scripts is provided, ranging from the initial synthesis of background noise to the final batch processing of auditory stimuli across different SNR levels. Together, these scripts constitute an integrated workflow for noise-based auditory stimulus manipulation.

### BACKGROUND NOISE SYNETHESIS (`Multiple_Talker_Babble_Noise_Synthesis.m`)

#### WHY? 

Different types of background noise may introduce different forms of interference with auditory perception. In psychophysical research, two commonly distinguished mechanisms of auditory masking are (1) energetic masking and (2) informational masking (Brungart, D. S. 2001).

Background noise in the form of white or pink noise has been widely used to induce primarily energetic masking (Alm & Behne, 2015; K et al., 2023; Brown et al., 2021). However, considering that background noise in real-world listening environments often involves both energetic and informational masking, such manipulation may be limited in its ecological validity when investigating auditory perception in natural social environments.

Therefore, here, with ecological validity in mind, `Multiple_Talker_Babble_Noise_Synthesis.m` provides a way to synthesize multi-talker babble noise, intending to mimic background noise commonly encountered in, for example, cocktail parties or other crowded social environments.

#### WHAT?
`Multiple_Talker_Babble_Noise_Synthesis.m` allows for the synthesis of n-talker babble noise, where n represents the number of talkers incorporated into the synthesized background noise.

**Key functionalities:**

- **Customizable number of talkers:** Users can specify the number of talkers according to their experimental requirements.
- **Automatic duration matching:** Raw auditory tracks of different durations are automatically matched in duration before synthesis.
- **Relative file paths:** All file paths are relative, allowing the MATLAB script to be reused without manually modifying absolute file paths, provided that the required folder structure is maintained.

**NOTICE:**

Users are required to create a folder containing the raw auditory tracks. The number of auditory tracks should correspond to the number of talkers (n) intended for babble noise synthesis.

In the current implementation, eight independent speech recordings (four male and four female talkers) were selected from the publicly available LibriSpeech corpus (Panayotov et al., 201; https://www.openslr.org/12) as the original auditory tracks for multi-talker babble noise synthesis. However, users may select alternative auditory tracks according to their specific experimental requirements.

### HOW

To synthesize n-talker babble noise, several procedures are required, ranging from the preprocessing of individual auditory tracks to their final combination and normalization. Here, the entire synthesis procedure is divided into eight sections.

**(1) Parameters Initialization**

Several parameters can be assigned depending on users' experimental requirements:

| Parameter | Default | Description |
|---|---|---|
| `Fs` | 44100 Hz | Common sampling rate |
| `durationSec` | `[]` | Desired duration of babble noise |
| `outputRMS` | 0.10 | Desired overall RMS |
| `crossfadeMs` | 20 ms | Crossfade duration |

**(2) File Path Initialization**

All file paths are defined relative to the location of the MATLAB script. Users only need to create the `Raw_Auditory_Tracks` folder, while the output folder will be automatically created by MATLAB.

**(3) Automatic File Detection**

MATLAB automatically detects all FLAC and WAV files within the input folder. Here, the number of detected auditory tracks determines the number of talkers incorporated into the synthesized babble noise.

**(4) Auditory Track Preprocessing**

Considering that raw auditory tracks may differ in their acoustic properties, several preprocessing procedures are applied:

- Conversion of auditory tracks to mono.
- Resampling to a common sampling rate.
- Removal of DC offset.
- Identification of active speech using a 20-ms moving RMS envelope with a relative threshold of −35 dB.
- Removal of leading and trailing silence.

**(5) Automatic Duration Matching**

In order to combine different auditory tracks, their durations should be matched. Here, two situations are considered:

- If no specific duration is assigned, the shortest preprocessed auditory track determines the duration of the synthesized babble noise.
- If a specific duration is assigned, longer auditory tracks are randomly cropped, while shorter auditory tracks are repeated with crossfades when necessary.

**(6) Multi-talker Babble Noise Synthesis**

Considering that the original intensity of individual auditory tracks may differ, directly combining these tracks may result in certain talkers contributing disproportionately to the synthesized babble noise.

Therefore, before synthesis, each auditory track is normalized based on its active speech RMS:

$$
\hat{x}_i(t)=\frac{x_i(t)}{RMS_i}
$$

Then, all normalized auditory tracks are combined:

$$
b(t)=\frac{1}{\sqrt{n}}\sum_{i=1}^{n}\hat{x}_i(t)
$$

Here, $n$ refers to the number of talkers, and $\hat{x}_i(t)$ refers to the normalized auditory waveform of the $i$-th talker.

**(7) Final Normalization**

After synthesis, the overall RMS of the babble noise is further manipulated to match the desired RMS assigned by the user.

$$
b_{\mathrm{final}}(t)=\tilde{b}(t)\times\frac{RMS_{\mathrm{target}}}{RMS_b}
$$

Here, $\tilde{b}(t)$ refers to the synthesized waveform after DC removal and onset/offset fading, and $RMS_b$ refers to its corresponding RMS.

An additional peak amplitude adjustment is applied when necessary to prevent clipping. In such cases, the actual output RMS may be lower than the desired RMS.

**(8) Export & Verification**

The synthesized babble noise is automatically exported as a 24-bit WAV file. Several corresponding acoustic properties are reported:

- Duration
- Sampling rate
- Final RMS
- Peak amplitude

The synthesized babble noise can then be used as background noise for subsequent SNR manipulation, which will be introduced in the following sections.

### SIGNAL-TO-NOISE RATIO (SNR) LEVEL MANIPULATION
(`mix_together.m` & `batch_mix.m`)

#### WHY?

After the synthesis of background noise, the next methodological question is how to manipulate the relative strength of background noise in order to make the target auditory message more or less reliable or clear.

Here, the signal-to-noise ratio (SNR) is introduced as an acoustic index quantifying the relative strength of the target auditory signal and background noise.

Considering that differences in perceptual performance may also result from differences in the original intensity of auditory stimuli, the RMS of the target auditory signal is held constant across different SNR conditions. Therefore, SNR manipulation is achieved by manipulating the RMS of background noise rather than that of the target auditory signal.

In diverse domains of psychophysical research, depending on the experimental design, a large number of auditory stimuli may need to be processed across multiple SNR levels. Therefore, here, two corresponding MATLAB files are provided for individual and batch SNR processing, respectively.

#### WHAT?

`mix_together.m` and `batch_mix.m` collectively provide a general-purpose framework for SNR manipulation, ranging from the processing of individual auditory stimuli to the systematic processing of multiple auditory stimuli across different experimental conditions.

**`mix_together.m` — Individual SNR Processing**

- Automatic matching of sampling rates, channels, and durations between the target auditory signal and background noise.
- Normalization of the target auditory signal to a constant RMS.
- Manipulation of background noise RMS according to the assigned SNR level.
- Verification of the achieved SNR and peak amplitude.

**`batch_mix.m` — Batch SNR Processing**

- Automatic recruitment of `mix_together.m` for individual SNR manipulation.
- Customizable experimental parameters depending on the experimental design.
- Systematic application of multiple SNR levels to a collection of auditory stimuli.
- Automatic file naming and export.
- Script-relative file paths for portability.

**NOTICE — Domain-General Applicability**

Although the current implementation of `batch_mix.m` specifically includes emotion labels, actor IDs, and sentence IDs, these parameters are introduced according to the requirements of my original experimental design rather than being inherent requirements of SNR manipulation.

For other research purposes, such as language comprehension, speech perception, or auditory discrimination, these parameters can be replaced, removed, or extended depending on the corresponding experimental design. The associated processing loops, file naming procedures, and file number calculations should be adjusted accordingly.

Here, the current implementation serves as an example of how a general SNR manipulation function can be incorporated into a specific experimental design. The underlying SNR manipulation procedure itself is independent of these experimental categories.

#### HOW?

Here, the entire SNR manipulation procedure is divided into two parts.

##### (1) Individual SNR Processing (`mix_together.m`)

Before combining the target auditory signal and background noise, several preprocessing procedures are applied:

- Matching sampling rates and audio channels.
- Matching the duration of background noise to that of the target auditory signal.

Considering that the original RMS of different auditory stimuli may differ, each target auditory signal is first normalized to a constant RMS:

$$
\hat{x}(t)=\frac{x(t)}{RMS(x)}\times RMS_{\mathrm{target}}
$$

Here, the target RMS is assigned as 0.01 in the current implementation.

SNR is mathematically defined as:

$$
SNR_{\mathrm{dB}}=20\log_{10}\left(\frac{RMS_{\mathrm{signal}}}{RMS_{\mathrm{noise}}}\right)
$$

Therefore, given a constant signal RMS and a desired SNR level, the corresponding noise RMS can be calculated as:

$$
RMS_{\mathrm{noise,target}}=RMS_{\mathrm{target}}\times10^{-SNR_{\mathrm{dB}}/20}
$$

The background noise is then normalized accordingly:

$$
\hat{n}(t)=\frac{n(t)}{RMS(n)}\times RMS_{\mathrm{noise,target}}
$$

Finally, the two auditory tracks are combined:

$$
y(t)=\hat{x}(t)+\hat{n}(t)
$$

Several corresponding acoustic properties, including the achieved SNR, signal RMS, and peak amplitude, are reported for preliminary verification.

If the combined auditory signal approaches clipping, processing is interrupted rather than applying individual amplitude rescaling, in order to maintain consistent target signal RMS across experimental conditions.

##### (2) Batch SNR Processing (`batch_mix.m`)

Depending on the experimental design, different dimensions of auditory stimuli may be involved. Here, a series of nested for-loops is implemented to iterate through all specified combinations of stimulus categories and SNR levels.

**General Processing Procedure:**

- Registration of `mix_together.m` into the MATLAB search path through its containing directory.
- Location of original auditory stimuli based on the assigned experimental parameters and folder structure.
- Selection of background noise for subsequent processing.
- Repeated recruitment of `mix_together.m` for each combination of auditory stimulus and SNR level.
- Automatic naming and export of processed auditory stimuli.

**Current Implementation — Auditory Emotion Identification**

| Experimental Parameter | Current Assignment |
|---|---|
| `actors` | `1:3` |
| `emotions` | `{'SAD', 'FEAR'}` |
| `sentences` | `1:2` |
| `SNRs` | `[0 -5 -10 -15]` dB |

Here, the expected number of processed auditory stimuli is:

$$
N_{\mathrm{processed}}=N_A\times N_E\times N_S\times N_{\mathrm{SNR}}
$$

However, this experimental structure is not a necessary component of SNR manipulation itself. Users may modify the corresponding experimental parameters and processing structure according to their own research purposes while retaining the original SNR manipulation function.

Together with `Multiple_Talker_Babble_Noise_Synthesis.m`, these two MATLAB files constitute an integrated and reusable framework for noise-based auditory stimulus manipulation.


Alm, M., & Behne, D. (2015). Do gender differences in audio-visual benefit and visual influence in audio-visual speech perception emerge with age? Frontiers in Psychology, 6, Article 1014. https://doi.org/10.3389/fpsyg.2015.01014

Brown, V. A., Van Engen, K. J., & Peelle, J. E. (2021). Face mask type affects audiovisual speech intelligibility and subjective listening effort in young and older adults. Cognitive Research: Principles and Implications, 6(1), Article 49. https://doi.org/10.1186/s41235-021-00314-0

Brungart, D. S. (2001). Informational and energetic masking effects in the perception of two simultaneous talkers. The Journal of the Acoustical Society of America, 109(3), 1101–1109. https://doi.org/10.1121/1.1345696

K, A., Prasad, S., & Chakrabarty, M. (2023). Trait anxiety modulates the detection sensitivity of negative affect in speech: An online pilot study. Frontiers in Behavioral Neuroscience, 17, Article 1240043. https://doi.org/10.3389/fnbeh.2023.1240043

Panayotov, V., Chen, G., Povey, D., & Khudanpur, S. (2015). LibriSpeech: An ASR corpus based on public domain audio books. In 2015 IEEE International Conference on Acoustics, Speech and Signal Processing (ICASSP) (pp. 5206–5210). IEEE. https://doi.org/10.1109/ICASSP.2015.7178964

Shojaei, E., Ashayeri, H., Jafari, Z., Zarrin Dast, M. R., & Kamali, K. (2016). Effect of signal to noise ratio on the speech perception ability of older adults. Medical Journal of the Islamic Republic of Iran, 30, Article 342. https://pmc.ncbi.nlm.nih.gov/articles/PMC4898833/

## DATASET RESOURCES

- [LibriSpeech ASR Corpus — OpenSLR](https://www.openslr.org/12/)