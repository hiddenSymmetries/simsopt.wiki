#!/bin/bash

# Function to check last command's success
check_success() {
    if [ $? -ne 0 ]; then
        echo "Error: $1. Exiting."
        exit 1
    fi
}

# Ensure Conda is available
type conda >/dev/null 2>&1 || { echo "conda command not found. Please install Anaconda/Miniconda first."; exit 1; }

echo "Adding conda-forge channel..."
conda config --add channels conda-forge
check_success "Failed to add conda-forge channel"

echo "Enter the name for the new conda environment (e.g., orbit_resonance):"
read -p "Your input: " env_name
# Add validation for env_name if needed

echo "Creating conda environment: $env_name"
conda create -n "$env_name" python=3.10
check_success "Failed to create conda environment $env_name"

echo "Activating conda environment: $env_name"
eval "$(conda shell.bash hook)"
conda activate "$env_name"
check_success "Failed to activate conda environment $env_name"

# Install Dependencies
echo "Installing SIMPSOPT dependencies..."
conda install -y compilers netcdf-fortran openmpi-mpicc openmpi-mpifort openblas scalapack gsl --name "$env_name"
check_success "Failed to install SIMSOPT dependencies"

echo "Installing VMEC dependencies..."
conda install -y mpi4py scikit-build numpy meson-python pybind11 llvm-openmp jax jaxlib scipy Deprecated nptyping monty ruamel.yaml sympy f90nml randomgen pyevtk --name "$env_name"
check_success "Failed to install VMEC dependencies"

# Install f90wrap and specific version of nptyping with pip
# (some turtorials suggest pip install --no-build-isolation f90wrap nptyping==1.4.4 instead)
pip install f90wrap nptyping==1.4.4
check_success "Failed to install dependencies with pip"

# VMEC Python Extension Installation
## get the path to conda enviroment:
env_path=$(conda info --envs | grep "\b$env_name\b" | awk '{print $NF}')
[ -z "$env_path" ] && { echo "Error: Path for '$env_name' not found. Exiting."; exit 1; }

cd VMEC2000 || { echo "Error: VMEC2000 directory not found. Exiting."; exit 1; }
cat > cmake_config_file.json <<EOF
{
    "comments": "For conda compilers and libraries",
    "cmake_args": [
        "-DCMAKE_C_COMPILER=mpicc",
        "-DCMAKE_Fortran_COMPILER=mpifort",
        "-DUSER_INC_DIR=$env_path/include",
        "-DUSER_LIB_DIR=$env_path/lib",
        "-DBLA_VENDOR=OpenBLAS"
    ]
}
EOF
echo "Created cmake_config_file.json"
conda install -y cmake --name "$env_name"
python setup.py build_ext
python setup.py install
python -c "import vmec; print('VMEC Python extension successfully installed')"
cd ..

# SIMSOPT Installation
cd simsopt || { echo "Error: simsopt directory not found. Exiting."; exit 1; }
env CC=$(which mpicc) CXX=$(which mpicxx) pip install -e .
check_success "Failed to install SIMSOPT"
cd ..

# BOOZ_XFORM Installation
cd booz_xform || { echo "Error: booz_xform directory not found. Exiting."; exit 1; }
env CC=$(which mpicc) CXX=$(which mpicxx) pip install -e .
check_success "Failed to install BOOZ_XFORM"
cd ..

echo "Successfully installed SIMSOPT into the conda environment '$env_name'"
echo "To activate, run: conda activate $env_name"
