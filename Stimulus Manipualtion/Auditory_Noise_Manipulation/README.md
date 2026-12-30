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

### SIGNAL-NOISE RATIO(SNR) LEVEL MANIPUALTION PROCESSING
(`mix_together(SNR_PROCESSING).m` & `batch_mix(SNR_Processing).m`)

#### WHY? 
