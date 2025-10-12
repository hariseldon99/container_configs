#!/bin/bash

# Download and install Miniforge
wget https://github.com/conda-forge/miniforge/releases/download/24.11.0-0/Miniforge3-Linux-x86_64.sh -O Miniforge3.sh
bash Miniforge3.sh -bfp $HOME/miniforge3
$HOME/miniforge3/bin/conda init
conda update conda -y
rm Miniforge3.sh
source ~/.bashrc

# Create a conda environment called gromacs
conda create -n gromacs -y

# Activate the gromacs environment
conda activate gromacs
conda install -c bioconda -c conda-forge vmd pdb2pqr openbabel pymol-open-source nglview mdanalysis gromacs_py gromacs==2024.4=nompi_cuda_h5cb645a_0 -y
