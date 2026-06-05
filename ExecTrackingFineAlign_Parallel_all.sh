#!/bin/bash

# ===== 設定 =====
DIR_BUILD="/eos/experiment/fasernu-data0/test/ken/2026June_fnupipeline_tutorial/software/fnupipeline/build/"
EXEC="$DIR_BUILD/TrackingExec"

# 入力TOMLの親ディレクトリ
INPUT_TOML_BASE="workdir/reset_merged_two_plate_align"

# tracking 対象 plate range
FIRST_PLATE=31
LAST_PLATE=35

DEPTH_MAX=6

# 出力の親ディレクトリ
PLATE_RANGE_DIR=$(printf "pl%03d_%03d" "$FIRST_PLATE" "$LAST_PLATE")

# 入力BTの親ディレクトリ
DATA_DIR="workdir/F222/zone2/${PLATE_RANGE_DIR}"
OUT_BASE="workdir/F222/zone2/fine_tracks/${PLATE_RANGE_DIR}"

MAX_JOBS=6
CUT='chi2<15.0&&N1<=2&&N2<=2'
LOG_LEVEL="debug"

run_tracking() {
  local area="$1"

  local area3
  area3=$(printf "%03d" "$area")

  local centerX=$(( ((area - 1) % 9) * 15000 + 5000 ))
  local centerY=$(( ((area - 1) / 9) * 15000 + 5000 ))

  local centerX6
  local centerY6
  centerX6=$(printf "%06d" "$centerX")
  centerY6=$(printf "%06d" "$centerY")

  # local reco_dir="reco${area2}_${centerX6}_${centerY6}"
  local reco_dir="reco${area3}"

  local num_plates=$((LAST_PLATE - FIRST_PLATE + 1))

  # ===== 入力 =====
  local input_bt_dir="${DATA_DIR}/${reco_dir}/bt_finealign"
  local input_toml_dir="${INPUT_TOML_BASE}/${reco_dir}"

  # ===== 出力 =====
  # OUT_BASE の下に recoXX_xxxxxx_yyyyyy を作る
  local result_dir="${OUT_BASE}/${reco_dir}"
  local output_lnk="linked_tracks.root"

  # ===== チェック =====
  if [ ! -d "$input_bt_dir" ]; then
    echo "$(date '+%F %T') [skip] area=${area3}: input BT dir missing: $input_bt_dir"
    return 0
  fi

  if [ ! -d "$input_toml_dir" ]; then
    echo "$(date '+%F %T') [skip] area=${area3}: input TOML dir missing: $input_toml_dir"
    return 0
  fi

  local first_bt="${input_bt_dir}/b$(printf "%03d" "$FIRST_PLATE").root"
  if [ ! -f "$first_bt" ]; then
    echo "$(date '+%F %T') [skip] area=${area3}: first BT missing: $first_bt"
    return 0
  fi

  mkdir -p "$result_dir"

  echo "$(date '+%F %T') [run ] area=${area3}, reco=${reco_dir}"
  echo "$(date '+%F %T') [info] output dir: $result_dir"

  if "$EXEC" \
      --num-plates "$num_plates" \
      --num-first-plate "$FIRST_PLATE" \
      --input-bt-dir "$input_bt_dir" \
      --input-toml-dir "$input_toml_dir" \
      --depth-max "$DEPTH_MAX" \
      --output-dir "$result_dir" \
      --output-lnk "$output_lnk" \
      --cut "$CUT" \
      --log-level "$LOG_LEVEL"
  then
    echo "$(date '+%F %T') [ok  ] area=${area3}, reco=${reco_dir}"
  else
    echo "$(date '+%F %T') [fail] area=${area3}, reco=${reco_dir}"
  fi
}

# ===== 実行 =====
for area in $(seq 1 63); do
  run_tracking "$area" &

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