#!/usr/bin/env bash
set -euo pipefail

NETWORK="$1"
DAG_FILE="$2"

OUTDIR="dcm_output/dcm_summary/${NETWORK}"

echo "======================================="
echo " DCM GROUP SUMMARY"
echo " Network: ${NETWORK}"
echo "======================================="

mkdir -p "$OUTDIR"

# ------------------------------------------------------------
# Extract subjects from DAG
# ------------------------------------------------------------
mapfile -t SUBJECTS < <(
    grep -oE 'sub-[A-Za-z0-9]+' "${DAG_FILE}" | sort -u
)

echo "Subjects detected: ${#SUBJECTS[@]}"

# ------------------------------------------------------------
# Convert bash array → MATLAB cell array
# ------------------------------------------------------------
MATLAB_SUBJECT_LIST=$(printf "'%s'," "${SUBJECTS[@]}")
MATLAB_SUBJECT_LIST="{${MATLAB_SUBJECT_LIST%,}}"

echo "Passing subjects to MATLAB:"
#echo "$MATLAB_SUBJECT_LIST"

# ------------------------------------------------------------
# Run MATLAB
# ------------------------------------------------------------

MATCMD="addpath('code'); subjects=${MATLAB_SUBJECT_LIST}; summarise_dcm_results_v2('${NETWORK}','${OUTDIR}',subjects); exit"

if [[ -z "${MATLAB_CMD:-}" ]]; then
    echo "ERROR: MATLAB_CMD is not defined." >&2
    exit 1
fi

"${MATLAB_CMD}" -nodisplay -nosplash -batch "$MATCMD"

echo "======================================="
echo " ALL SUMMARIES FINISHED"
echo "======================================="

