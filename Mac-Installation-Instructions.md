# Mac installation instructions
Before installing `simsopt`, get `openmpi` either through HomeBrew or MacPorts. Then install conda.
## Macports

1. Install macports. The installation instructions can be found [here](https://www.macports.org/install.php).

2. Install gcc. Here gcc9 is shown. To find out the available versions of gcc use `port search gcc`.
    > sudo port install gcc9
3. After installing gcc9, set it as default gcc. To find the installed versions of gcc use the command `port select --list gcc`. Since we have only gcc9,
    > sudo port select --set gcc mp-gcc9
4. Install openmpi. 
    > sudo port install openmpi
5. (Optional) Install wget, if you want to download simsopt source code as a  zip file
    > sudo port install wget

## Conda
Coming soon.

# Install simsopt
0. If using conda virtual environment, activate the virtual environment
    > conda activate <your_ve>
1. Install simsopt. It is advisable to install mpi4py also along with simsopt. 
    1. If installing from pypi, it is very simple.
         > pip install "simsopt[MPI]"
    2. For local install, get the source code either by downloading the zip file and unzip or via git. If using zip file
         ```bash
          wget https://github.com/hiddenSymmetries/simsopt/archive/refs/heads/master.zip
          unzip master.zip
          cd simsopt-master
         ```
    3. If you are cloning from github
          ```bash
          git clone git@github.com:hiddenSymmetries/simsopt.git
          cd simsopt
          ```
    4. For editable install (if you are a developer, you don't want to repeatedly reinstall simsopt after changing the source code), use the `-e` flag. Otherwise you can omit the `-e` flag.
         ```bash
         pip install -e ".[MPI]"
         ```
    

