#!/bin/bash

GPU_ID=$1
TOTAL_GPUS=$2
MAX_CONCURRENT_JOBS=20  # 每张GPU最多并发任务数（你可以调高调低）

module load openmpi/4.1.5_gcc11.4_ucx1.14.1_cuda11.8
export PATH=/data/home/sczc640/run/autodock/AutoDock-GPU/bin:$PATH


# RECEPTOR_DIR="/data/home/sczc640/run/yzdai/autodock/proteins/sampled_100"
# LIGAND_DIR="/data/home/sczc640/run/yzdai/autodock/ligands/prepared_ligands"
# RESULT_DIR="/data/home/sczc640/run/yzdai/autodock/results/proteins/sampled_100"

# RECEPTOR_DIR="/data/home/sczc640/run/yzdai/autodock/proteins/proteins_prepared"
# LIGAND_DIR="/data/home/sczc640/run/yzdai/autodock/ligands/prepared_ligands"
# RESULT_DIR="/data/home/sczc640/run/yzdai/autodock/results/proteins/others"


# RECEPTOR_DIR="/data/home/sczc640/run/yzdai/autodock/benchmark/benchmark_prepared"
# LIGAND_DIR="/data/home/sczc640/run/yzdai/autodock/ligands/prepared_ligands"
# RESULT_DIR="/data/home/sczc640/run/yzdai/autodock/results/results_benchmark"

# RECEPTOR_DIR="/data/home/sczc640/run/yzdai/autodock/benchmark/benchmark_prepared_5"
# LIGAND_DIR="/data/home/sczc640/run/yzdai/autodock/ligands/prepared_ligands"
# RESULT_DIR="/data/home/sczc640/run/yzdai/autodock/results/results_benchmark_5"

RECEPTOR_DIR="/data/home/sczc640/run/yzdai/autodock/query/query_prepared"
LIGAND_DIR="/data/home/sczc640/run/yzdai/autodock/ligands/prepared_ligands"
RESULT_DIR="/data/home/sczc640/run/yzdai/autodock/results/query"

PDBQT_DIR="$RESULT_DIR/outputs"
LOG_DIR="$RESULT_DIR/logs"
TASK_FILE="$RESULT_DIR/docking_tasks.txt"

mkdir -p "$PDBQT_DIR"
mkdir -p "$LOG_DIR"

export OMP_NUM_THREADS=1

# 创建信号量（用于限制并发任务数）
tmpfifo="/tmp/fifo_gpu_${GPU_ID}_$$"
mkfifo "$tmpfifo"
exec 9<>"$tmpfifo"
rm "$tmpfifo"
for ((i=0; i<MAX_CONCURRENT_JOBS; i++)); do echo >&9; done

i=0
while read receptor ligand; do
    if (( i % TOTAL_GPUS == GPU_ID )); then
        receptor_path="$RECEPTOR_DIR/$receptor/${receptor}.maps.fld"
        ligand_path="$LIGAND_DIR/$ligand"
        mkdir -p "$PDBQT_DIR/${receptor}"
        out_file="$PDBQT_DIR/${receptor}/${receptor}_${ligand%.pdbqt}.pdbqt"
        log_file="$LOG_DIR/${receptor}_${ligand%.pdbqt}.log"

        # 跳过已完成任务
        if [[ -f "$out_file.xml" ]]; then
            echo "SKIP (already exists): $receptor $ligand"
            continue
        fi

        # 任务开始前占用信号量
        read -u 9
        {
            echo "[$(date)] GPU$GPU_ID: Docking $receptor + $ligand"
            CUDA_VISIBLE_DEVICES=$GPU_ID autodock_gpu_64wi \
                --ffile "$receptor_path" \
                --lfile "$ligand_path" \
                --nrun 50 \
                --resnam "$out_file" > "$log_file" 2>&1
            echo >&9  # 释放信号量
        } &
    fi
    ((i++))
done < "$TASK_FILE"
wait
exec 9>&-  # 关闭信号量