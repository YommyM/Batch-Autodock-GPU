#!/bin/bash
module load openmpi/4.1.5_gcc11.4_ucx1.14.1_cuda11.8
export PATH=/data/home/sczc640/run/autodock/AutoDock-GPU/bin:$PATH
export PATH=/data/home/sczc640/run/tools/autodocksuite-4.2.6-x86_64Linux2:$PATH

# 设置输入文件夹路径
RECEPTOR_DIR="/data/home/sczc640/run/yzdai/autodock/benchmark/benchmark_prepared"
BOX_DIR="/data/home/sczc640/run/yzdai/autodock/benchmark/benchmark_boxes"

mgltools_bin="/data/home/sczc640/run/tools/mgltools_x86_64Linux2_1.5.7/bin"
script_path="/data/home/sczc640/run/tools/mgltools_x86_64Linux2_1.5.7/MGLToolsPckgs/AutoDockTools/Utilities24"



# 遍历每个蛋白目录
for protein_dir in "$RECEPTOR_DIR"/*/; do

    cd $protein_dir

    # 获取蛋白名（目录名）
    receptor_name=$(basename "$protein_dir")
    
    # 构建蛋白 pdbqt 路径
    receptor_file="${protein_dir}/${receptor_name}.pdbqt"
    # 检查文件是否存在
    if [ ! -f "$receptor_file" ]; then
        echo "警告: 找不到 $receptor_file,跳过该蛋白。"
        continue
    fi

    # 获取对应的口袋配置文件
    box_file="$BOX_DIR/${receptor_name}_config.txt"
    
    # 检查口袋配置文件是否存在
    if [ ! -f "$box_file" ]; then
        echo "WARNING: $box_file not found for $receptor_name"
        continue
    fi
    
    # 读取口袋配置文件，获取中心坐标和尺寸
    center_x=$(grep -i "center_x" "$box_file" | awk '{print $3}')
    center_y=$(grep -i "center_y" "$box_file" | awk '{print $3}')
    center_z=$(grep -i "center_z" "$box_file" | awk '{print $3}')
    size_x=$(grep -i "size_x" "$box_file" | awk '{print $3}')
    size_y=$(grep -i "size_y" "$box_file" | awk '{print $3}')
    size_z=$(grep -i "size_z" "$box_file" | awk '{print $3}')

    npts_value="${size_x},${size_y},${size_z}"
    center_value="${center_x},${center_y},${center_z}"

    # 使用 gridbox.py 生成 .gpf 文件
    gpf_file="$receptor_name.gpf"

    "$mgltools_bin/pythonsh" $script_path/prepare_gpf4.py \
    -r "$receptor_file" \
    -l /data/home/sczc640/run/yzdai/autodock/ligands/prepared_ligands/mol_S_16.pdbqt \
    -o "$gpf_file" \
    -p "npts=${npts_value}" \
    -p "gridcenter=${center_value}"

    echo "Generated .gpf file for $receptor_name: $gpf_file"
    
    # 运行 AutoGrid4 生成 .glg log 文件
    glg_file="$receptor_name.glg"
    autogrid4 -p "$gpf_file" -l "$glg_file"
    echo "Generated .glg file for $receptor_name: $glg_file"

    # 删除临时的 .gpf 配置文件
    # rm -f "$gpf_file"
done

echo "Grid files generation completed!"
