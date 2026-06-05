#!/bin/bash

# ===== 設定 =====
DIR_BUILD="/eos/experiment/fasernu-data0/test/ken/2026June_fnupipeline_tutorial/software/fnupipeline/build/"
EXEC="$DIR_BUILD/ComposeAffine"
DATA_DIR="shower_align_results"
OUT_DIR="workdir/reset_shower_align"

echo "Running reset affine"

"$EXEC" \
    -i "$DATA_DIR" \
    -o "$OUT_DIR" \
    --reset \
    -r 31
