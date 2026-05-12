#!/bin/bash
#SBATCH --job-name=33-41
#SBATCH --gpus=8
#SBATCH --cpus-per-task=8
#SBATCH --output=33-41_%j.out
#SBATCH --error=33-41_%j.err

TOTAL_GPUS=8

start_time=$(date +%s)  # 记录开始时间
echo "开始任务: $(date)"

# 并行启动 8 个 GPU 任务
for ((gpu=0; gpu<TOTAL_GPUS; gpu++)); do
    bash run_docking.sh $gpu $TOTAL_GPUS &
done
wait

end_time=$(date +%s)  # 记录结束时间
elapsed=$((end_time - start_time))  # 计算耗时（秒）
# 格式化为 hh:mm:ss
hours=$((elapsed / 3600))
minutes=$(( (elapsed % 3600) / 60 ))
seconds=$((elapsed % 60))
echo "所有任务完成: $(date)" 
echo "总耗时: ${hours}h ${minutes}m ${seconds}s"