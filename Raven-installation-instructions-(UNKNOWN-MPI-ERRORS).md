# Raven cluster installation instructions
Find below the `simsopt` and `VMEC` installation instructions for the Max Planck Institute's Raven cluster. These work as of March 15 2021, **but there is a persistent MPI error that remains unsolved.**

## Setup
1. Load the appropriate modules:
    ```bash
    module load intel/19.1.2 impi/2019.8 mkl/2020.2 git/2.26 cmake/3.18 hdf5-mpi/1.8.21 netcdf-mpi/4.4.1 fftw-mpi/3.3.9 anaconda/3/2020.02 gcc/10
    ```

2. Set up a conda virtual environment with simsopt and all of its dependencies. As many packages as possible are installed via `conda`, and those that are not available on conda are installed via `pip`. Anywhere in your file system, create a file named `simsopt.yml` with the following contents:
    ~~~~
    name: simsopt
    channels:
    - conda-forge
    dependencies:
    - python
    - numpy
    - scipy
    - cmake
    - ninja
    - pybind11
    - jax
    - jaxlib
    - scikit-build
    - matplotlib
    - monty
    - nptyping
    - Deprecated
    - randomgen
    - ruamel.yaml
    - sympy
    - h5py
    - f90nml
    - pyevtk
    - setuptools_scm
    ~~~~
    Now run
    ~~~~
    conda env create -f simsopt.yml
    ~~~~
    It will take a few minutes for `conda` to download the packages for the virtual environment.

    If you have not previously run `conda init`, do this now. You will be instructed to log out and log in again. Do this.

    Now, to activate the conda virtual environment that we will use for simsopt, enter
    ~~~~
    conda activate simsopt
    ~~~~
    Your prompt should now begin with the conda environment in parentheses. You may need to reload the modules from step 1. Check that they are all still loaded by running
    ```bash
    module list
    ```

3. Add the following lines the your `~/.bashrc` file:
    ```bash
    export LD_LIBRARY_PATH=${LD_LIBRARY_PATH}:${HDF5_HOME}/lib:${NETCDF_HOME}/lib
    export LD_LIBRARY_PATH=${LD_LIBRARY_PATH}:${MKL_HOME}/lib/intel64
    export LD_LIBRARY_PATH=${LD_LIBRARY_PATH}:/u/agood/.local/bin
    export LD_LIBRARY_PATH=$NETCDF_HOME/lib:$MKLROOT/lib/intel64
    export PYTHONPATH=${PYTHONPATH}:/raven/u/agood/.local/bin/
    ```
    You will need to re-execute this file for these changes to take effect. To do this, add the following line to your `~/.bash_profile` file (if you haven't already):
    ~~~
    source ~/.bashrc
    ~~~
    and execute
    ```bash
    source ~/.bash_profile
    ```
    You may need to reactivate your virtual environment after this step.

4. Install mpi4py:
    ```bash
    env CC=mpicc CXX=mpicxx MPICC=mpicc MPICXX=mpicxx pip install --user --no-cache-dir -v mpi4py
    ```

## Simsopt
4. Clone the `simsopt` repository and navigate to that directory:
    ```bash
    git clone https://github.com/hiddenSymmetries/simsopt.git
    cd simsopt
    ```

5. Add the following lines to the import section of `setup.py` in the simsopt directory:
    ```python
    import site
    site.ENABLE_USER_SITE = "--user" in sys.argv[1:]
    ```

6. Install simsopt
    ```bash
    env CC=gcc CXX=g++ pip install --user -e .[MPI,SPEC]
    ```

## VMEC
6. Install the fortran 90 wrapper by running
    ```bash
    pip install --user -U git+https://github.com/zhucaoxiang/f90wrap
    ```

7. `VMEC` requires a different set of modules than `simsopt`. Load them by executing the following:
    ```bash
    ml purge
    module load gcc impi/2021.4 mkl hdf5-mpi netcdf-mpi fftw-mpi anaconda
    ```

8. Clone the VMEC repository into anywhere in your file system, and navigate to that directory:
    ```bash
    git clone https://github.com/hiddenSymmetries/VMEC2000
    cd VMEC2000
    ```

9. Add the following lines to the import section of `setup.py` in the VMEC2000 directory:
    ```python
    import site
    site.ENABLE_USER_SITE = "--user" in sys.argv[1:]
    ```

10. Replace the contents of the `cmake_config_file.json` with the following:
~~~
{
    "cmake_args": [
        "-DCMAKE_C_COMPILER=/mpcdf/soft/SLE_15/packages/x86_64/intel_oneapi/2021.4/mpi/2021.4.0/bin/mpicc",
        "-DCMAKE_CXX_COMPILER=/mpcdf/soft/SLE_15/packages/x86_64/intel_oneapi/2021.4/mpi/2021.4.0/bin/mpicxx",
        "-DCMAKE_Fortran_COMPILER=/mpcdf/soft/SLE_15/packages/x86_64/intel_oneapi/2021.4/mpi/2021.4.0/bin/mpif90",
        "-DCMAKE_Fortran_FLAGS=-O2",
        "-DNETCDF_INC_PATH=/mpcdf/soft/SLE_15/packages/skylake/netcdf-mpi/intel_21.4.0-2021.4.0-impi_2021.4-2021.4.0/4.4.1/include",
        "-DNETCDF_LIB_PATH=/mpcdf/soft/SLE_15/packages/skylake/netcdf-mpi/intel_21.4.0-2021.4.0-impi_2021.4-2021.4.0/4.4.1/lib",
        "-DSCALAPACK_LIB_DIR=/mpcdf/soft/SLE_15/packages/x86_64/intel_oneapi/2021.2/mkl/latest/lib/intel64",
        "-DSCALAPACK_LIB_NAME=mkl_scalapack_lp64",
        "-DBLACS_LIB_DIR=/mpcdf/soft/SLE_15/packages/x86_64/intel_oneapi/2021.2/mkl/latest/lib/intel64",
        "-DBLACS_LIB_NAME=mkl_blacs_intelmpi_lp64"]
}
~~~

11. Install `VMEC` by running
    ```bash
    pip install --user -e .
    ```

**By the end of this, you should be able to run `import simsopt` and `import vmec` in python, but there seems to be a problem MPI on Raven. The reason for this remains unknown.**