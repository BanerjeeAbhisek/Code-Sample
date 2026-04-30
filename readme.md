---
output:
  pdf_document: default
  html_document: default
---
# Replication Files for "Unraveling the Effects of Monetary Policy: A Combined Approach of Statistical Identification and Economic Prior Knowledge"

## Overview

This folder contains the replication files for the paper "Unraveling the Effects of Monetary Policy: A Combined Approach of Statistical Identification and Economic Prior Knowledge". The provided code and data are used to reproduce the results presented in the empirical part of the paper. The code has been tested on MATLAB Version: 23.2.0.2485118 (R2023b) Update 6, running on a MacBook Pro, M1, 2020 with macOS: Sonoma 14.4.1.

### Dependencies and Requirements

- **MATLAB Version:** 23.2.0.2485118 (R2023b) Update 6
- **Operating System:** macOS Sonoma 14.4.1
- **MATLAB Compiler:** MinGW64 (for C++ compilation)

The codes may run in other versions of MATLAB and in Windows OS as well.

### MEX Files

The code uses two MEX functions for computational efficiency:

1. `dcovustatC.mexw64`: For Matteson & Tsay (2017) test statistic.
2. `sampleK_mex.mexw64`: For MCMC step updating the mixture allocation using Algorithm 3 of Neal (2000).

These mex functions are based on C++ code that was compiled with a MinGW64 Compiler. If there are issues with these MEX files, use the provided source C++ functions in the `mex_files` folder to recompile them. Alternatively, the MATLAB function `sampleK_matlab.m` can be used in place of `sampleK_mex`.

The source code for the MEX file underlying the Matteson & Tsay test statistic is derived from the R Package "steady ICA".

### Data Construction

The R script `data200_Construction.R` in the `R_Code` folder constructs the dataset `data200.txt`, which is used for the broad economic period. This step can be skipped as `data200.txt` is already computed and is included with the MATLAB replication files.

## Instructions for Replication

`Matlab_Code` folder has all the codes necessary for the replication of the Figures and Tables in the paper.

### Baseline Models

To replicate the main results (excluding robustness checks), execute the following scripts sequentially:

1. **To replicate results of Moderation period:**
   - Run `runme_Moderation.m`. This script estimates both the Gaussian (`model_BH19_Gaussian.m`) and non-Gaussian (`model_BH19_NG.m`) models using `data2.txt` from Baumeister and Hamilton (2018).  If the code does not automatically proceed from `model_BH19_Gaussian.m` to `model_BH19_NG.m`, run `model_BH19_NG.m` manually.

   - Generate Figures and Tables for Moderation Period:
     - Run `tables_and_figures_Moderation.m`. This script generates all relevant graphs and tables for the moderation period.
     - **Figures:** 1, 4a, 5a, 6a, 7a, 8a, 9
     - **Tables:** 4, 5, 6

2. **To replicate results of Broad economic period:**
   - Run `runme_Overall.m`. This script estimates both the Gaussian (`model_BH19_Gaussian.m`) and non-Gaussian (`model_BH19_NG.m`) models using `data200.txt`. If the code does not automatically proceed from `model_BH19_Gaussian.m` to `model_BH19_NG.m`, run `model_BH19_NG.m` manually.

   - Generate Figures and Tables for Overall Period:
     - Run `tables_and_figures_Overall.m`. This script generates all relevant graphs and tables for the broad economic period.
     - **Figures:** 2, 3, 4b, 5b, 6b, 7b, 8b, 12, 13, 14
     - **Tables:** 4, 5, 6

### Robustness Checks

To replicate the robustness checks presented in Section 6.3 and the Appendix, execute the following scripts sequentially:

1. **Moderation Period Robustness Checks:**
   - Run `runme_robustness_R1_Moderation.m` for Figure 10a.
   - Run `runme_robustness_R2_Moderation.m` for Figure 11a.
   - Run `runme_robustness_R3_Moderation.m` for Figure 15a.
   - Run `runme_robustness_R4_Moderation.m` for Figure 16a.

2. **Overall Economic Period Robustness Checks:**
   - Run `runme_robustness_R1_Overall.m` for Figure 10b.
   - Run `runme_robustness_R2_Overall.m` for Figure 11b.
   - Run `runme_robustness_R3_Overall.m` for Figure 15b.
   - Run `runme_robustness_R4_Overall.m` for Figure 16b.

## Contact and Support

For any issues or questions regarding the replication files, please contact Abhisek Banerjee at abhisek.banerjee.99@gmail.com
