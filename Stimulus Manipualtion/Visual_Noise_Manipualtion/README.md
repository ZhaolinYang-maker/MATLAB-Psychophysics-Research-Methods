# Visual Stimulus Reliability & Gaussian Blur Implementation

## OVERVIEW & BACKGROUND

Similar to auditory information, a reduction in the reliability or clarity of visual information may introduce perceptual ambiguity and increase the difficulty of identifying or discriminating target visual information.

In diverse domains of psychophysical research, such as facial emotion identification, visual speech perception, and audiovisual integration, the reliability of visual information can be systematically manipulated through Gaussian blur, allowing corresponding changes in perceptual performance to be observed and analyzed (Yoshihara et al., 2026).

However, considering that original visual stimuli may differ in their physical properties, directly applying the same degree of Gaussian blur to different visual stimuli may not necessarily result in an equivalent degradation of visual information.

Here, a complete manipulation of visual reliability essentially involves two methodological steps:

(1) **The normalization of original visual stimuli:** How should differences in the original physical properties of visual stimuli be controlled before the actual manipulation?

(2) **The manipulation of visual clarity:** How should the degree of Gaussian blur be systematically manipulated to make the target visual information more or less reliable or clear?

Here, `Gaussian_Blur_Manipulation.m` provides an integrated workflow ranging from the initial measurement and normalization of facial size to the final application of Gaussian blur across different spatial frequency cutoff levels.

### VISUAL RELIABILITY MANIPULATION (`Gaussian_Blur_Manipulation.m`)

#### WHY?

Gaussian blur provides a way to manipulate visual clarity by attenuating high spatial frequency information while relatively preserving low spatial frequency information.

Here, high spatial frequency information refers to relatively fine visual details, while low spatial frequency information refers to relatively coarse visual features, such as the general configuration and shape of a face.

Depending on the degree of Gaussian blur applied, different amounts of fine visual information may become less accessible to the observer, potentially resulting in corresponding changes in perceptual performance.

Previous research has employed different spatial frequency cutoff levels, expressed in cycles per face-width (CPF), to investigate how the degradation of visual information influences audiovisual speech and emotion perception (Hirst et al. 2018, Stacey et al. Munhall et al. 2004, Yoshihara et al., 2026).

However, before the actual application of Gaussian blur, another methodological question should be considered: What if the original facial sizes differ across actors?

Considering that CPF quantifies spatial frequency relative to facial width rather than the absolute resolution of a visual stimulus, two video clips with the same resolution do not necessarily contain faces of the same physical size in pixels.

Therefore, applying an identical Gaussian sigma to faces of different sizes may result in different degrees of degradation relative to their facial features.

Here, in order to reduce such differences, an actor-specific facial size normalization procedure is introduced before the actual Gaussian blur manipulation.

#### WHAT?

`Gaussian_Blur_Manipulation.m` allows for the systematic manipulation of visual clarity across different CPF levels, with facial size normalization being conducted before the application of Gaussian blur.

**Key functionalities:**

- **Actor-specific facial size measurement:** Measurement of facial width across different visual clips belonging to each actor.
- **Automatic calculation of scaling factors:** Calculation of actor-specific scaling factors based on their corresponding mean facial widths.
- **Visual stimulus normalization:** Proportional resizing of visual stimuli while maintaining a common output resolution.
- **Normalization verification:** Re-measurement of facial widths after normalization.
- **Customizable CPF levels:** Users can assign different spatial frequency cutoff levels according to their experimental requirements.
- **Frame-by-frame Gaussian blur:** Application of Gaussian blur to individual video frames while retaining the original frame rate.
- **Automatic file organization:** Export of normalized and blurred visual stimuli into corresponding folders.
- **Script-relative file paths:** Reuse of the MATLAB script without manually modifying absolute file paths.

**NOTICE — Current Implementation & Domain-General Applicability**

Here, in the current implementation, dynamic facial expressions selected from the publicly available RAVDESS corpus (Livingstone & Russo, 2018) are used as the original visual stimuli.

Although the current implementation specifically includes actors, emotion labels, and sentences, these parameters are introduced according to the requirements of my original experimental design rather than being inherent requirements of Gaussian blur manipulation.

For other research purposes, such as visual speech perception or general face perception, the corresponding experimental parameters and file organization can be modified while retaining the underlying normalization and Gaussian filtering procedures.

For visual stimuli other than faces, an alternative reference dimension may be introduced according to the physical properties of the target visual information.

#### HOW?

Here, the entire visual reliability manipulation procedure is divided into six major sections, ranging from parameter initialization to the final application of Gaussian blur.

**(1) Parameters Initialization**

Several parameters can be assigned depending on users' experimental requirements.

| Parameter | Current Assignment | Description |
|---|---|---|
| `Actors` | 3 | Number of actors |
| `Sentences` | 2 | Number of sentences |
| `EmotionLabels` | `{'SAD', 'FEAR'}` | Categories of visual stimuli |
| `ClipWidth` | 1280 pixels | Output video width |
| `ClipHeight` | 720 pixels | Output video height |
| `TargetActorFaceSize` | 400 pixels | Desired mean facial width |
| `CPFLevels` | `[Inf, 6.7, 4, 2.7]` | Spatial frequency cutoff levels |

Here, the current experimental parameters are provided as an implementation example and can be modified according to different experimental designs.

**(2) Folder & File Registration**

All file paths are defined relative to the location of the MATLAB script.

Users are required to create a folder named `Original_V`, containing the original visual clips organized according to individual actors.

The corresponding output folders will be automatically created by MATLAB:

- `Processed_V/Normalization_Visual_Clips`
- `Processed_V/BlurredClipsFolder`

The number of original visual clips belonging to each actor is also checked according to the assigned experimental parameters before subsequent processing.

**(3) Facial Size Measurement & Scaling Factor Calculation**

Considering that facial width may differ not only across actors but also across different visual clips belonging to the same actor, facial width is measured individually for each original visual clip.

Here, the middle frame of each visual clip is presented, and users are required to manually select the two horizontal facial edges.

Then, the actor-specific mean facial width is calculated:

$$
\bar{W}_i=\frac{1}{N_i}\sum_{j=1}^{N_i}W_{ij}
$$

where $W_{ij}$ refers to the measured facial width of the $j$-th visual clip belonging to the $i$-th actor.

Given the original mean facial width and the desired facial width, a corresponding scaling factor can be calculated:

$$
SF_i=\frac{W_{\mathrm{target}}}{\bar{W}_i}
$$

Here, the desired mean facial width is assigned as 400 pixels.

Instead of calculating a separate scaling factor for every visual clip, the same actor-specific scaling factor is subsequently applied to all visual clips belonging to the corresponding actor.

This is intended to reduce differences in mean facial size across actors while avoiding unnecessary clip-specific resizing.

**(4) Formal Normalization**

Based on the actor-specific scaling factors calculated above, all corresponding visual clips are proportionally resized.

Considering that proportional resizing may also change the overall resolution of visual clips, additional adjustments are required:

- If the resized frame exceeds the desired resolution, central cropping is applied.
- If the resized frame is smaller than the desired resolution, padding with replicated boundary pixels is applied.

Therefore, while the facial size is manipulated through proportional resizing, the overall video resolution is maintained at 1280 × 720 pixels in the current implementation.

Here, considering the dynamic nature of the original visual stimuli, each video frame is individually processed and subsequently combined back into a coherent visual clip.

**(5) Normalization Verification**

After formal normalization, the facial width of each normalized visual clip is manually measured again using the same procedure.

Then, the corresponding actor-specific normalized mean facial width is calculated and compared with the desired facial width:

$$
D_i=\bar{W}_{i,\mathrm{normalized}}-W_{\mathrm{target}}
$$

Several corresponding properties are reported in the MATLAB Command Window:

- Original mean facial width.
- Actor-specific scaling factor.
- Normalized mean facial width.
- Deviation from the desired facial width.

This procedure allows users to examine whether the original differences in mean facial width across actors have been sufficiently reduced before the actual Gaussian blur manipulation.

**(6) Gaussian Blur Application**

After facial size normalization, the next methodological question is how to systematically assign different degrees of visual degradation.

Here, instead of directly assigning arbitrary Gaussian sigma values, the degree of Gaussian blur is expressed in terms of spatial frequency cutoff in cycles per face-width (CPF).

Based on the reference facial width and the assigned CPF level, the corresponding Gaussian sigma can be calculated:

$$
\sigma=\frac{W_{\mathrm{reference}}\sqrt{\ln(2)}}{\sqrt{2}\pi f_{\mathrm{CPF}}}
$$

where:

- $W_{\mathrm{reference}}$ refers to the reference facial width in pixels.
- $f_{\mathrm{CPF}}$ refers to the assigned spatial frequency cutoff in cycles per face-width.
- $\sigma$ refers to the standard deviation of the Gaussian filter in pixels.

The conversion formula used in the current implementation was adopted from the visual stimulus manipulation code associated with Yoshihara et al. (2026). It corresponds to defining the cutoff at half of the original spatial-frequency amplitude.

Therefore, given a constant reference facial width, a lower CPF level corresponds to a larger Gaussian sigma and consequently stronger attenuation of fine spatial information.

| CPF Level | Approximate Sigma (pixels) | Relative Degree of Blur |
|---|---:|---|
| `Inf` | 0 | Unfiltered |
| 6.7 | 11.19 | Lower blur |
| 4 | 18.74 | Intermediate blur |
| 2.7 | 27.76 | Higher blur |

Here, Gaussian blur is applied to each individual video frame using `imgaussfilt()`. The same Gaussian sigma is maintained throughout each corresponding visual clip.

For the unfiltered condition, no Gaussian filter is applied to the normalized visual frames.

The processed visual clips are subsequently exported into separate folders corresponding to the assigned CPF levels.

## METHODOLOGICAL CONSIDERATIONS

Although different CPF levels correspond to different degrees of physical degradation of visual information, they do not necessarily correspond to equivalent changes in perceptual reliability.

For example, a reduction in CPF may introduce a substantial change in perceptual performance for certain visual stimuli, while introducing relatively little change for others.

Therefore, here, the manipulation of Gaussian blur should be understood as an experimental operationalization of visual reliability rather than a direct measurement of perceptual reliability itself.

Depending on the research purpose, subsequent visual-only piloting may be conducted to examine whether the assigned CPF levels introduce sufficient and systematic variation in perceptual performance.

## REFERENCES

Hirst, R. J., Stacey, J. E., Cragg, L., Stacey, P. C., & Allen, H. A. (2018). The threshold for the McGurk effect in audio-visual noise decreases with development. Scientific Reports, 8, Article 12372. https://doi.org/10.1038/s41598-018-30798-8

Stacey, J. E., Howard, C. J., Mitra, S., & Stacey, P. C. (2020). Audio-visual integration in noise: Influence of auditory and visual stimulus degradation on eye movements and perception of the McGurk effect. Attention, Perception, & Psychophysics, 82(7), 3544–3557. https://doi.org/10.3758/s13414-020-02042-x

Livingstone, S. R., & Russo, F. A. (2018). The Ryerson Audio-Visual Database of Emotional Speech and Song (RAVDESS): A dynamic, multimodal set of facial and vocal expressions in North American English. *PLOS ONE, 13*(5), Article e0196391. https://doi.org/10.1371/journal.pone.0196391

Munhall, K. G., Kroos, C., Jozan, G., & Vatikiotis-Bateson, E. (2004). Spatial frequency requirements for audiovisual speech perception. Perception & Psychophysics, 66(4), 574–583. https://doi.org/10.3758/BF03194902

Yoshihara, M., Yamamoto, H. W., Kawahara, M., & Tanaka, A. (2026). How does optical blur affect audiovisual speech perception and emotion perception? *Attention, Perception, & Psychophysics, 88*(6), Article 157. https://doi.org/10.3758/s13414-026-03302-y

## DATASET RESOURCES
- [RAVDESS Dataset — Kaggle](https://www.kaggle.com/datasets/orvile/ravdess-dataset)