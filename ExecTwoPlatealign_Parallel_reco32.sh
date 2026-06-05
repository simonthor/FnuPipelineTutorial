#!/bin/bash

# ===== 設定 =====
DIR_BUILD="/eos/experiment/fasernu-data0/test/ken/2026June_fnupipeline_tutorial/software/fnupipeline/build/"
EXEC="$DIR_BUILD/AlignmentExec"

# 入力（重いデータ）
DATA_DIR="workdir/F222/zone2/bt_filter"

# 出力（ローカル・軽い）
OUT_DIR="workdir/two_plate_align_results_only_reco32"

INPUT_TOML_DIR="workdir/reset_shower_align"

MAX_JOBS=10

run_alignment() {
  local pl="$1"
  local area="$2"
  local next=$((pl + 1))

  local pl3=$(printf "%03d" "$pl")
  local next3=$(printf "%03d" "$next")

  # ===== area処理 =====
  local area3
  area3=$(printf "%03d" "$area")

  local centerX=$(( ((area - 1) % 9) * 15000 + 5000 ))
  local centerY=$(( ((area - 1) / 9) * 15000 + 5000 ))

  local centerX6=$(printf "%06d" "$centerX")
  local centerY6=$(printf "%06d" "$centerY")

  # local reco_dir="reco${area2}_${centerX6}_${centerY6}"
  local reco_dir="reco${area3}"

  # ===== 入力 =====
  local target="${DATA_DIR}/${reco_dir}/b${next3}.root"
  local reference="${DATA_DIR}/${reco_dir}/b${pl3}.root"

  local input="${INPUT_TOML_DIR}/reset_${pl3}_${next3}.toml"

  # ===== 出力（ローカル） =====
  local result_dir="${OUT_DIR}/${reco_dir}"
  local basename="2plate_align_F222_zone2_${pl3}_${next3}"

  local output="${result_dir}/${basename}"
  local plot="${result_dir}/${basename}"

  local cut="chi2<7.0&&N1<=1&&N2<=1&&sqrt(ax*ax+ay*ay)>0.02"

  # ===== チェック =====
  if [ ! -f "$target" ]; then
    echo "$(date '+%F %T') [skip] plate=${pl}, area=${area3}: target missing"
    return 0
  fi

  if [ ! -f "$reference" ]; then
    echo "$(date '+%F %T') [skip] plate=${pl}, area=${area3}: reference missing"
    return 0
  fi

  if [ ! -f "$input" ]; then
    echo "$(date '+%F %T') [skip] plate=${pl}, area=${area3}: toml missing"
    return 0
  fi

  mkdir -p "$result_dir"

  echo "$(date '+%F %T') [run ] plate=${pl}, next=${next}, area=${area3}"

  if "$EXEC" \
      --target "$target" \
      --reference "$reference" \
      --input "$input" \
      --output "$output" \
      --plot "$plot" \
      --cut "$cut" \
      --log-level debug
  then
    echo "$(date '+%F %T') [ok  ] plate=${pl}, next=${next}, area=${area3}"
  else
    echo "$(date '+%F %T') [fail] plate=${pl}, next=${next}, area=${area3}"
  fi
}

# ===== 実行 =====
for pl in $(seq 31 35); do
  for area in $(seq 32 32); do
    run_alignment "$pl" "$area" &

    while [ "$(jobs -r -p | wc -l)" -ge "$MAX_JOBS" ]; do
      if wait -n 2>/dev/null; then
        :
      else
        sleep 1
      fi
    done
  done
done

wait
echo "All jobs finished."