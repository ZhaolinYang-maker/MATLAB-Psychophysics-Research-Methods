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