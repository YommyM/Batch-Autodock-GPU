#!/bin/bash

# RECEPTOR_DIR="/data/home/sczc640/run/yzdai/autodock/benchmark/benchmark_prepared_5"
# LIGAND_DIR="/data/home/sczc640/run/yzdai/autodock/ligands/prepared_ligands"
# TASK_DIR='/data/home/sczc640/run/yzdai/autodock/results/results_benchmark_5'

RECEPTOR_DIR="/data/home/sczc640/run/yzdai/autodock/query/query_prepared"
LIGAND_DIR="/data/home/sczc640/run/yzdai/autodock/ligands/prepared_ligands"
TASK_DIR='/data/home/sczc640/run/yzdai/autodock/results/query'

# RECEPTOR_DIR="/data/home/sczc640/run/yzdai/autodock/benchmark/benchmark_prepared"
# LIGAND_DIR="/data/home/sczc640/run/yzdai/autodock/ligands/prepared_ligands"
# TASK_DIR='/data/home/sczc640/run/yzdai/autodock/results/results_benchmark'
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