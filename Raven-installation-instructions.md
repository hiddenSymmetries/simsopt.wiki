# Raven installation instructions

The instructions below will install `simsopt`, `VMEC`, and `booz_xform` for the [Max Planck Computing and Data Facility's](https://www.mpcdf.mpg.de) [Raven supercomputer](https://docs.mpcdf.mpg.de/doc/computing/raven-user-guide.html). These instructions work as of June 2026.


## Setup environment
1. Load the required modules:
	```bash
	module load intel/21.7.1 impi/2021.7 anaconda/3/2023.03
	module load mkl/2021.2 netcdf-mpi mpi4py fftw-mpi boost-mpi/1.79
	```
	
2. Set environment variables. These must also be available at runtime, so include the following also in your submit scripts.
	```bash
	export LD_LIBRARY_PATH=${LD_LIBRARY_PATH}:${NETCDF_HOME}/lib:${MKL_HOME}/lib/intel64
	```

3. Set up a virtual environment as explained here: https://docs.mpcdf.mpg.de/doc/computing/software/data_analytics-machine_learning#how-to-install-additional-python-packages
	```bash
	python -m venv --system-site-packages <path/to/my_venv>
	source <path/to/my_venv>/bin/activate
	```


## Install simsopt
4. Clone the `simsopt` repository and navigate to that directory:
    ```bash
    git clone https://github.com/hiddenSymmetries/simsopt.git
    cd simsopt
    ```

5. Install requirements. As of July 14th, 2025, you should change ```numpy >= 1.21.0``` to ```numpy < 1.24.0``` inside of ```requirements.txt```:
	```bash
	pip install -r requirements.txt
	```
	
6. Install simsopt
	```bash
	pip install -e .[MPI,SPEC]
	```

If you do not need `SPEC`, you may want to simply run `pip install -e .[MPI]`, as `SPEC` sometimes has some problems with newer versions of `numpy`.

If you do not need `VMEC`, for example if you are running stage-2 coil optimisation, you can stop here.

## Install VMEC
7. If you do need `VMEC`, clone the `hiddenSymmetries/VMEC2000` repository and navigate to that directory:
    ```bash
    git clone https://github.com/hiddenSymmetries/VMEC2000
    cd VMEC2000
    ```

8. Install requirements:
	```bash
	pip install f90wrap scikit-build
	```

9. Replace `cmake_config_file.json` with the following, replacing the environmental variables with the appropriate paths, such as the `sed` commands below:
	```JSON
	{
	    "cmake_args": [
	        "-DCMAKE_C_COMPILER=mpiicc",
	        "-DCMAKE_CXX_COMPILER=mpiicpc",
	        "-DCMAKE_Fortran_COMPILER=mpiifort",
	        "-DNETCDF_INC_PATH=${NETCDF_HOME}/include",
	        "-DNETCDF_LIB_PATH=${NETCDF_HOME}/lib",
	        "-DBLA_VNEDOR=Intel10_64lp",
	        "-DSCALAPACK_LIB_DIR=${MKL_HOME}/lib/intel64",
	        "-DSCALAPACK_LIB_NAME=mkl_scalapack_lp64",
	        "-DBLACS_LIB_DIR=${MKL_HOME}/lib/intel64",
	        "-DBLACS_LIB_NAME=mkl_blacs_intelmpi_lp64"
	    ]
	}
	```
	```bash
	sed -i 's#\${NETCDF_HOME}#'${NETCDF_HOME}'#g' cmake_config_file.json
	sed -i 's#\${MKL_HOME}#'${MKL_HOME}'#g' cmake_config_file.json
	```

10. Install VMEC:
	```bash
	python setup.py build_ext
	python setup.py install
	```

11. Install the appropriate numpy and pandas versions:
```bash
pip uninstall -y pandas numpy
pip install "numpy<2" "pandas<2.2"
```

12. The f90wrap installation probably didn't work earlier. Probably this is inneficient, but I made it work by uninstalling and reinstalling f90wrap. I have no idea how these things work, so probably best just to do exactly what I did:
```bash
pip uninstall f90wrap
pip install --no-cache-dir --force-reinstall f90wrap
```

## Install booz_xform
13. If you need `booz_xform`, it can be installed via

```bash
pip install booz_xform
```
