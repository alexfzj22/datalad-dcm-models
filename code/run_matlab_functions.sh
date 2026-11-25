#!/bin/bash
set -e

curr_path="$1"
subid="$2"
root_ds="$3"

echo "$curr_path"
echo "$subid"
echo "$root_ds"

# MATLAB executable must be supplied through the environment.
if [[ -z "${MATLAB_CMD:-}" ]]; then
    echo "ERROR: MATLAB_CMD is not defined." >&2
    exit 1
fi

echo "Using MATLAB executable: ${MATLAB_CMD}"

"${MATLAB_CMD}" -nodisplay -nosplash -batch \
    "addpath('$(pwd)/code/pipeline');wrapper_dcm_models_fit('$curr_path','$subid','$root_ds');"
    
