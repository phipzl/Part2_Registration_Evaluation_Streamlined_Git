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
export synthsegp='/bilbo/usr/local/freesurfer-7.4.1/bin/mri_synthseg'

# Install Minc-Tools or include all the paths so that the script knows rawtominc, mincmath, dcm2mnc etc.
. /opt/minc/minc-toolkit-config.sh

export PATH=/opt/minc/bin/:$PATH

# MATLAB Functions Folder
LocalMatDir=$(pwd)
if [ -d "${LocalMatDir}/Matlab_Functions" ]; then
	export MatlabFunctionsFolder="${LocalMatDir}/Matlab_Functions"
else
	export MatlabFunctionsFolder="/net/mri.meduniwien.ac.at/departments/radiology/mrsbrain/home/bstrasser/Sourcecode/Matlab_Functions"
fi

# Temporary Folder
tmp_trunk="/ceph/mri.meduniwien.ac.at/scratch/radiology/nobackup/tmp_MRSI_processing/Part2/tmp"
# tmp_trunk="$(pwd)/tmp"
export tmp_trunk

###prep nc1: /opt/minc/1.9.17/minc-toolkit-config.sh    export matlabp='/usr/local/MATLAB/R2019b/bin/matlab'
