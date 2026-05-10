## Mac M5 Installation

This worked for me as of May 10, 2026. I'd like to thank ChatGPT as an invaluable co-author (and, in large part, main author) of these instructions.

First, install Xcode Command Line Tools (if you haven't already):

```bash
xcode-select --install
```

### Part 1: Conda stuff

Install some version of conda. I used miniforge, but I honestly have no idea what the difference is between any of these.

```bash
curl -L https://github.com/conda-forge/miniforge/releases/latest/download/Miniforge3-MacOSX-arm64.sh -o ~/Miniforge3.sh
bash ~/Miniforge3.sh
```

Accept the license, use the default install location, and agree to `conda init`. Then, restart your terminal. Then, configure conda:

```bash
conda config --add channels conda-forge
conda config --set channel_priority strict
```

Finally, create a conda virtual environment.

```bash
conda create -n simsopt_env python=3.11
conda activate simsopt_env
```

### Step 2: Compilers and libraries

Install a bunch of libraries:

```bash
conda install compilers netcdf-fortran openmpi-mpicc openmpi-mpifort openblas scalapack
```

Restart your terminal, then reactivate your conda environment:

```bash
conda activate simsopt_env
```

Install more packages. Note that the current simsopt build system requires `scikit-build-core` and `pybind11`. Install these explicitly — the older `scikit-build` package won't work.

```bash
conda install mpi4py scikit-build numpy
conda install meson-python scikit-build-core pybind11
conda install pip
pip install --no-build-isolation f90wrap
```

Install more packages!

```bash
conda install llvm-openmp numpy jax jaxlib scipy Deprecated nptyping monty "ruamel.yaml" sympy f90nml randomgen pyevtk
conda install cmake ninja setuptools_scm
```

Handle C++ and Clang nonsense. Note: Clang 17 is required.

```bash
conda install "clang_osx-arm64=17" "clangxx_osx-arm64=17"
```

### Step 4: Clone and install simsopt

```bash
git clone https://github.com/hiddenSymmetries/simsopt.git
cd simsopt
```

Note: the `CXXFLAGS` variable is needed to ensure the OpenMP header (`omp.h`) is found from the conda environment.

```bash
CXXFLAGS="-I$CONDA_PREFIX/include" pip install --no-build-isolation -e .
```

### Step 5: Verify the installation

```bash
python -c "import simsopt; print(simsopt.__file__)"
```

The output should point to the cloned repository directory.

---

### Updating simsopt

To pull the latest changes from the upstream repository:

```bash
git pull origin main
CXXFLAGS="-I$CONDA_PREFIX/include" pip install --no-build-isolation -e .
```

