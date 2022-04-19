# Mac M1 Installation Instructions
Find below the simsopt and `VMEC` installation instructions from source onto a mac with an M1 chip. The `simsopt` installation works as of March 21 2021. **The `VMEC` installation does NOT work, although it is unclear why and where it breaks, and it seems to be very nearly working.**

## Simsopt installation

Much of this installation is similar to the standard Mac installation instructions, but for completeness the entire instruction set will be included here.

## Macports
1. Install macports. The installation instructions can be found [here](https://www.macports.org/install.php).

2. Install openmpi. Multiple versions of openmpi are avaialable. Here openmpi version that matches with clang11 is installed.
    ```bash
    sudo port install openmpi-clang11
    sudo port select --set mpi openmpi-clang11-fortran
    ```
   Installation of openmpi-clang11 also install python 3.9. Set this version of python3.9 as default python version.
    ```bash
    sudo port select --set python python39
    sudo port select --set python3 python39
    ```

3. Select the proper `mpi` version:
    ```bash
    sudo port select --set mpi openmpi-mp-fortran
    ```

## Python3 venv
Mac Catalina (10.15) comes with python 3.7, which can be accessed with python3 command. But we are using the python3.9 from macports. Assuming you ran the step 2 in Macports section
4. Create a virtual environment named `simsopt_ve` using `venv` module
    ```bash
    python3 -m venv <path_where_you_want_the_venv>/simsopt_ve
5. Activate the virtual environment. 
    ```bash
    source <path_where_you_want_the_venv>/simsopt_ve/bin/activate
    ```
   After activating the virtual environment, `(simsopt_ve)` should appear in front of the command prompt.
6. To confirm that `simsopt_ve` is activated, run `which python`, which should point to `<path_where_you_want_the_venv>/simsopt_ve/bin/python`.

## Homebrew
7. Install homebrew by running
    ```bash
    /bin/bash -c "$(curl -fsSL https://raw.githubusercontent.com/Homebrew/install/HEAD/install.sh)"
    ```
8. Add homebrew to path:
    ```bash
    echo 'eval "$(/opt/homebrew/bin/brew shellenv)"' >> /Users/agood/.zprofile eval "$(/opt/homebrew/bin/brew shellenv)"
    ```

## OpenBLAS
9. Install `openBLAS` by running
    ```
    echo 'eval "$(/opt/homebrew/bin/brew shellenv)"' >> /Users/agood/.zprofileeval "$(/opt/homebrew/bin/brew shellenv)"
    ```

9. Set up the `openBLAS` path:
    ```
    export PKG_CONFIG_PATH="/opt/homebrew/opt/openblas/lib/pkgconfig" OPENBLAS="$(brew --prefix openblas)"
    ```

## Simsopt
10. Clone the `simsopt` directory anywhere in your file system, and navigate to that directory
    ```bash
    git clone git@github.com:hiddenSymmetries/simsopt.git
    cd simsopt
    ```

11. In the `CMakeLists.txt` file, replace all instances of `march=native` with `mpcu=apple-m1`.

12. Install `simsopt` by running
    ```bash
    OPENBLAS="$(brew --prefix openblas)" pip install -e ".[MPI]"
    ```

## `VMEC` installation
**NOTE: These installation instructions do not work, but they seem to be close. One possible reason why it breaks is that `gcc9` is not available on M1 chips, and running `VMEC` with `gcc11` has not been tested.**

1. Install various required packages using homebrew:
    ```bash
    brew install netcdf-fortran openmpi-mpicc openmpi-mpifort openblas scalapack ninja netcdf mpi4py
    ```

2. Install the same packages (when possible) using macports (although this may not be correct), and select the proper version of mpi:
    ```bash
    sudo port install netcdf-fortran openblas scalapack gcc11 netcdf
    sudo port select --set mpi mpich-mp-fortran
    ```

3. Install various required packages with `pip` (many of these should already be handled from the `simsopt` installation)
    ```bash
    pip install mpi4py scikit-build numpy f90wrap ninja
    ```
4. Clone `VMEC2000` repository into anywhere in your file system, and navigate to that folder:
    ```bash
    git clone https://github.com/hiddenSymmetries/VMEC2000
    cd VMEC2000
    ```

4. In the `Makefile` file inside the `VMEC2000` folder, replace all instances of `march=native` with `mpcu=apple-m1`.

5. Change `cmake_config_file.json` to:
    ```bash
    {
        "cmake_args": [
            "-DCMAKE_C_COMPILER=clang",
            "-DCMAKE_CXX_COMPILER=clang",
            "-DCMAKE_Fortran_COMPILER=mpif90",
            "-DNETCDF_INC_PATH=opt/homebrew/opt/netcdf",
            "-DNETCDF_LIB_PATH=opt/homebrew/opt/netcdf",
            "-DNETCDF_I=opt/local/include/netcdf.inc"]
    }
    ```

6. Install `VMEC` by running
    ```bash
    python setup.py build_ext
    python setup.py install
    ```