#!/bin/bash
##### In this file aliases and paths can be stored so that the program knows all commands.

##### The following programs are necessary:
##### -- Minc
##### -- MATLAB
##### -- tar 						(Any version should work)
##### -- gzip						(Any version should work)
##### -- gunzip						(Any version should work)

# Executable Paths
export matlabp='/bilbo/usr/local/matlab2017b/bin/matlab'
# export synthsegp'' # deactivate synthseg
export synthsegp='/bilbo/usr/local/freesurfer-7.4.1/bin/mri_synthseg' # optional

# Install Minc-Tools or include all the paths so that the script knows rawtominc, mincmath, dcm2mnc etc.
. /opt/minc/minc-toolkit-config.sh

export PATH=/opt/minc/bin/:$PATH
export rawtomincp='rawtominc'
export minctorawp='minctoraw'

# MATLAB Functions Folder
LocalMatDir=$(dirname "${BASH_SOURCE[0]}")
if [ -d "${LocalMatDir}/Matlab_Functions" ]; then
	export MatlabFunctionsFolder="${LocalMatDir}/Matlab_Functions"
else
	export MatlabFunctionsFolder="/net/mri.meduniwien.ac.at/departments/radiology/mrsbrain/home/bstrasser/Sourcecode/Matlab_Functions"
fi

# MNI Atlas Folder (holds MNI_average_brain_305 and mni_icbm152_nlin_sym_09a)
export MNI_ATLAS_DIR="${MNI_ATLAS_DIR:-/net/mri.meduniwien.ac.at/departments/radiology/mrsbrain/lab}"

# Temporary Folder
tmp_folder="/ceph/mri.meduniwien.ac.at/scratch/radiology/nobackup/tmp_MRSI_processing/Part2"
# tmp_folder=$(pwd)
export tmp_folder

# MATLAB Runtime (runs compiled MATLAB code without license)
LD_LIBRARY_PATH=${LD_LIBRARY_PATH}:/opt/MATLAB_Runtime_R2021b/v911/runtime/glnxa64:/opt/MATLAB_Runtime_R2021b/v911/bin/glnxa64:/opt/MATLAB_Runtime_R2021b/v911/sys/os/glnxa64:/opt/MATLAB_Runtime_R2021b/v911/sys/opengl/lib/glnxa64
export MatlabCompiledFunctions="Matlab_Compiled"
