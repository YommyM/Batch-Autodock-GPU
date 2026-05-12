# Batch-Autodock-GPU 脚本说明

本仓库仅保留 AutoDock-GPU 批处理相关脚本，不包含任何对接结果、日志、模型输出或中间产物目录。

## 项目目标

- 支持大规模受体-配体组合任务生成与 GPU 并行对接。
- 支持多种任务场景：`all_5`、`conformal`、`proteins`、`benchmark/query`。
- 支持常见后处理：缺失任务检查、结果打包、能量提取、批量清理。

## 运行环境

多数脚本依赖以下环境（按需）：

- `bash`
- `AutoDock-GPU`（命令：`autodock_gpu_64wi`）
- `MGLTools`（`pythonsh`、`prepare_ligand4.py`、`prepare_gpf4.py`）
- `AutoGrid4`（命令：`autogrid4`）
- 集群环境模块（示例：`openmpi/4.1.5_gcc11.4_ucx1.14.1_cuda11.8`）
- `SLURM`（`.slurm` 脚本）

> 说明：脚本中大量路径为作者环境绝对路径，迁移使用前请统一修改路径变量。

## 脚本总览（按目录）

### 根目录脚本

#### `scripts/prepare_ligands.sh`

- 功能：将 `mol2` 配体批量转换为 `pdbqt`（调用 `prepare_ligand4.py`）。
- 输入：`input_dir` 下所有 `*.mol2`。
- 输出：`output_dir` 下同名 `*.pdbqt`。
- 典型用途：对接前配体标准化预处理。

#### `scripts/prepare_fld.sh`

- 功能：按受体对应盒子参数生成 `gpf`，再调用 `autogrid4` 生成栅格文件。
- 输入：受体目录、盒子配置文件（`*_config.txt`）。
- 输出：每个受体目录下 `.gpf/.glg` 及相关网格结果。
- 典型用途：为 AutoDock-GPU 提供 `maps.fld` 前置栅格准备。

#### `scripts/move_pdbqt.sh`

- 功能：将扁平目录中的 `*.pdbqt` 按文件名拆分到同名子目录。
- 输入：`BASE_DIR` 下 `*.pdbqt` 文件。
- 输出：`BASE_DIR/<protein>/<protein>.pdbqt` 目录结构。
- 典型用途：整理受体目录结构，匹配批处理脚本期望格式。

#### `scripts/move_dlg.sh`

- 功能：扫描结果目录中的所有 `.dlg` 并打包为 `tar.gz`。
- 输入：`result` 目录下递归 `.dlg` 文件。
- 输出：`targetdir/dlg.tar.gz`（归档内统一前缀 `dlg/`）。
- 典型用途：归档最佳/全部对接日志，便于传输与存储。

#### `scripts/find_undocked.sh`

- 功能：根据任务清单检查是否缺失 `.xml` 或 `.dlg` 输出，生成补跑清单。
- 输入：`docking_tasks.txt`。
- 输出：`docking_tasks_undock.txt`（未完成受体-配体组合）。
- 典型用途：断点续跑、失败任务回补。

#### `scripts/extract_energy.sh`

- 功能：并行解析所有 `.xml` 中 `<free_NRG_binding>`，汇总 CSV。
- 输入：结果目录下递归 `*.xml`。
- 输出：`summary_best_results.csv`（列：`Protein,Ligand,Energy`）。
- 典型用途：批量统计对接能量用于后续分析。

#### `scripts/delete_files.sh`

- 功能：对目标目录列表进行批量删除并清理空目录。
- 输入：`TARGET_DIRS` 中配置目录。
- 输出：无文件输出（执行删除）。
- 典型用途：清理大规模中间文件、回收磁盘空间。
- 注意：当前实现实际按批删除“所有文件”，并非仅 `.pdbqt`，使用前务必复核。

#### `scripts/tmp.sh`

- 功能：统计两个目录中重名子目录，并可确认后批量删除其中一侧重名目录。
- 输入：`dir1` 与 `dir2` 两个目录。
- 输出：终端统计与删除结果。
- 典型用途：去重整理分组数据目录。
- 注意：包含 `rm -rf`，仅在确认路径正确后使用。

---

### `scripts/conformal/`

#### `scripts/conformal/generate_tasks.sh`

- 功能：笛卡尔积生成受体与配体任务列表。
- 输入：`RECEPTOR_DIR`（受体子目录）、`LIGAND_DIR`（`*.pdbqt`）。
- 输出：`TASK_DIR/docking_tasks.txt`。
- 典型用途：`conformal` 分组批量任务准备。

#### `scripts/conformal/run_docking.sh`

- 功能：按 `GPU_ID/TOTAL_GPUS` 对任务分片并并行调用 AutoDock-GPU。
- 输入：命令行参数 `GPU_ID TOTAL_GPUS` + `docking_tasks.txt`。
- 输出：`outputs/<receptor>/*.pdbqt*` 与 `logs/*.log`。
- 特性：通过 FIFO 信号量限制单卡并发（`MAX_CONCURRENT_JOBS`）。

#### `scripts/conformal/run_all.slurm`

- 功能：SLURM 单作业内拉起多 GPU 子进程（默认 8 卡）。
- 输入：依赖同目录 `run_docking.sh`。
- 输出：SLURM `out/err` 日志与各 GPU 对接结果。
- 典型用途：一键提交整组 conformal 任务。

---
### 以下内容仅作记录
---

### `scripts/all_5/`

#### `scripts/all_5/generate_tasks.sh`

- 功能：按分组（如 `g1tog8`）生成任务清单。
- 输入：分组受体目录 + 配体目录。
- 输出：`results/all_5/g*/docking_tasks.txt`。

#### `scripts/all_5/run_docking.sh`

- 功能：多 GPU 分片对接，逻辑与 `conformal/run_docking.sh` 类似。
- 输入：`GPU_ID TOTAL_GPUS` + 指定分组任务文件。
- 输出：分组 `outputs/` 与 `logs/`。
- 特性：可切换普通任务清单或“补跑清单”（undock 文件）。

#### `scripts/all_5/run_all.slurm`

- 功能：SLURM 8 卡并发调度 `run_docking.sh`。
- 适用：整组批量跑任务。

#### `scripts/all_5/run_one.slurm`

- 功能：SLURM 单卡版本，调用一次 `run_docking.sh`。
- 适用：补跑、小规模验证或单卡调试。

---

### `scripts/proteins/`

#### `scripts/proteins/generate_tasks.sh`

- 功能：针对 proteins 场景生成任务清单。
- 输入：受体目录 + 配体目录。
- 输出：`results/proteins/*/docking_tasks.txt`。

#### `scripts/proteins/run_docking.sh`

- 功能：多 GPU 并发对接（带“已完成任务跳过”逻辑，检查 `out_file.xml`）。
- 输入：`GPU_ID TOTAL_GPUS`。
- 输出：`outputs/` 与 `logs/`。

#### `scripts/proteins/run_docking copy.sh`

- 功能：旧版/备份版多 GPU 对接脚本。
- 说明：存在先判断 `out_file` 再赋值的逻辑问题，建议仅作历史参考。

#### `scripts/proteins/run_docking_per.sh`

- 功能：指定单一受体与小批配体列表进行串行测试。
- 输入：脚本内 `RECEPTOR_ID` 与 `LIGAND_LIST`。
- 输出：`results/single_test/<RECEPTOR_ID>/` 下结果和日志。
- 典型用途：快速验证参数与环境。

---

### `scripts/benchmark/`

#### `scripts/benchmark/generate_tasks.sh`

- 功能：为 benchmark 或 query 场景生成任务清单（通过改路径变量切换）。
- 输入：受体目录 + 配体目录。
- 输出：`docking_tasks.txt`。

#### `scripts/benchmark/run_docking.sh`

- 功能：benchmark/query 场景多 GPU 并发对接，支持已完成任务跳过。
- 输入：`GPU_ID TOTAL_GPUS` + 场景路径配置。
- 输出：对应 `outputs/` 与 `logs/`。

## 推荐执行流程

1. 准备配体：`prepare_ligands.sh`
2. 准备受体目录结构：`move_pdbqt.sh`
3. 生成网格：`prepare_fld.sh`
4. 生成任务：`*/generate_tasks.sh`
5. 提交计算：`*.slurm` 或 `run_docking.sh`
6. 补跑失败：`find_undocked.sh` + 再次 `run_docking.sh`
7. 汇总与归档：`extract_energy.sh`、`move_dlg.sh`
8. 清理空间：`delete_files.sh`（谨慎）
