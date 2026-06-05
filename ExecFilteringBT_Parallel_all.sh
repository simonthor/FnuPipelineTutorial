#!/bin/bash

# ===== 設定 =====
DIR_BUILD="/eos/experiment/fasernu-data0/test/ken/2026June_fnupipeline_tutorial/software/fnupipeline/build/"
EXEC="$DIR_BUILD/FilteringBTExec"

DATA_DIR="./workdir/F222/zone2"
OUT_BASE="./workdir/F222/zone2"

MAX_JOBS=10

# ===== 実行関数 =====
run_filtering() {
  local pl="$1"
  local area="$2"

  local pl3=$(printf "%03d" "$pl")

  # subarea center を計算
  # local x_index=$(( (area - 1) % 9 ))
  # local y_index=$(( (area - 1) / 9 ))
  # local centerX=$(( x_index * 15000 + 5000 ))
  # local centerY=$(( y_index * 15000 + 5000 ))

  # ゼロ埋め文字列
  local area3
  area3=$(printf "%03d" "$area")

  # local centerX6
  # centerX6=$(printf "%06d" "$centerX")

  # local centerY6
  # centerY6=$(printf "%06d" "$centerY")

  # 入出力パス
  local input_bt="${DATA_DIR}/bt_split/reco${area3}/b${pl3}.root"
  local output_dir="${OUT_BASE}/bt_filter/reco${area3}"

  # 入力が無ければ skip
  if [ ! -f "$input_bt" ]; then
    echo "[skip] plate=${pl}, area=${area3}: input not found -> $input_bt"
    return 0
  fi

  mkdir -p "$output_dir"

  echo "$(date '+%F %T') [run ] plate=${pl}, area=${area3}"

  if "$EXEC" \
      --input-bt "$input_bt" \
      --output-dir "$output_dir" \
      --plate "$pl"
  then
    echo "$(date '+%F %T') [ok  ] plate=${pl}, area=${area3}"
  else
    echo "$(date '+%F %T') [fail] plate=${pl}, area=${area3}"
  fi
}

# ===== plate × subarea の全組み合わせを並列実行 =====
for pl in $(seq 31 35); do
  for area in $(seq 1 63); do
    run_filtering "$pl" "$area" &

    # 実行中ジョブ数が MAX_JOBS 以上なら、1つ終わるまで待つ
    while [ "$(jobs -r -p | wc -l)" -ge "$MAX_JOBS" ]; do
      if wait -n 2>/dev/null; then
        :
      else
        sleep 1
      fi
    done
  done
done

# 残りのジョブを待つ
wait

echo "All jobs finished."