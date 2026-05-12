#!/bin/bash

# === 参数配置 ===
RECEPTOR_ID="GIU99599"
LIGAND_LIST=("mol_S_9.pdbqt" "mol_S_2.pdbqt" "mol_21.pdbqt" "mol_R_1.pdbqt")
GPU_ID=0  # 可以修改为指定 GPU

# === 路径设置 ===
module load openmpi/4.1.5_gcc11.4_ucx1.14.1_cuda11.8
export PATH=/data/home/sczc640/run/autodock/AutoDock-GPU/bin:$PATH
export OMP_NUM_THREADS=1

RECEPTOR_DIR="/data/home/sczc640/run/yzdai/autodock/proteins/sampled_100"
LIGAND_DIR="/data/home/sczc640/run/yzdai/autodock/ligands/prepared_ligands"
RESULT_DIR="/data/home/sczc640/run/yzdai/autodock/results/single_test/${RECEPTOR_ID}"
mkdir -p "$RESULT_DIR"

RECEPTOR_FLD="$RECEPTOR_DIR/$RECEPTOR_ID/${RECEPTOR_ID}.maps.fld"

# === 对接循环 ===
for ligand in "${LIGAND_LIST[@]}"; do
    ligand_name="${ligand%.pdbqt}"
    ligand_path="$LIGAND_DIR/$ligand"
    out_file="$RESULT_DIR/${RECEPTOR_ID}_${ligand_name}.pdbqt"
    log_file="$RESULT_DIR/${RECEPTOR_ID}_${ligand_name}.log"

    echo "Docking $RECEPTOR_ID + $ligand ..."
    CUDA_VISIBLE_DEVICES=$GPU_ID autodock_gpu_64wi \
        --ffile "$RECEPTOR_FLD" \
        --lfile "$ligand_path" \
        --nrun 50 \
        --resnam "$out_file" > "$log_file" 2>&1

    echo "Finished: $ligand -> $out_file"
done

echo "All docking completed for $RECEPTOR_ID"
