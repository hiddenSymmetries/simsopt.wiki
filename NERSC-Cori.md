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

Finally, if you wish to use the `booz_xform` module, it can be installed using

    pip install –no-cache-dir booz_xform


# Installing from source