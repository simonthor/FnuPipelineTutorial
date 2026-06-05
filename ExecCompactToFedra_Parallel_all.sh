#!/bin/bash

# ===== 設定 =====
DIR_SOFT="/eos/experiment/fasernu-data0/test/ken/2026June_fnupipeline_tutorial/software"
DIR_BUILD="$DIR_SOFT/fnureconnection/build/"
EXEC="$DIR_BUILD/compact2fedra"

# 入力linked_tracks.rootの親ディレクトリ
DATA_DIR="workdir/F222/zone2/pl031_035"

# tracking 対象 lnk_tracks name
INPUT_LNK="linked_tracks.root"

# 出力の親 directory
OUT_BASE="workdir/F222/zone2/pl031_035"


# 出力 lnk_tracks name
OUTPUT_LNK="linked_tracks_fedra.root"

MAX_JOBS=10

run_conversion() {
  local area="$1"

  local area3
  area3=$(printf "%03d" "$area")

  local centerX=$(( ((area - 1) % 9) * 15000 + 5000 ))
  local centerY=$(( ((area - 1) / 9) * 15000 + 5000 ))

  local centerX6
  local centerY6
  centerX6=$(printf "%06d" "$centerX")
  centerY6=$(printf "%06d" "$centerY")

  # local reco_dir="reco${area3}_${centerX6}_${centerY6}"
  local reco_dir="reco${area3}"

  # ===== 入力 =====
  local input_lnk_dir="${DATA_DIR}/${reco_dir}"
  local input_lnk_path="${input_lnk_dir}/${INPUT_LNK}"

  # ===== 出力 =====
  # OUT_BASE の下に recoXX_xxxxxx_yyyyyy を作る
  local result_dir="${OUT_BASE}/${reco_dir}"
  local result_lnk_path="${result_dir}/${OUTPUT_LNK}"

  # ===== チェック =====
  if [ ! -d "$input_lnk_dir" ]; then
    echo "$(date '+%F %T') [skip] area=${area3}: input lnk_tracks dir missing: $input_lnk_dir"
    return 0
  fi

  if [ ! -f "$input_lnk_path" ]; then
    echo "$(date '+%F %T') [skip] area=${area3}: lnk_tracks file missing: $input_lnk_path"
    return 0
  fi

  if [ ! -d "$result_dir" ]; then
    echo "$(date '+%F %T') [info] area=${area3}: output lnk_tracks dir missing -> create: $result_dir"
    mkdir -p "$result_dir"
  fi

  echo "$(date '+%F %T') [run ] area=${area3}, reco=${reco_dir}"
  echo "$(date '+%F %T') [info] output dir: $result_dir"

  if "$EXEC" \
      -i "$input_lnk_path" \
      -o "$result_lnk_path"

  then
    echo "$(date '+%F %T') [ok  ] area=${area3}, reco=${reco_dir}"
  else
    echo "$(date '+%F %T') [fail] area=${area3}, reco=${reco_dir}"
  fi
}

# ===== 実行 =====
for area in $(seq 1 63); do
  run_conversion "$area" &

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