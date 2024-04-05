##### In this file aliases and paths can be stored so that the program knows all commands.

##### The following programs are necessary:
##### -- Minc
##### -- MATLAB
##### -- tar 						(Any version should work)
##### -- gzip						(Any version should work)
##### -- gunzip						(Any version should work)




# aliases

# MATLAB 
export matlabp='/usr/local/bin/matlab'

# Install Minc-Tools or include all the paths so that the script knows rawtominc, mincmath, dcm2mnc etc.
 . /opt/minc/1.9.17/minc-toolkit-config.sh

# MATLAB Functions Folder
LocalMatDir=`pwd`
if [ -d $LocalMatDir/Matlab_Functions ]; then
	export MatlabFunctionsFolder="$LocalMatDir/Matlab_Functions"
else
	export MatlabFunctionsFolder="/net/mri.meduniwien.ac.at/departments/radiology/mrsbrain/home/bstrasser/Sourcecode/Matlab_Functions"
fi


export rawtomincp="/opt/minc/1.9.17/bin/rawtominc"
export minctorawp="/opt/minc/1.9.17/bin/minctoraw"


###prep nc1: /opt/minc/1.9.17/minc-toolkit-config.sh    export matlabp='/usr/local/MATLAB/R2019b/bin/matlab'
