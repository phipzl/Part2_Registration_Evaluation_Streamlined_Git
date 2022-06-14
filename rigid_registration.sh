#!/bin/bash

# 0.
############# DEFINE ARGUMENTS/PARAMETER OPTIONS ####################

# FLAGS
# mandatory
export target_flag=0 			   #export so that every child process (like readcsi.sh), grandchild-process etc. can use this variable

while getopts 't:m:n' OPTION
do
	case $OPTION in

#mandatory
	  t)		export tpath_flag=1
			export tpath_file="$OPTARG"
			;;
          m)		export target_flag=1
			export target_file="$OPTARG"
			;;
          n)		export n3_flag=1
			;;

	  ?)		printf "

Usage: %s

mandatory:
-t	[path to the target file]			
-m      [target file]                         

" $(basename $0) >&2

			exit 2
			;;
	esac
done

#1. CREATE OUTPUT FOLDER
echo -e "\n\n1. CREATE OUTPUT FOLDER \n\n" 

mkdir -p $in_dir/Transform_files
out_dir=$in_dir/Transform_files

#2. COMPUTE AND APPLY INTENSITY CORRECTION FOR MAGNITUDE.MNC USING N3 PROGRAM
echo -e "\n\n2. B0 INTENSITY NON-UNIFORMITY CORRECTION  \n\n" 


if [[ n3_flag -eq 1 ]]; then
	echo -e "\n\n2. COMPUTING INTENSITY CORRECTION\n\n" 

for fil in "`find $in_dir -iname "magnitude.mnc" -print`";
do
    for z in $fil; do 
    echo "$(dirname $z)";
    nu_correct -clobber $z $(dirname $z)/magnitude_corrected.mnc;
    done
done
else
	echo -e "\n\n2. THE INTENSITY CORRECTION WAS NOT APPLIED\n\n" 
fi

#3. COMPUTE RIGID REGISTRATION USING MINCRESAMPLE AND APPLY IT TO ALL .mnc FILES
echo -e "\n\n3. COMPUTE RIGID REGISTRATION \n\n" 

i=0
for filename in "`find $in_dir -iname "magnitude*.mnc" ! -path "$(dirname $tpath_file)/*" -print`";
do
    for x in $filename; do 
    let i=i+1
    echo "computing registration number ${i}"; 
    echo "$(dirname $x)";
    echo "$(dirname $tpath_file)";
    minctracc -clobber -lsq6 $x $tpath_file $out_dir/transform${i}.xfm;

        for mincfile in "`find "$(dirname $x)" -iname "*.mnc" -print`"; do
            for y in $mincfile; do

                mincresample -clobber -like $y $y -transformation $out_dir/transform${i}.xfm $(dirname $y)/registered_$(basename $y .mnc).mnc; 
            done    
    done
#DEBUG MODE
#mincresample -clobber -like $tpath_file $x -transformation $out_dir/transform${i}.xfm $out_dir/resampled${i}.mnc;

    done
done

