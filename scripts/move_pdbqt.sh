# 目标目录
# BASE_DIR="/data/home/sczc640/run/yzdai/autodock/benchmark/benchmark_prepared"
BASE_DIR="/data/home/sczc640/run/yzdai/autodock/proteins/proteins_prepared"
# 进入目标目录
cd "$BASE_DIR" || { echo "目录不存在: $BASE_DIR"; exit 1; }
# 遍历所有 .pdbqt 文件
for file in *.pdbqt; do
    # 如果没有匹配到文件，跳过
    [ -e "$file" ] || continue
    # 提取文件名（去掉扩展名）
    protein_name="${file%.pdbqt}"
    # 创建目录
    mkdir -p "$protein_name"
    # 移动文件到目录下
    mv "$file" "$protein_name/"
    echo "已将 $file 移动到目录 $protein_name/"
done