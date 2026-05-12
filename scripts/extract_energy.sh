#!/bin/bash
set -euo pipefail
start_time=$(date +%s)  # 记录开始时间
echo "开始任务: $(date)"

ROOT="/data/home/sczc640/run/yzdai/autodock/results/proteins/others/outputs"
OUT_CSV="/data/home/sczc640/run/yzdai/autodock/results/proteins/others/analysis/summary_best_results.csv"
TMP_CSV="/data/home/sczc640/run/yzdai/autodock/results/proteins/others/analysis/tmp.csv"

# ROOT="/data/home/sczc640/run/yzdai/autodock/results/proteins/sampled_100_5/outputs"
# OUT_CSV="/data/home/sczc640/run/yzdai/autodock/results/proteins/sampled_100_5/analysis/summary_best_results.csv"
# TMP_CSV="/data/home/sczc640/run/yzdai/autodock/results/proteins/sampled_100_5/analysis/tmp.csv"

# 定义单文件处理函数
process_file() {
    file="$1"
    name=$(basename "$file" .xml)
    # energy=$(grep -m1 -oP '(?<=<free_NRG_binding>)[^<]+' "$file" || echo "")
    energy=$(grep -m1 -oP '(?<=<free_NRG_binding>)[^<]+' "$file" | sed -E 's/^[[:space:]]+//; s/[[:space:]]+$//' || echo "")
    if [[ $name =~ ^(.+)_mol_(.+)\.pdbqt$ ]]; then
      prot=${BASH_REMATCH[1]}; lig=${BASH_REMATCH[2]}
    else
      prot=$name; lig=""
    fi
    printf "%s,%s,%s\n" "$prot" "$lig" "$energy"
}

export -f process_file

# 使用 xargs -P 实现并行
find "$ROOT" -type f -name '*.xml' -print0 \
  | xargs -0 -n1 -P "$(nproc)" bash -c 'process_file "$0"' \
  > "$TMP_CSV"

# 排序 + 表头
{
  echo "Protein,Ligand,Energy"
  sort -t, -k1,1 -k2,2 "$TMP_CSV"
} > "$OUT_CSV"

rm -f "$TMP_CSV"
echo "已保存 CSV: $OUT_CSV"

end_time=$(date +%s)  # 记录结束时间
elapsed=$((end_time - start_time))  # 计算耗时（秒）
# 格式化为 hh:mm:ss
hours=$((elapsed / 3600))
minutes=$(( (elapsed % 3600) / 60 ))
seconds=$((elapsed % 60))
echo "所有任务完成: $(date)" 
echo "总耗时: ${hours}h ${minutes}m ${seconds}s"
