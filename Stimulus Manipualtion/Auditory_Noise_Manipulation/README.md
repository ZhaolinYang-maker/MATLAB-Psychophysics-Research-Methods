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
`Multiple_Talker_Babble_Noise_Synthesis.m` allows for synethesis n-multiple babble talker noise. Here, n means the number of talker. WIth the codes, you can assign the number of talker. And with the codes, the duration of raw auditory files will have duration matching automatically.

NOTICE: You may have to create one folder including raw auditory tracks and the number of auditory tracks should be the same as the n-talker babble noise you want to synethesize. Here, in the current implementation, six independent speech recordings (four male and four female talkers) were selected from the publicly available LibriSpeech corpus (Panayotov et al., 2015; https://www.openslr.org/12) as the original auditory tracks for multi-talker babble noise synthesis. (3 males and 3 females)

The path are all relative path so the MATLAB code itself can be directly used.