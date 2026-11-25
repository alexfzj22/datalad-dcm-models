#!/usr/bin/env bash
set -euo pipefail

subid=$1
model_file=$2
outdir=$3

echo "Running DCM summary for ${subid}"

matlab -nodisplay -nosplash -batch \
"addpath('code'); \
 summarise_dcm_results('${subid}', '${model_file}', '${outdir}');"

echo "DONE"
