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

