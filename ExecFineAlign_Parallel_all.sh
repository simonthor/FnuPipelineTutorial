#!/bin/bash

# ===== 設定 =====
DIR_BUILD="/eos/experiment/fasernu-data0/test/ken/2026June_fnupipeline_tutorial/software/fnupipeline/build/"
EXEC="$DIR_BUILD/FineAlignmentExec"

# plate range
FIRST_PLATE=31
LAST_PLATE=35
NUM_PLATES=$((LAST_PLATE - FIRST_PLATE + 1))
MIN_NSEG_ALIGN=4

PLATE_RANGE_DIR=$(printf "pl%03d_%03d" "$FIRST_PLATE" "$LAST_PLATE")

# ===== 入力の親ディレクトリ =====
BT_BASE="workdir/F222/zone2/bt_filter"
TOML_BASE="workdir/merged_two_plate_align"
LNK_BASE="workdir/F222/zone2/${PLATE_RANGE_DIR}"

# ===== 出力の親ディレクトリ =====
OUT_BASE="workdir/F222/zone2/fine_tracks/${PLATE_RANGE_DIR}"

MAX_JOBS=8

run_fine_alignment() {
  local area="$1"

  local area3
  area3=$(printf "%03d" "$area")

  local reco_dir="reco${area3}"

  local input_bt_dir="${BT_BASE}/${reco_dir}"
  local input_toml_dir="${TOML_BASE}/${reco_dir}"
  local input_lnk="${LNK_BASE}/${reco_dir}/linked_tracks.root"
  local output_dir="${OUT_BASE}/${reco_dir}"

  # ===== チェック =====
  if [ ! -d "$input_bt_dir" ]; then
    echo "$(date '+%F %T') [skip] area=${area3}, reco=${reco_dir}: input BT dir missing: $input_bt_dir"
    return 0
  fi

  if [ ! -d "$input_toml_dir" ]; then
    echo "$(date '+%F %T') [skip] area=${area3}, reco=${reco_dir}: input TOML dir missing: $input_toml_dir"
    return 0
  fi

  if [ ! -f "$input_lnk" ]; then
    echo "$(date '+%F %T') [skip] area=${area3}, reco=${reco_dir}: input LNK missing: $input_lnk"
    return 0
  fi

  mkdir -p "$output_dir"

  echo "$(date '+%F %T') [run ] area=${area3}, reco=${reco_dir}"
  echo "$(date '+%F %T') [info] output dir: $output_dir"

  if "$EXEC" \
      --backend 0 \
      --proc-function all \
      --num-plates "$NUM_PLATES" \
      --min-nseg-align "$MIN_NSEG_ALIGN" \
      --num-first-plate "$FIRST_PLATE" \
      --input-bt-dir "$input_bt_dir" \
      --input-toml-dir "$input_toml_dir" \
      --input-lnk "$input_lnk" \
      --output-dir "$output_dir"
  then
    echo "$(date '+%F %T') [ok  ] area=${area3}, reco=${reco_dir}"
  else
    echo "$(date '+%F %T') [fail] area=${area3}, reco=${reco_dir}"
  fi
}

# ===== 実行 =====
for area in $(seq 1 63); do
  run_fine_alignment "$area" &

  while [ "$(jobs -r -p | wc -l)" -ge "$MAX_JOBS" ]; do
    if wait -n 2>/dev/null; then
      :
    else
      sleep 1
    fi
  done
done

wait
echo "All jobs finished."