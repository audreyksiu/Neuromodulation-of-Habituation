# Neuromodulators are involved in the adaptive shift in response strategy analysis code
By Audrey Siu,  Malika Kaur Kahlon,  Yi Qing Yvette Ni,  Catharine Rankin

Analysis code for Neuromodulators are involved in the adaptive shift in response strategy" (DOI: https://www.biorxiv.org/content/10.64898/2026.12.01.770584v1)

## Table of Contents
- About the Project
- Getting Started
  - Prerequisites
  - Data
  - Code usage
- Contact
- Project authors
- Acknowledgements

## About the project
Preprint (BioRxiv): https://www.biorxiv.org/content/10.64898/2026.12.01.770584v1.full \
Data repository (Dataverse): https://borealisdata.ca/dataset.xhtml?persistentId=doi%3A10.5683%2FSP4%2FFQB2CP&version=DRAFT \
Analysis source code repository (Github): https://github.com/audreyksiu/Neuromodulation-of-Habituation/tree/main 

> **SUMMARY**:\
> Habituation is a type of non-associative learning in which a decrement in response after repeated exposure to a stimulus is observed. In the model organism Caenorhabditis elegans (C. elegans), this habituation response is seen as a decrease in magnitude and frequency of moving backwards after a mechanosensory tap. Although there is a common belief that habituation is simply animals learning to ignore the stimuli, Ardiel et al., (2017) found that with optogenetic stimulation of the C. elegans’ ASH nociceptive neurons, which signal potentially lethal cues, there was a decrease in backward movement alongside an increase in forward movement in between stimuli. Thus, worms’ shift their behavioral response strategy from simply decrementing backwards movement to simultaneously increasing forward movement between stimuli leading to greater dispersal away from the site of stimulation. Here, we follow up on this finding to investigate whether a similar shift is seen after repeated delivery of a mechanosensory stimulus, a tap. We found that over repeated taps, worms exhibited the same increase in dispersal seen in Ardiel et al (2017), and we demonstrated that this behavior was mediated by a number of neuromodulators. Interestingly, while neuropeptides were important for increasing locomotory arousal over taps, dopamine and tyramine were responsible for reducing locomotory arousal. Multiple behavioral analyses reveal that this shift in response strategy is a combination of different behaviors: dispersal speed and responses duration, both of which are mediated by neuromodulators. Together, they create the overall dispersal distance showing the complex plasticity of habituation behavior.

## Getting Started
Make sure that you have MATLAB installed with the requirements listed below. Raw and processed data can be obtained from the Dataverse link mentioned above or from the authors upon request.

### Prerequisites
The code was executed using the following MATLAB version and platform:
```
26.2.0.3386108 (R2026b)
Platform: PCWIN64
© 1994-2026 The MathWorks, Inc.
```

### Data
Raw or preprocessed data can be obtained from our lab [dataverse](https://borealisdata.ca/dataset.xhtml?persistentId=doi%3A10.5683%2FSP4%2FFQB2CP&version=DRAFT) or from the authors upon request.

### Code Usage
All code should be run in a folder containing the folders of all strain data. 
- RasterPlot.m is for creating raster plots
- WormDispersal.m is for creating dispersal plots
- for_rev_movement.m is for creating duration graphs of first forward and backward movement

## Contact
For questions or comments specific to the implementation provided in this repository, please contact:

Audrey Siu - [GitHub](https://github.com/audreyksiu)

Additional questions about the project, such as further information and requests for resources and reagents should be directed to and will be fulfilled by the Lead Contact, Catharine H. Rankin (crankin@psych.ubc.ca).

## Project Authors
- [Audrey Siu](https://orcid.org/0009-0008-7596-9269)
- [Malika Kaur Kahlon](https://orcid.org/0009-0009-8635-745X)
- [Yi Qing Yvette Ni](https://orcid.org/0009-0009-5415-4666)
- [Catharine H. Rankin](https://orcid.org/0000-0002-1781-0654)

## Acknowledgements 
This project was supported by Canadian Institutes of Health Research (CIHR) CGSM awards to A.S., and to Y.N.; a CIHR project grant (PJT-195874) to C.H.R.; and a Natural Sciences and Engineering Research Council of Canada (NSERC) project grant (RGPIN-2025-05558) to C.H.R.

Some strains were provided by the CGC, which is funded by NIH Office of Research Infrastructure Programs (P40 OD010440).
