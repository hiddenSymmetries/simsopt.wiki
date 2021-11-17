Here, instructions are given for installing simsopt from source on the IPP cluster Cobra. These steps worked as of 17 November 2021. Similar steps should work on the IPP cluster Raven.

Begin with the following modules loaded:

~~~~
Currently Loaded Modulefiles:
  1) intel/19.1.3         3) mkl/2020.4           5) netcdf-mpi/4.4.1     7) gcc/9
  2) impi/2019.9          4) hdf5-mpi/1.8.22      6) anaconda/3/2020.02
~~~~
Even though the Intel compiler will be used, it is necessary to load the gcc module, as the Intel C++ compiler relies on some gnu libraries.

Next, we will set up a conda virtual environment with simsopt and all of its dependencies. As many packages as possible are installed via `conda`, and those that are not available on conda are installed via `pip`. Anywhere in your file system, create a file named `simsopt.yml` with the following contents:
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
  - nptyping
  - Deprecated
  - sympy
  - h5py
  - f90nml
~~~~
Now run
~~~~
conda env create -f simsopt.yml
~~~~
It will take a few minutes for `conda` to set up the virtual environment.


