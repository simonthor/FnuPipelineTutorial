#!/bin/bash

# ===== 設定 =====
EXEC="/eos/experiment/fasernu-data0/test/ken/2026June_fnupipeline_tutorial/software/fnupipeline/build/ComposeAffine"

INPUT_BASE="workdir/two_plate_align_results"
OUTPUT_BASE="workdir/merged_two_plate_align"

REFERENCE_PLATE=31

echo "Running merge affine for reco directories"

for area in $(seq 1 63); do
    area3=$(printf "%03d" "$area")
    reco_dir="reco${area3}"

    input_dir="${INPUT_BASE}/${reco_dir}"
    output_dir="${OUTPUT_BASE}/${reco_dir}"

    if [ ! -d "$input_dir" ]; then
        echo "$(date '+%F %T') [skip] reco=${reco_dir}: input dir missing: $input_dir"
        continue
    fi

    mkdir -p "$output_dir"

    echo "$(date '+%F %T') [run ] reco=${reco_dir}"

    if "$EXEC" \
        -i "$input_dir" \
        -o "$output_dir" \
        -r "$REFERENCE_PLATE"
    then
        echo "$(date '+%F %T') [ok  ] reco=${reco_dir}"
    else
        echo "$(date '+%F %T') [fail] reco=${reco_dir}"
    fi
done

echo "All jobs finished."