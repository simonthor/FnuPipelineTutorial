#!/bin/bash

# ===== 設定 =====
DIR_BUILD="/eos/experiment/fasernu-data0/test/ken/2026June_fnupipeline_tutorial/software/fnupipeline/build/"
EXEC="$DIR_BUILD/ComposeAffine"

INPUT_BASE="workdir/merged_two_plate_align"
OUTPUT_BASE="workdir/reset_merged_two_plate_align"

REFERENCE_PLATE=31
OUTPUT_PREFIX="merged"

echo "Running reset affine for reco directories"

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
        --reset \
        --output-prefix "$OUTPUT_PREFIX" \
        -r "$REFERENCE_PLATE"
    then
        echo "$(date '+%F %T') [ok  ] reco=${reco_dir}"
    else
        echo "$(date '+%F %T') [fail] reco=${reco_dir}"
    fi
done

echo "All jobs finished."


# # ===== 設定 =====
# BUILD_DIR="/home/hfujimor/Documents/software/fnupipeline/build_refactor_file_io_names"
# EXEC="$BUILD_DIR/ComposeAffine"
# DATA_DIR="/home/hfujimor/Documents/fnupipeline_test_code/test_code_20260514/EvalFnuPL/test_F222_zone2_pl031_035/merged_two_plate_align/reco032"
# OUT_DIR="/home/hfujimor/Documents/fnupipeline_test_code/test_code_20260514/EvalFnuPL/test_F222_zone2_pl031_035/reset_merged_two_plate_align/reco032"

# echo "Running reset affine"

# "$EXEC" \
#     -i "$DATA_DIR" \
#     -o "$OUT_DIR" \
#     --reset \
#     --output-prefix merged\
#     -r 31
