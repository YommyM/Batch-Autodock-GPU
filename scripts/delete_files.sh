#!/bin/bash
# 在多个指定目录下批量删除 .pdbqt 文件（保留其他文件）
# nohup bash delete_files.sh > delete_log_g.log 2>&1 &
# ====== 配置区 ======
TARGET_DIRS=(
    # "/data/home/sczc640/run/yzdai/autodock/results/proteins/others"
    # "/data/home/sczc640/run/yzdai/autodock/proteins/proteins_prepared"
    # "/data/home/sczc640/run/yzdai/autodock/results/results_benchmark/logs"
    # "/data/home/sczc640/run/yzdai/autodock/results/results_benchmark_5/logs"
    "/data/home/sczc640/run/yzdai/autodock/conformal/g21tog30_prepared2"
    # "/data/home/sczc640/run/yzdai/autodock/all_5/g1tog8_prepared"
    # "/data/home/sczc640/run/yzdai/autodock/all_5/g9tog16_prepared"
    # "/data/home/sczc640/run/yzdai/autodock/all_5/g17tog24_prepared"
    # "/data/home/sczc640/run/yzdai/autodock/all_5/g25tog32_prepared"
    # "/data/home/sczc640/run/yzdai/autodock/all_5/g33tog41_prepared"
    # "/data/home/sczc640/run/yzdai/autodock/benchmark/benchmark_prepared_5"
    # "/data/home/sczc640/run/yzdai/autodock/proteins/sampled_100_prepared_5"
    # "/data/home/sczc640/run/yzdai/autodock/query/query_prepared"
    # "/data/home/sczc640/run/yzdai/autodock/results/all_5/g9tog16/best_result/dlg"
    # "/data/home/sczc640/run/yzdai/autodock/benchmark/benchmark_prepared"
    # "/data/home/sczc640/run/yzdai/autodock/results/query/logs"
    # "/data/home/sczc640/run/yzdai/autodock/results/query/outputs"
    # "/data/home/sczc640/run/yzdai/autodock/results/results_benchmark_5/outputs"
    # "/data/home/sczc640/run/yzdai/autodock/results/results_benchmark/outputs"
    # "/data/home/sczc640/run/yzdai/autodock/results/all_5/g1tog8/outputs"
    # "/data/home/sczc640/run/yzdai/autodock/results/all_5/g9tog16/outputs"
    # "/data/home/sczc640/run/yzdai/autodock/results/all_5/g17tog24/outputs"
    # "/data/home/sczc640/run/yzdai/autodock/results/all_5/g25tog32/outputs"
    # "/data/home/sczc640/run/yzdai/autodock/results/all_5/g33tog41/outputs"
    # "/public10/home/bio000040/yzdai/omegaTA/03_autodock/results/sampled_100_5/rmsd_output/models"
)

# BASE_DIR="/public10/home/bio000040/yzdai/target_omega"
# # 自动展开 sample_group1..41
# TARGET_DIRS=( "${BASE_DIR}/sample_group"{1..41} )

BATCH_SIZE=50000   # 每批删除文件数量（避免参数过长）
# ====================

echo "📂 目标目录数量: ${#TARGET_DIRS[@]}"
echo "🔹 每批删除 $BATCH_SIZE 个文件"

for DIR in "${TARGET_DIRS[@]}"; do
    if [[ ! -d "$DIR" ]]; then
        echo "⚠️ 目录不存在: $DIR"
        continue
    fi

    echo ""
    echo "===== 🧭 开始清理: $DIR ====="

    while true; do
        # ✅ 查找一批文件（最多 $BATCH_SIZE 个）
        FILES=$(find "$DIR" -type f | head -n "$BATCH_SIZE")

        # 如果没有更多文件则退出循环
        if [[ -z "$FILES" ]]; then
            echo "✅ 该目录下的文件已全部删除"
            break
        fi

        # 删除当前批次
        COUNT=$(echo "$FILES" | wc -l)
        echo "🗑️ 正在删除 $COUNT 个文件..."
        echo "$FILES" | xargs rm -f --

        # 可选：延迟 0.1s 降低 IO 压力（需要时启用）
        # sleep 0.1
    done

    # 删除空目录（可选）
    echo "🧹 清理空目录..."
    find "$DIR" -type d -empty -delete

    echo "✅ 完成目录: $DIR"
    echo "==============================="
done

echo ""
echo "🎯 所有目录清理完成！"
