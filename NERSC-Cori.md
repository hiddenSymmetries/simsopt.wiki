If you plan to use simsopt in your own scripts without editing simsopt itself, you can install a pre-compiled binary package. If however you plan to edit simsopt itself, you should install from source.

[NERSC's documentation](https://docs.nersc.gov/development/languages/python/nersc-python/) describes several approaches for using python. "Option 2" will be used here. We will use the `conda` package manager to install many of the required packages.


# Installing pre-compiled binary package with conda

These instructions worked as of December 2021. 

First, load one of the `python/3.x` modules, e.g. `module load python`. When writing up these instructions, the module `python/3.8-anaconda-2020.11` was used. 

Next, create a conda virtual environment using

    conda create -n 20211230-01-simsoptFromConda
    source activate 20211230-01-simsoptFromConda

Here, `20211230-01-simsoptFromConda` is a name we are giving to the virtual environment, and you can replace this string with another name of your choice if you like. In the second line above, note that [NERSC's documentation](https://docs.nersc.gov/development/languages/python/nersc-python/) recommends using `source activate` instead of `conda activate`.

Conda can install packages from several "channels". We want to have conda use the `default` channel with highest priority, then use the `conda-forge` channel with lower priority. To add `conda-forge` with lower priority, enter

    conda config --append channels conda-forge

To confirm the channels that conda will use and their order of priority, enter `conda info`. The result should look like this:

~~~~
     active environment : 20211230-01-simsoptFromConda
    active env location : /global/homes/l/landrema/.conda/envs/20211230-01-simsoptFromConda
            shell level : 1
       user config file : /global/homes/l/landrema/.condarc
 populated config files : /global/homes/l/landrema/.condarc
          conda version : 4.9.2
    conda-build version : 3.20.5
         python version : 3.8.5.final.0
       virtual packages : __glibc=2.26=0
                          __unix=0=0
                          __archspec=1=x86_64
       base environment : /usr/common/software/python/3.8-anaconda-2020.11  (read only)
           channel URLs : https://repo.anaconda.com/pkgs/main/linux-64
                          https://repo.anaconda.com/pkgs/main/noarch
                          https://repo.anaconda.com/pkgs/r/linux-64
                          https://repo.anaconda.com/pkgs/r/noarch
                          https://conda.anaconda.org/conda-forge/linux-64
                          https://conda.anaconda.org/conda-forge/noarch
          package cache : /usr/common/software/python/3.8-anaconda-2020.11/pkgs
                          /global/homes/l/landrema/.conda/pkgs
       envs directories : /global/homes/l/landrema/.conda/envs
                          /usr/common/software/python/3.8-anaconda-2020.11/envs
               platform : linux-64
             user-agent : conda/4.9.2 requests/2.24.0 CPython/3.8.5 Linux/4.12.14-150.75-default sles/15 glibc/2.26
                UID:GID : 43298:43298
             netrc file : /global/homes/l/landrema/.netrc
           offline mode : False
~~~~

Note that in the `channel URLs` section, the `repo.anaconda.com` lines (which represent the `default` channel) appear above the `conda.anaconda.org/conda-forge` lines, indicating that `conda-forge` has lower priority. If you have previously added the `conda-forge` channel with higher priority than `default`, you can remove it using `conda config --remove channels conda-forge` before `conda config --append channels conda-forge`

Finally, we install simsopt using

    conda install -c hiddensymmetries simsopt

You will be asked by conda to confirm that you want to proceed - press enter. Installation will take a minute or so.

Simsopt should now be installed. You can confirm using

    python -c "import simsopt; print(simsopt.__version__, 'Success')"

If you do not need VMEC and MPI (for instance if you are doing stage-2 coil optimization), then you can stop here.

To use MPI with simsopt, we must build `mpi4py` using the system's MPI. To do this, run

    env CC=cc MPICC=cc pip install --no-cache-dir mpi4py

(The `--no-cache-dir` option is usually unnecessary, but it ensures that a clean build is performed in case any temporary files are left from previous unsuccessful build attempts.)

Note that on Cori, simsopt modules that use MPI can only be imported in python from a compute node (either via a batch script or using `srun` in an [interactive session](https://docs.nersc.gov/jobs/interactive/)), not from a login node. The reason is that Cori does not allow MPI to be initialized from a login node. If you try, python will exit with an error like this:
~~~~
[Thu Dec 30 06:30:08 2021] [unknown] Fatal error in PMPI_Init_thread: Other MPI error, error stack:
MPIR_Init_thread(537): 
MPID_Init(246).......: channel initialization failed
MPID_Init(647).......:  PMI2 init failed: 1 
Aborted
~~~~
To check simsopt components that use MPI, you can start an interactive job using

    salloc --nodes 1 --qos interactive --time 00:05:00 --constraint knl

and, once the interactive session begins, try something like the following:

    srun python -c "import simsopt.util.mpi; print('success')"

If you wish to use VMEC with simsopt, you must install the python-wrapped VMEC from source. (A pre-compiled VMEC module is not yet available.) To do this, we need a `netcdf` module loaded, which in turn requires an `hdf5` module; either the serial or parallel versions of `hdf5`/`netcdf` should work. For the instructions here, the following module commands were used:

~~~~
module swap craype-haswell craype-mic-knl
module load cray-hdf5-parallel cray-netcdf-hdf5parallel python cmake
~~~~

which resulted in the following modules being loaded:

~~~~
Currently Loaded Modulefiles:
  1) modules/3.2.11.4                                 14) job/2.2.4-7.0.1.1_3.55__g36b56f4.ari
  2) altd/2.0                                         15) dvs/2.12_2.2.167-7.0.1.1_17.11__ge473d3a2
  3) darshan/3.2.1                                    16) alps/6.6.58-7.0.1.1_6.30__g437d88db.ari
  4) craype-network-aries                             17) rca/2.2.20-7.0.1.1_4.74__g8e3fb5b.ari
  5) intel/19.0.3.199                                 18) atp/2.1.3
  6) craype/2.6.2                                     19) PrgEnv-intel/6.0.5
  7) cray-libsci/19.06.1                              20) craype-mic-knl
  8) udreg/2.3.2-7.0.1.1_3.61__g8175d3d.ari           21) cray-mpich/7.7.10
  9) ugni/6.0.14.0-7.0.1.1_7.63__ge78e5b0.ari         22) craype-hugepages2M
 10) pmi/5.0.14                                       23) cray-hdf5-parallel/1.10.5.2
 11) dmapp/7.1.1-7.0.1.1_4.72__g38cf134.ari           24) cray-netcdf-hdf5parallel/4.6.3.2
 12) gni-headers/5.0.12.0-7.0.1.1_6.46__g3b1768f.ari  25) python/3.8-anaconda-2020.11
 13) xpmem/2.2.20-7.0.1.1_4.28__g0475745.ari          26) cmake/3.21.3
~~~~

Next, the VMEC module requires our fork of the `f90wrap` package, which is installed using

    pip install -U git+https://github.com/zhucaoxiang/f90wrap

Next, navigate to where you wish to install the VMEC2000 repository (e.g. your home directory) and then clone the repository using

    git clone https://github.com/hiddenSymmetries/VMEC2000.git

Change into the `VMEC2000` directory. Copy the file `cmake/machines/cori_intel.json` on top of the file `cmake_config_file.json`, replacing it. The file `cmake_config_file.json` should now read

~~~~
{
    "cmake_args": [
           "-DNETCDF_INC_PATH=/opt/cray/pe/netcdf-hdf5parallel/4.6.3.2/INTEL/19.0/include",
           "-DNETCDF_LIB_PATH=/opt/cray/pe/netcdf-hdf5parallel/4.6.3.2/INTEL/19.0/lib",
           "-DSCALAPACK_LIB_DIR=/opt/intel/compilers_and_libraries_2019.3.199/linux/mkl/lib/intel64",
           "-DBLACS_LIB_DIR=/opt/intel/compilers_and_libraries_2019.3.199/linux/mkl/lib/intel64",
           "-DSCALAPACK_LIB_NAME=mkl_scalapack_lp64",
           "-DBLACS_LIB_NAME=mkl_blacs_openmpi_lp64",
           "-DCMAKE_C_COMPILER=cc",
           "-DCMAKE_CXX_COMPILER=CC",
           "-DCMAKE_Fortran_COMPILER=ftn",
           "-DBLA_VENDOR=Intel10_64lp"]
}
~~~~
**Presently `pip install .` is failing with an error that no fortran compiler can be found. We need to fix this.**

If any problems arise during compilation, it is recommended to run `rm _skbuild` to delete temporary files from earlier unsuccessful installation attempts.

Finally, if you wish to use the `booz_xform` module, it can be installed using

    pip install –no-cache-dir booz_xform


# Installing from source