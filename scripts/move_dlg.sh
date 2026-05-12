#!/bin/bash

# ====== config ======
# g="g33tog41"
# result="/data/home/sczc640/run/yzdai/autodock/results/all_5/$g/outputs"
# targetdir="/data/home/sczc640/run/yzdai/autodock/results/all_5/$g/best_result"
# tarball="${targetdir}/dlg.tar.gz"

g="g31tog40"
result="/data/home/sczc640/run/yzdai/autodock/results/conformal/$g/outputs"
targetdir="/data/home/sczc640/run/yzdai/autodock/results/conformal/$g/best_result"
tarball="${targetdir}/dlg.tar.gz"

# result="/data/home/sczc640/run/yzdai/autodock/results/query/outputs"
# targetdir="/data/home/sczc640/run/yzdai/autodock/results/query/best_result"
# tarball="${targetdir}/dlg.tar.gz"

# ====================

start_ns=$(date +%s%N)
mkdir -p "${targetdir}"

echo "Scanning *.dlg under: ${result}"

# 统计文件数量（更快的纯 . 数量统计）
count=$(cd "${result}" && find . -type f -name '*.dlg' -printf '.' | wc -c | tr -d ' ')
if (( count == 0 )); then
  echo "No .dlg files found under: ${result}"
  exit 1
fi

echo "Creating tar.gz (tar + gzip) ..."

# **关键**：不移动文件，直接把相对路径重写成 dlg/... 存入 tar
(
  cd "${result}"
  # 使用 --transform 改写路径，避免相对路径出现 './'
  # -T - (配合 --null --files-from=/dev/stdin 等价)
  tar -czf "${tarball}" \
      --null --files-from=<( find . -type f -name '*.dlg' -print0 ) \
      --transform='s|^\./|dlg/|'
)

end_ns=$(date +%s%N)
total_s=$(( (end_ns - start_ns) / 1000000000 ))
h=$(( total_s / 3600 ))
m=$(( (total_s % 3600) / 60 ))
s=$(( total_s % 60 ))

echo "================ Summary ================"
echo "Target tarball : ${tarball}"
echo "DLG files      : ${count}"
echo "Elapsed time   : ${h} h ${m} min ${s} s"
echo "========================================="

# nohup bash move_dlg.sh > move_dlg_1-10.log 2>&1 &