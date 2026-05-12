#!/bin/bash
module load openmpi/4.1.5_gcc11.4_ucx1.14.1_cuda11.8
export PATH=/data/home/sczc640/run/autodock/AutoDock-GPU/bin:$PATH
export PATH=/data/home/sczc640/run/tools/mgltools_x86_64Linux2_1.5.7/MGLToolsPckgs/AutoDockTools/Utilities24:$PATH

input_dir="/data/home/sczc640/run/yzdai/autodock/ligands/aligned_mol2"
output_dir="/data/home/sczc640/run/yzdai/autodock/ligands/prepared_ligands_new"
mgltools_bin="/data/home/sczc640/run/tools/mgltools_x86_64Linux2_1.5.7/bin"
prepare_script="/data/home/sczc640/run/tools/mgltools_x86_64Linux2_1.5.7/MGLToolsPckgs/AutoDockTools/Utilities24/prepare_ligand4.py"

mkdir -p "$output_dir"

# "$mgltools_bin/pythonsh" "$prepare_script" -h

cd "$input_dir"

for molfile in *.mol2; do
    filename=$(basename "$molfile" .mol2)
    output_file="$output_dir/${filename}.pdbqt"

    echo "Processing $molfile -> $output_file"

    "$mgltools_bin/pythonsh" "$prepare_script" -l "$molfile" -o "$output_file"
    # "$mgltools_bin/pythonsh" "$prepare_script" -l "$molfile" -o "$output_file" -A checkhydrogens
done

# sed -i 's/NA/N /g' /data/home/sczc640/run/yzdai/autodock/ligands/prepared_ligands/*.pdbqt


