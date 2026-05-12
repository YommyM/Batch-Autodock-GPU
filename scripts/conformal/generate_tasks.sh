#!/bin/bash
n1="21"
n2="30"

RECEPTOR_DIR="/data/home/sczc640/run/yzdai/autodock/conformal/g${n1}tog${n2}_prepared"
LIGAND_DIR="/data/home/sczc640/run/yzdai/autodock/ligands/prepared_ligands"
TASK_DIR="/data/home/sczc640/run/yzdai/autodock/results/conformal/g${n1}tog${n2}"

# RECEPTOR_DIR="/data/home/sczc640/run/yzdai/autodock/proteins/sampled_100_prepared_5"
# LIGAND_DIR="/data/home/sczc640/run/yzdai/autodock/ligands/prepared_ligands"
# TASK_DIR='/data/home/sczc640/run/yzdai/autodock/results/proteins/sampled_100_5'

# RECEPTOR_DIR="/data/home/sczc640/run/yzdai/autodock/proteins/sampled_100"
# LIGAND_DIR="/data/home/sczc640/run/yzdai/autodock/ligands/prepared_ligands"
# TASK_DIR='/data/home/sczc640/run/yzdai/autodock/results/proteins/sampled_100'

# RECEPTOR_DIR="/data/home/sczc640/run/yzdai/autodock/proteins/proteins_prepared"
# LIGAND_DIR="/data/home/sczc640/run/yzdai/autodock/ligands/prepared_ligands"
# TASK_DIR='/data/home/sczc640/run/yzdai/autodock/results/proteins/others'
mkdir -p $TASK_DIR
rm -f $TASK_DIR/docking_tasks.txt

# 遍历每个蛋白目录
for protein_dir in "$RECEPTOR_DIR"/*/; do
  receptor_name=$(basename "$protein_dir")
  for l in "$LIGAND_DIR"/*.pdbqt; do
    ligand=$(basename "$l")
    echo "$receptor_name $ligand" >> $TASK_DIR/docking_tasks.txt
  done
done
# nohup tar xzf g33tog41_prepared.tar.gz g33tog41_prepared/ >tar_33-41.log 2>&1 &