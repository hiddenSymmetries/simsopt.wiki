This Wiki page documents the steps to install VMEC2000 and simsopt on PPPL cluster

# VMEC 

## Conda virtual environment
1. Load conda module
   ```
   module load anaconda
   ```
2. Create a conda virtual environment with python version 3.9. Let us call it `sims_int_py39` indicating that we are using python 3.9 and intel compiler.
   ```
   conda create -n sims_int_py39 python=3.9
   ```
3. Activate the newly created virtual environment
   ```
   conda activate sims_int_py39
   ```

## Intel Compiler
### Dependencies
1. Load all the required compilers and libraries by running
   ```
   module load intel openmpi szip netcdf-c netcdf-fortran
   ``` 
   The above command also load Intel MKL, which can be found running `echo $MKLROOT`. This should show MKLROOT as `/usr/pppl/intel/2019.u3/compilers_and_libraries/linux/mkl/`
2. We use MKL supplied with a different version of intel compiler to use scalapack and blacs supplied with MKL. 
   ```
   export MKLROOT=/usr/pppl/intel/2020.u1/compilers_and_libraries_2020/linux/mkl
   ```
3. Install python dependencies
   ```
   pip install --no-cache-dir mpi4py
   pip install setuptools wheel scikit-build cmake  ninja numpy f90wrap
   ```
   

### Download and Compile
0. Download the package
   ```
   git clone https://github.com/hiddenSymmetries/VMEC2000.git
   cd VMEC2000
   ``` 
1. Copy the relevant cmake config file from `cmake/machines` folder.
   ```
   cp cmake/machines/pppl_intel.json cmake_config_file.json
   ```
  
2. Build the python wheel
   ```
   python setup.py bdist_wheel
   ```
   
3. Install the built wheel
   ```
   pip install dist/*.whl
   ```

## GCC compilers
### Dependencies
1. Load all the required compilers and libraries by running
   ```
   module load gcc openmpi blacs scalapack szip netcdf-c netcdf-fortran
   ``` 
   The above command does not load Intel MKL. When compared to the corresponding step associated with intel compiler, we are loading `scalapack` and `blacs` libraries compiled with gcc. 
2. We use Intel MKL supplied with a 2019 version of intel compiler. But we don't have to load intel compilers. We need to populate the MKLROOT environment variable.
   ```
   export MKLROOT=/usr/pppl/intel/2019.u3/compilers_and_libraries/linux/mkl
   ```
3. Install python dependencies
   ```
   pip install --no-cache-dir mpi4py
   pip install setuptools wheel scikit-build cmake  ninja numpy f90wrap
   ```
   

### Download and Compile
0. Download the package
   ```
   git clone https://github.com/hiddenSymmetries/VMEC2000.git
   cd VMEC2000
   ``` 
1. Copy the relevant cmake config file from `cmake/machines` folder.
   ```
   cp cmake/machines/pppl_gcc.json cmake_config_file.json
   ```
  
2. Build the python wheel
   ```
   python setup.py bdist_wheel
   ```
   
3. Install the built wheel
   ```
   pip install dist/*.whl
   ```


## Test
1. Load installed vmec package
   ```
   python -c "import vmec; print('Success!')"
   ```
   If vmec is successfully installed, the above command should print `Success!`.


# SIMSOPT




