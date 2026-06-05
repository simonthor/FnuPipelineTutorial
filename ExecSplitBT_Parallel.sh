#!/bin/bash

# ===== 設定 =====
DIR_BUILD="/eos/experiment/fasernu-data0/test/ken/2026June_fnupipeline_tutorial/software/fnupipeline/build/"
EXEC="$DIR_BUILD/SplitBTExec"

INPUT_TOML_DIR="merged_shower_align"
OUT_DIR="F222/zone2"

# 同時に走らせる最大ジョブ数
MAX_JOBS=8

# ===== 実行ループ =====
for pl in {31..35}; do
  target="${pl}"
  reference="31"

  target3=$(printf "%03d" "$target")
  reference3=$(printf "%03d" "$reference")
  input_toml="${INPUT_TOML_DIR}/merged_${reference3}_${target3}.toml"
  input_bt="${DIR_DATA}/b${target3}.root"
  output_dir="${OUT_DIR}/bt_split"

  echo "Running plate ${pl} ..."

  # 並列実行（バックグラウンドで起動）
  "$EXEC" \
    --input-toml "$input_toml" \
    --target-num "$target" \
    --reference-num "$reference" \
    --input-bt "$input_bt" \
    --output-dir "$output_dir" &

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

# $DIR_BUILD/SplitBTExec --input-toml merged_shower_align/merged_031_035.toml --target-num 35 --reference-num 31 --input-bt $DIR_DATA/b035.root --output-dir F222/zone2/bt_split/