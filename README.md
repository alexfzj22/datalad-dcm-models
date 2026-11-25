# Module 2 — Spectral Dynamic Causal Modeling

DataLad module for estimating subject-level spectral DCMs
using MATLAB and SPM12.

The demonstration uses six eMDN regions and a fully connected
effective-connectivity model.

## Main entry point

    bash code/participant_job_openneuro sub-0001

Requires the corresponding BOLD output from Module 1,
MATLAB_CMD and SPM12_PATH.

## Outputs

- Estimated spectral DCM MATLAB model
- 6 × 6 effective-connectivity A-matrix CSV
- Model metadata JSON
- Input provenance manifest

The recommended execution method is the orchestration script
in the parent superdataset.
