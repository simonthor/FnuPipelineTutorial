#!/bin/bash

# ===== 設定 =====
# fnupipeline の build ディレクトリをここに指定
DIR_BUILD="/eos/experiment/fasernu-data0/test/ken/2026June_fnupipeline_tutorial/software/fnupipeline/build/"
EXEC="$DIR_BUILD/ShowerAlignmentExec"
DATA_DIR="workdir/F222/zone2"
MAX_JOBS=10

# ===== 実行ループ =====
for pl in $(seq 31 34); do
# for pl in $(seq 180 199); do
  next=$((pl + 1))

  pl3=$(printf "%03d" "$pl")
  next3=$(printf "%03d" "$next")

  target="${DATA_DIR}/b${next3}.root"
  reference="${DATA_DIR}/b${pl3}.root"
  output="shower_align_results/shower_align_F222_zone2_${pl3}_${next3}"

  echo "Running plate ${pl3} vs ${next3}..."
  "$EXEC" \
    --target "$target" \
    --reference "$reference" \
    --write-cluster \
    --output "$output" &

  # ==== ジョブ数制御 ====
  # 実行中ジョブ数が MAX_JOBS 以上なら、どれか1つ終わるまで待つ
  while [ "$(jobs -r -p | wc -l)" -ge "$MAX_JOBS" ]; do
    # 1つジョブが終わるまで待つ（bash 4.3 以降なら wait -n が使える）
    if wait -n 2>/dev/null; then
      :
    else
      # 古い bash で wait -n がない場合は小休止
      sleep 1
    fi
  done
done

# 残りの全部が終わるまで待つ
wait

echo "All jobs finished."
