#!/bin/bash

# nohup bash find_undocked.sh > find_undocked_21to30.log 2>&1 &

# g="g1tog8"
# input="/data/home/sczc640/run/yzdai/autodock/results/all_5/$g/docking_tasks.txt"
# output="/data/home/sczc640/run/yzdai/autodock/results/all_5/$g/docking_tasks_${g}_undock2.txt"

sys="g31tog40"
input="/data/home/sczc640/run/yzdai/autodock/results/conformal/$sys/docking_tasks.txt"
output="/data/home/sczc640/run/yzdai/autodock/results/conformal/$sys/docking_tasks_undock.txt"

> "$output"  # 清空输出文件

while read -r receptor ligand; do
  ligand_base="${ligand%.pdbqt}"
  xml_file="/data/home/sczc640/run/yzdai/autodock/results/conformal/$sys/outputs/${receptor}/${receptor}_${ligand_base}.pdbqt.xml"
  dlg_file="/data/home/sczc640/run/yzdai/autodock/results/conformal/$sys/outputs/${receptor}/${receptor}_${ligand_base}.pdbqt.dlg"
  
  if [[ ! -f "$xml_file" || ! -f "$dlg_file" ]]; then
    echo "$receptor $ligand" >> "$output"
  fi

done < "$input"

echo "检查完成，缺失任务保存在 $output"


# # 临时中间文件
# dlg_tmp="dlg_basenames.txt"
# xml_tmp="xml_basenames.txt"

# # 1️⃣ 提取 .dlg 的基准名（去除路径和扩展名）
# find /data/home/sczc640/run/yzdai/autodock/results/proteins/others/best_result -type f -name "*.dlg" \
#   -printf "%f\n" | sed 's/\.dlg$//' | sort > "$dlg_tmp"

# # 2️⃣ 提取 .xml 的基准名
# find /data/home/sczc640/run/yzdai/autodock/results/proteins/others/outputs -type f -name "*.xml" \
#   -printf "%f\n" | sed 's/\.xml$//' | sort > "$xml_tmp"

# # 3️⃣ 差集：找出 only in .dlg 的那一个
# comm -23 "$dlg_tmp" "$xml_tmp" > dlg_extra.txt
# # comm -23 "$xml_tmp" "$dlg_tmp" > xml_extra.txt

# echo "✅ 共 $(wc -l < dlg_extra.txt) 个 .dlg 文件没有对应 .xml"
# cat dlg_extra.txt