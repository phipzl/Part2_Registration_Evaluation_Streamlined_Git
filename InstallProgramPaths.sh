##### In this file aliases and paths can be stored so that the program knows all commands.

##### The following programs are necessary:
##### -- Minc
##### -- MATLAB
##### -- tar 						(Any version should work)
##### -- gzip						(Any version should work)
##### -- gunzip						(Any version should work)




# aliases

# MATLAB 
export matlabp='/bilbo/usr/local/matlab2017b/bin/matlab'

# Install Minc-Tools or include all the paths so that the script knows rawtominc, mincmath, dcm2mnc etc.
 . /opt/minc/minc-toolkit-config.sh

export PATH=/opt/minc/bin/:/bilbo/usr/local/freesurfer-7.4.1/bin/mri_synthseg:$PATH #CHECK use this to add these tools to keep the rest system independent

# MATLAB Functions Folder
LocalMatDir=`pwd`
if [ -d $LocalMatDir/Matlab_Functions ]; then
	export MatlabFunctionsFolder="$LocalMatDir/Matlab_Functions"
else
	export MatlabFunctionsFolder="/net/mri.meduniwien.ac.at/departments/radiology/mrsbrain/home/bstrasser/Sourcecode/Matlab_Functions"
fi




###prep nc1: /opt/minc/1.9.17/minc-toolkit-config.sh    export matlabp='/usr/local/MATLAB/R2019b/bin/matlab'
