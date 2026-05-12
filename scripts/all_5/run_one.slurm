#!/bin/bash
#SBATCH --job-name=g33un
#SBATCH --gpus=1
###SBATCH --cpus-per-task=8
#SBATCH --output=g33un%j.out
#SBATCH --error=g33un%j.err

TOTAL_GPUS=1
GPU_ID=0

start_time=$(date +%s)  # 记录开始时间
echo "开始任务: $(date)"

bash run_docking.sh $GPU_ID $TOTAL_GPUS

wait

end_time=$(date +%s)  # 记录结束时间
elapsed=$((end_time - start_time))  # 计算耗时（秒）
# 格式化为 hh:mm:ss
hours=$((elapsed / 3600))
minutes=$(( (elapsed % 3600) / 60 ))
seconds=$((elapsed % 60))
echo "所有任务完成: $(date)" 
echo "总耗时: ${hours}h ${minutes}m ${seconds}s"