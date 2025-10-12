# Container and Conda environment configurations

This repository contains:
- Singularity/Apptainer definition files for GPU/CPU scientific-computing images.
- Conda environment YAMLs and helper scripts.
- A few example notebooks to validate environments.

Key directories:
- Singularity recipes: [singularity-def-files/](singularity-def-files)
  - GROMACS GPU image: [singularity-def-files/gromacs_2024.5-GPU.def](singularity-def-files/gromacs_2024.5-GPU.def)
  - AMDock + Gnina image: [singularity-def-files/AMDock_gnina.def](singularity-def-files/AMDock_gnina.def)
  - QuTiP + JAX (CUDA 11.7 compat): [singularity-def-files/qutip-jax-cuda117compat.def](singularity-def-files/qutip-jax-cuda117compat.def)
  - QuTiP + JAX (CUDA 12 compat, source): [singularity-def-files/qutip-jax-src-cuda12compat.def](singularity-def-files/qutip-jax-src-cuda12compat.def)
- Conda envs, scripts, notebooks: [conda_env_files/](conda_env_files)
  - GROMACS compiled stack: [conda_env_files/gromacs_compiled.yml](conda_env_files/gromacs_compiled.yml)
  - GROMACS conda env: [conda_env_files/gromacs.yml](conda_env_files/gromacs.yml)
  - WSL setup helper: [conda_env_files/gromacs_setup_wsl.sh](conda_env_files/gromacs_setup_wsl.sh)
  - Qiskit env + demo: [conda_env_files/qiskit_condaenv.yml](conda_env_files/qiskit_condaenv.yml), [conda_env_files/qiskit_activate.ipynb](conda_env_files/qiskit_activate.ipynb)
  - Quimb env + demo: [conda_env_files/quimb_cpuonly_4gpu_install_pytorch_manually.yml](conda_env_files/quimb_cpuonly_4gpu_install_pytorch_manually.yml), [conda_env_files/quimb_test.ipynb](conda_env_files/quimb_test.ipynb)
  - Additional envs: [conda_env_files/AMDock_condaenv.yml](conda_env_files/AMDock_condaenv.yml), [conda_env_files/distributed_condaenv.yml](conda_env_files/distributed_condaenv.yml), [conda_env_files/hpc_condaenv.yml](conda_env_files/hpc_condaenv.yml), [conda_env_files/mdanalysis-dev.yml](conda_env_files/mdanalysis-dev.yml), [conda_env_files/openfermion_cuda11x.yml](conda_env_files/openfermion_cuda11x.yml), [conda_env_files/openfermion_cuda12x.yml](conda_env_files/openfermion_cuda12x.yml), [conda_env_files/quspin_condaenv.yml](conda_env_files/quspin_condaenv.yml)

## Prerequisites

- Apptainer or Singularity for building/running images.
- NVIDIA drivers + CUDA runtime on host for GPU images (use `--nv`).
- Miniforge/Conda/Mamba for local environments.

## Build Singularity/Apptainer images

Examples:

```sh
# GROMACS 2024.5 GPU image
apptainer build gromacs_2024.5-gpu.sif singularity-def-files/gromacs_2024.5-GPU.def

# AMDock + Gnina image
apptainer build amdock_gnina.sif singularity-def-files/AMDock_gnina.def

# QuTiP + JAX (CUDA 12 compat, build from source)
apptainer build qutip_jax_cuda12.sif singularity-def-files/qutip-jax-src-cuda12compat.def
```

Run examples:

```sh
# Enable GPU passthrough with --nv
# GROMACS: launch Jupyter (as in the recipe help), bind current dir
apptainer run --nv -B "$PWD:/host_pwd" --pwd /host_pwd gromacs_2024.5-gpu.sif

# GROMACS: run a job
apptainer run --nv gromacs_2024.5-gpu.sif gmx mdrun -s topol.tpr

# AMDock/Gnina: check CLI
apptainer exec --nv amdock_gnina.sif gnina --help
```

Notes:
- The GROMACS image installs AmberTools, Biobb, MDAnalysis, and common analysis tools, and includes CHARMM36 (Jul 2022) and Martini 3 force fields under `/usr/local/share/gromacs/top`.
- Recipes use Miniforge/conda-forge and are designed to be reproducible.

## Create conda environments

Many YAMLs include a hard-coded `prefix:`. To install into a named environment in your own prefix, strip the line:

```sh
# Create env from YAML while removing any 'prefix:' line
sed '/^prefix:/d' conda_env_files/gromacs_compiled.yml | mamba env create -n gromacs_compiled -f -
```

Common examples:

```sh
# GROMACS envs
sed '/^prefix:/d' conda_env_files/gromacs.yml | mamba env create -n gromacs -f -
sed '/^prefix:/d' conda_env_files/gromacs_compiled.yml | mamba env create -n gromacs_compiled -f -

# Qiskit
sed '/^prefix:/d' conda_env_files/qiskit_condaenv.yml | mamba env create -n qiskit -f -

# Quimb (CPU-only; see YAML for torch notes)
sed '/^prefix:/d' conda_env_files/quimb_cpuonly_4gpu_install_pytorch_manually.yml | mamba env create -n quimb -f -

# AMDock
sed '/^prefix:/d' conda_env_files/AMDock_condaenv.yml | mamba env create -n amdock -f -
```

WSL helper:

```sh
# Installs Miniforge and sets up a 'gromacs' env on WSL
bash conda_env_files/gromacs_setup_wsl.sh
```

## Notebooks

- Qiskit demo: [conda_env_files/qiskit_activate.ipynb](conda_env_files/qiskit_activate.ipynb)
  - Uses IBM Runtime EstimatorV2, includes examples with a fake backend and layout/ISA compilation.
  - To run on real hardware, configure IBM Quantum credentials in your environment.

- Quimb demo: [conda_env_files/quimb_test.ipynb](conda_env_files/quimb_test.ipynb)
  - Tests imports/visuals; select the “quimb” kernel after creating the env.

Launch Jupyter:

```sh
mamba activate <env>
jupyter lab
```

## Tips

- GPU containers require `--nv` and compatible host drivers.
- For conda reproducibility, prefer Miniforge and `channel_priority strict`.
- If a YAML fails due to solver conflicts, try `mamba` and Linux x86_64.