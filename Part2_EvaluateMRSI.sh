#!/bin/bash
######################################################################################################################
###   28th January 2013 - change, whole script divided into two smaller parts, first is up to n.7 - postprocessing ###
###   ends up with LC model computation, second (evaluation_split.sh) continues with creation of metabolic maps    ###
######################################################################################################################  





# -1. Preparations
# In case you hit ctrl-c, kill all processes, also background processes.
trap "{ TerminateProgram; echo 'Kill all processes due to user request.' ; kill 0; }" SIGINT
TerminateProgram(){
	echo -e "\n\nKill whole process & Backup: "

	cd $calldir

	
	
	
	
	
	
	
	
	
	
	
	# Copy the logfile
	echo "Copy logfile to $out_dir/UsedSourcecode/logfile.log."
	if [ -d $out_dir/UsedSourcecode ]; then
		echo "Copying $logfile"
		echo "cp $logfile $out_dir/UsedSourcecode"
		echo "cp $logfile $out_dir"
		cp $logfile $out_dir/UsedSourcecode
		cp $logfile $out_dir
	fi


	echo "Stop tee."
	# close and restore backup; both stdout and stderr
	exec 1<&6 6<&-
	exec 2<&7 2<&-
	# Redirect stderr (2) into stdout (1)
	exec 2>&1
	sleep 1

	if [[ "$1" == "0" ]]; then			# DebugFlag = 0
		rmtmpdir="y"
	elif [[ "$1" == "1" ]]; then		# DebugFlag = 1
		rmtmpdir="n"
	else								# DebugFlag = undefined
		read -p "Remove $tmp_dir? [y][n]      " rmtmpdir
	fi
	if [[ "$rmtmpdir" == "y" ]] && [[ -n "$tmp_dir" ]]; then
		rm -R -f "$tmp_dir"
		if [[ ! "$local_folder" == "$out_dir" ]]; then
			rm -R -f $local_folder
		fi
		if [ -d "$tmp_dir" ]; then
			sleep 10
			rm -R -f "$tmp_dir"		# Try again if it didnt work
		fi
	fi
	echo "Stop now."
	echo -e "\n\n\n\t\tE N D\n\n\n"
}


# -1.1 Debug flag
DebugFlag=0

# -1.2 Change to directory of script
calldir=$(pwd)
cd "$( dirname "${BASH_SOURCE[0]}" )"


# -1.3 Create directories
tmp_trunk="tmp"
tmp_num=1
tmp_dir="/ceph/nchirurg.meduniwien.ac.at/scratch/tmp_MRSI_processing/Part2/${tmp_trunk}${tmp_num}"
while [ -d "$tmp_dir" ]; do
	let tmp_num=tmp_num+1
	tmp_dir="/ceph/nchirurg.meduniwien.ac.at/scratch/tmp_MRSI_processing/Part2/${tmp_trunk}${tmp_num}"	
done
export tmp_dir
mkdir $tmp_dir
chmod 775 $tmp_dir



# -1.4 Write the script output to a logfile
logfile=${tmp_dir}/logfile.log
echo -e "Run Script with parameters:\n$0 $*\n\n"
echo -e "Run Script with parameters:\n$0 $*" > $logfile

exec 6<&1
exec 7<&2

exec > >(tee -a $logfile)
exec 2> >(tee -a $logfile >&2)





echo -e "\n\n0.\t\tS T A R T"
date

# 1.5.
############# DEFINE ARGUMENTS/PARAMETER OPTIONS ####################


# FLAGS
# mandatory
export out_flag=0		   			#export so that every child process (like readcsi.sh), grandchild-process etc. can use this variable

# optional
export CRLB_treshold_flag=0
export FWHM_treshold_flag=0
export SNR_treshold_flag=0
export print_individual_spectra_flag=0
export compute_SNR_flag=0
export local_folder_flag=0
export spectra_stack_flag=0
export non_lin_reg_flag=0
export compute_reg_only_flag=0
export segmentation_flag=0 
export compute_seg_only_flag=0
export mask_using_CRLBs_flag=0
export T1_and_water_correction_flag=0
export convert_to_brainlab_flag=0		
export convert_to_neuronav_flag=0		
export convert_to_neuronav_filetype_flag=0 	# Unused..?
export T1w_flag=0
export dont_compress_spectra_flag=0
export export_flag=0
export B1_correction_flag=0

# INITIALIZING

while getopts 'o:a:B:b:C:d:e:f:k:l:n:q:r:s:T:t:w:x:?' OPTION   # DONT FORGET TO PUT GETOPS BACK IF SOME OF THE FLAGS ARE UNCOMMENTED
do
	case $OPTION in

#mandatory
	  o)	export out_flag=1
			export out_dir="$OPTARG"
			;;

#optional
	  a)	export compute_SNR_ControlFile_flag=1
			export compute_SNR_ControlFile="$OPTARG"
			;;
	  B)	export B1_correction_flag=1
			export B1_path="$OPTARG"
			;;
	  b)	export segmentation_flag=1
			;;
	  C)	export mask_using_CRLBs_flag=1
			;;
	  d)	export compute_SNR_flag=1
			export print_individual_spectra_flag="$OPTARG"
			;;
	  e)	export export_flag=1
	  		export dataconversion=$OPTARG
	  		;;
	  f)	export FWHM_treshold_flag=1
			export FWHM_treshold_value="$OPTARG"
			;;
	  k)	export spectra_stack_flag=1
	  		export spectra_stack_range="$OPTARG"
			;;
	  l)	export local_folder_flag=1
			export local_folder="$OPTARG"
			;;
	  n)	export SNR_treshold_flag=1
			export SNR_treshold_value="$OPTARG"
			;;
	  q)	export compute_seg_only_flag=1
			;;
	  r)	export non_lin_reg_flag=1
            		export non_lin_reg_type="$OPTARG"
			;;
	  s)	export CRLB_treshold_flag=1
			export CRLB_treshold_value="$OPTARG"
			;;
	  T)	export 	T1_and_water_correction_flag=1
			;;
	  t)	export T1w_flag=1
			export T1w_path="$OPTARG"
			;;
	  w)    export compute_reg_only_flag=1
			;;
	  x)	export dont_compress_spectra_flag=1
			;;
  		
	  ?)	printf "

Usage: %s

mandatory:
-o	[output directory]

optional: 
-d	[print_indiv..._flag]   If this option is set, the SNR gets computed by our own program. If the
				print_individual_spectra_flag=1 (by using option -d 1) all spectra for 
				computing the SNR are printed.
-b      [segmentation_matrix_size]
				If segmentation to GM, WM and CSF should be performed.

-s	[CRLB_treshold_value]	user can set the treshold value for CRLB in the metabolic maps
-n	[SNR_treshold_value]    if this option is set (user set the value of SNR threshold after the flag),
				SNR binary mask is computed either for LC model SNR or (if the -d flag is set) for
				custom SNR computation method and LCmodel            
-f	[FWHM_treshold_value]   if this option is set (user set the value of FWHM threshold after the flag),
				FWHM binary mask is computed from LCmodel results
-a [Control file] Compute SNR with home-brewed script.
-l [local_folder] Perform some of the file-heavy tasks in \$local_folder/tmpx (x=1,2,3,...) instead of on \$out_dir
                 directly. This is faster, and if \$out_dir is mounted via nfs4, writing directly to \$out_dir
                  can lead to timeouts and terrible zombie processes. 
-k	[spectra_stack_range]	if this option is set, the .Coord files from LCmodel are used to create stacks of spectra
				to visualize the fit in corresponding voxels (results stored in form of .eps)
      				user can set the starting point of range for stack of spectra for display purposes (in ppm)
				user can set the ending point of range for stack of spectra for display purposes (in ppm)
				Options: \"['fullrange']\", \"[ppm_start; ppm_end]\"
-r	[non_lin_reg_type]	if this option is set, the non-linear registration is computed using minctools, Options: -r \"MNI305\", \"MNI152\"
-w	[compute_reg_only_flag] If this option is set, only the non-linear registration is computed. 
-q	[compute_seg_only_flag] If this option is set, only the segmentation is computed.
-C	[mask_using_CRLBs_flag]
-t	[T1 images] 		Format: DICOM. Folder of 3d T1-weighted acquisition containing DICOM files. needed for DICOM conversion here
-x	[dont_compress_spectra_flag] Previously always on, now choose to NOT compress data using this flag.
-T	[T1_and_water_correction_flag] For T1 correction based on presets and WREF correction based on WREF scan in Part 1 - needs segmentation, crlb masks. Also estimates metabolite concentrations!
-B	[B1_path]		If this option is set, B1 correction is performed. Must be set in Part1 too. 	
-e	[export/data conv.]	Requires double-digit argument that specifies whether brainlab conversion and neuronav conversion are run. First digit: Convert to niftis for Brainlab - yes or no? Second digit: Convert to neuronav DICOMS - yes (2D), yes (3D), or no. Valid arguments are thus 00 02 03 10 12 13. Default is 00.  Prerequisites: Brainlab conversion requires -t flag, NeuroNav conversion requires -C flag.

" $(basename $0) >&2

			exit 2
			;;
	esac
done


shift $(($OPTIND - 1))


if [[ -z $print_individual_spectra_flag ]]; then
	print_individual_spectra_flag=0
fi
if [[ $CRLB_treshold_flag -eq 0 ]]; then
	export CRLB_treshold_flag=1
	export CRLB_treshold_value=20
fi


if [[ $local_folder_flag -eq 0 ]]; then
	export local_folder=$out_dir
else
	loc_trunk="local"
	loc_num=1
	loc_dir="${local_folder}/${loc_trunk}${loc_num}"
	while [ -d "$loc_dir" ]; do
		let loc_num=loc_num+1
		loc_dir="${local_folder}/${loc_trunk}${loc_num}"	
	done
	local_folder=$loc_dir
	export local_folder
	mkdir $local_folder
	chmod 775 $local_folder
fi

# Set Part2 Directory
curdir=$(pwd)
echo $curdir

# 1. Install Paths etc.
echo -e "\n\n1. Install Program\n\n" 
 . ./InstallProgramPaths.sh
echo $local_folder

# Create directories
#if [ ! -d $out_dir ]; then
#	mkdir -p ${out_dir}
#fi
mkdir -p ${out_dir}/maps/Orig
mkdir -p ${out_dir}/maps/QualityAndOutlier_Clip
mkdir -p ${out_dir}/maps/Outlier_Clip
mkdir -p ${out_dir}/maps/Ratio
mkdir -p ${out_dir}/maps/Extra


#############################################################################################################################
## Run non-linear registration only
#if [[ $compute_reg_only_flag -eq 1 ]]; then
#	echo -e "\n\n0. PERFORM NON LINEAR REGISTRATION TO $non_lin_reg_type ATLAS\n\n"
#	./coregistration.sh
#	exit 0
#fi

#############################################################################################################################

## Run Tissue segmentation only
#if [[ $compute_seg_only_flag -eq 1 ]]; then
#	echo -e "\n\n2. READ CSI PARAMETERS AND I/O FOLDERS\n\n"
#	./write_parameter2.sh

#	echo -e "\n\n4. CREATE TISSUE CONTRIBUTION IMAGES OUT OF T1 IMAGE \n\n"
#	./Bash_Functions/Segmentation/segmentation.sh

#	${matlabp} -r "tmp_dir = '${tmp_dir}'; addpath(genpath('${MatlabFunctionsFolder}'))" -nodisplay < Matlab_Functions/ImageAnalysis/segmentation_simple.m
#	./raw2mnc_seg.sh

#	############ WRITE THE SOURCECODE THAT WAS USED TO OUT-DIR ############
#	echo -e "\n\n7. WRITE THE USED SOURCECODE TO out-dir.\n\n"

#	# Copy Program where this program lies in
#	curdir=$(pwd)
#	curdir_folder=${curdir##*/}
#	mkdir -p "$local_folder/UsedSourcecode/$curdir_folder"
#	rsync -a --skip-compress="*" $curdir/* $local_folder/UsedSourcecode/$curdir_folder --exclude .git --exclude ${tmp_dir}
#	#rm -R $out_dir/UsedSourcecode/$curdir_folder/${tmp_dir}

#	# Copy Matlab Functions
#	rsync -a --skip-compress="*" $MatlabFunctionsFolder $local_folder/UsedSourcecode --exclude .git


#	## Copy the Run-files one level above the program
#	#abovecurdir=${curdir%/*}	# Delete the thing that follows the last /
#	#cp $abovecurdir/Run*.sh $out_dir/UsedSourcecode

#	# Copy the logfile
#	cp $logfile $local_folder/UsedSourcecode

#	# Copy the Parameter2.m file
#	cp ${tmp_dir}/Parameter2.m $local_folder/UsedSourcecode/Parameter2.m
#	# Remove all backup-files
#	find $local_folder/UsedSourcecode -name \*.*~ -type f -delete
#	# Zip the folder
#	if [ -e $out_dir/UsedSourcecode_Part2.zip ]; then
#		rm $out_dir/UsedSourcecode_Part2.zip
#	fi
#	cd $local_folder/UsedSourcecode
#	zip -q -r $local_folder/UsedSourcecode_Part2.zip ./
#	# Go back to the original folder
#	cd $curdir
#	# Delete the unzipped stuff
#	rm -R -f $local_folder/UsedSourcecode
#	if [[ ! "$local_folder" == "$out_dir" ]]; then
#		cp $local_folder/UsedSourcecode_Part2.zip $out_dir/UsedSourcecode_Part2.zip
#	fi

#	echo -e "\n\n12. REMOVE Seg_temp FOLDER.\n\n"
#	
#	rm -R -f ${out_dir}/maps/Seg_temp
#		exit 0
#fi


#1.
############ Uncompress CoordFiles and Spectral Files ##############
if ! [[ $compute_reg_only_flag -eq 1 || $compute_seg_only_flag -eq 1 ]]; then   # Run only if the whole script is run
	echo -e "\n\nUncompress the coord files\n"
		if [ ! -d "${local_folder}/spectra/CoordFiles" ]; then
			if [ -e "${out_dir}/CoordFiles.tar.gz" ]; then
				printf "\nUncompress Coordfiles ... "
				mkdir -p $local_folder/spectra
				tar xfz ${out_dir}/CoordFiles.tar.gz -C ${local_folder}/spectra
				wait
				printf "finished."
			fi
		fi
		if [ -d "${out_dir}/spectra/CoordFiles" ]; then
			if [[ ! "$local_folder" == "$out_dir" ]]; then
				mkdir -p $local_folder/spectra
				cp -R ${out_dir}/spectra/CoordFiles $local_folder/spectra/CoordFiles
			fi
		fi

	#if [ -d "${out_dir}/water_spectra" ]; then
	#echo -e "\n\ Uncompress the water spectra coord files\n\n"
	#fi
	
	
# Uncompress spectral files
	echo -e "\nChecking for Compressed_Spectra and Compressed_Water_Spectra and setting the appropriate flags." # "\nCurrent directory is:\n$PWD"
	if [ -d "${out_dir}/Compressed_Spectra" ]; then	foundCMS=1; else foundCMS=0; fi			# CMS...compressed metabolite spectra
	if [ -d "${out_dir}/Compressed_Water_Spectra" ]; then foundCWS=1; else foundCWS=0; fi		# CWS...compressed metabolite spectra
	./Bash_Functions/DataCompression/data_decompression.sh -s $foundCMS -w $foundCWS -o $out_dir	
	echo ""
fi

#2.
############ READ CSI PARAMETERS AND I/O FOLDERS INTO PARAMETER FILE FOR MATLAB ############
echo -e "\n\n2. READ CSI PARAMETERS AND I/O FOLDERS\n\n"
./write_parameter2.sh


#7.
############ CREATE TISSUE CONTRIBUTION IMAGES OUT OF T1 IMAGE ############
if [[ $segmentation_flag -eq 1 ]]; then
	echo -e "\n\n3. CREATE TISSUE CONTRIBUTION IMAGES OUT OF T1 IMAGE \n\n"					#### WAS SECTION 7 UNTIL 2021-10-18
	mkdir -p ${out_dir}/maps/Segmentation ${out_dir}/maps/Seg_temp ${out_dir}/maps/Seg_temp/Nifti

	./Bash_Functions/Segmentation/segmentation.sh
	./Bash_Functions/Segmentation/synthseg.sh 			# Using SynthSeg from FreeSurfer 7.4.1

	${matlabp} -r "tmp_dir = '${tmp_dir}'; addpath(genpath('${MatlabFunctionsFolder}'))" -nodisplay < Matlab_Functions/ImageAnalysis/segmentation_simple.m
	echo -e "\n\n4. DEBUG -convert templates \n\n"
	./raw2mnc_seg.sh
	echo -e "\n\n4. DEBUG -end of convert templates \n\n"
fi

#read -p "Stop before extract_met_maps"

date
#3.
############ READ LCMODEL RESULTS AND STORE THEM INTO *.raw FILES ############
if ! [[ $compute_reg_only_flag -eq 1 || $compute_seg_only_flag -eq 1 ]]; then   # Run only if the whole script is run
	echo -e "\n\n4. READ LCMODEL RESULTS AND STORE THEM INTO *.raw!\n\n"
	if [ -d "${out_dir}/water_spectra" ]; then
		echo -e "\n\n Read LCModel water results and store them into RAW\n\n"
		${matlabp} -r "tmp_dir = '${tmp_dir}'; addpath(genpath('${MatlabFunctionsFolder}'))" -nodisplay < extract_met_maps.m
	fi
	${matlabp} -r "tmp_dir = '${tmp_dir}'; addpath(genpath('${MatlabFunctionsFolder}'))" -nodisplay < extract_met_maps.m
fi

##4.

date
#5.
############ READ *.coord FILES and create "stacks of spectra" for each slice ############
if ! [[ $compute_reg_only_flag -eq 1 || $compute_seg_only_flag -eq 1 ]]; then   # Run only if the whole script is run
	if [[ $spectra_stack_flag -eq 1 ]]; then
		echo -e "\n\n8. READ *.coord FILES AND DISPLAY STACK OF SPECTRA IN *.eps!\n\n"
		mkdir -p ${out_dir}/figures
		${matlabp} -r "tmp_dir = '${tmp_dir}'; addpath(genpath('${MatlabFunctionsFolder}'))" -nodisplay < extract_spectra.m
	fi
fi

date
#6.
############ CONVERT METABOLIC MAPS FROM *.raw TO *.mnc ############
if ! [[ $compute_reg_only_flag -eq 1 || $compute_seg_only_flag -eq 1 ]]; then   # Run only if the whole script is run
	echo -e "\n\n6. CONVERT METABOLIC MAPS TO MINC FILES!\n\n"
	./raw2mnc.sh
fi


#7. TODO N3 not working
############ PERFORM N3 INTENSITY CORRECTION OF MAGNITUDE.MNC ############
#if [[ $non_lin_reg_flag -eq 1 ]]; then
#	echo -e "\n\n9. PERFORM N3 INTENSITY CORRECTION OF MAGNITUDE.MNC\n\n"
#	
#fi

#8.
############ PERFORM NON LINEAR REGISTRATION TO 305 MNI BRAIN ############
if [[ $non_lin_reg_flag -eq 1 ]]; then
	echo -e "\n\n8. PERFORM NON LINEAR REGISTRATION TO $non_lin_reg_type ATLAS\n\n"
	./Bash_Functions/Coreg/coregistration.sh
fi

#9.
############ PERFORM ADDITIONAL MASKING OF METABOLIC MAPS BASED ON SNR/FWHM AND (FROM NAA/CR) CRLBs ############ (FROM METABOLITES)
if [[ $mask_using_CRLBs_flag -eq 1 ]]; then
	echo -e "\n\n9.A Generate masked mnc files.\n\n"
	./Bash_Functions/Masking/Met_Map_Masking.sh -o $out_dir 	# defaults to "-s 2.5 -f 0.15 -c 40"
fi

#10.
############ NIFTI CONVERSION AND EXPORT FOR NEURONAVIGATION ############

date
if [[ $T1_and_water_correction_flag -eq 1 ]]; then

	if [[ $mask_using_CRLBs_flag -eq 1 ]]; then
		echo -e "\n\n9. T1 correction, B1 correction and water referencing. \n\n"
		./Bash_Functions/WREF/GH_T1_WREF_weighting_v2.sh
	else
		echo -e "\n\n9.Please set -C 1 to enable T1/B1 and water reference corrections! Do not forget to enable the segmentation flag too!\n\n"
	fi

fi

#### Exports and conversions
case $dataconversion in 
	00)	export convert_to_brainlab_flag=0
		export convert_to_neuronav_flag=0
		;;	
	02)	export convert_to_brainlab_flag=0
		export convert_to_neuronav_flag=1
		export convert_to_neuronav_value=2
		;;
	03)	export convert_to_brainlab_flag=0
		export convert_to_neuronav_flag=1
		export convert_to_neuronav_value=3
		;;
	10)	export convert_to_brainlab_flag=1
		export convert_to_neuronav_flag=0
		;;
	12)	export convert_to_brainlab_flag=1
		export convert_to_neuronav_flag=1
		export convert_to_neuronav_value=2
		;;
	13)	export convert_to_brainlab_flag=1
		export convert_to_neuronav_flag=1
		export convert_to_neuronav_value=3
		;;
	14)	export convert_to_brainlab_flag=1
		export convert_to_neuronav_flag=1
		export convert_to_neuronav_value=4
		;;
	*) 	echo "WARNING: Unknown parameter for export_flag. Using default values (convert_to_brainlab_flag=0, convert_to_neuronav_flag=0)."
	
esac 

date
#### Neuronav conversion (requires the mask_using_CRLBs_flag)
if [[ $convert_to_neuronav_flag -eq 1 ]]; then
	echo -e "\n\n9.1 This is a NIFTI Conversion. Have a nice day! \n\n"
	if [[ $convert_to_neuronav_value -eq 2 ]]; then
		echo -e "Prepare files for neuronav transfer. 2D MODE! \n\n"
		./Bash_Functions/DataExport/GH_convMRSI_to_MRI_neuronavigation_v5_2D.sh
	elif [[ $convert_to_neuronav_value -eq 3 ]]; then
		echo -e "Prepare files for neuronav transfer. 3D MODE! \n\n"
		./Bash_Functions/DataExport/GH_convMRSI_to_MRI_neuronavigation_v8_3D.sh
	elif [[ $convert_to_neuronav_value -eq 4 ]]; then
		echo -e "Prepare files for neuronav transfer. 3D MODE! \n\n"
		./Bash_Functions/DataExport/GH_convMRSI_to_MRI_neuronavigation_v10_3D_includingCEs.sh
	fi
fi


# read -p "NeuroNav conversion should be done... Please check!" 

date
### Brainlab conversion
if [[ $convert_to_brainlab_flag -eq 1 ]]; then
	echo -e "\n\n9.2 Generate DICOMS for Brainlab from NIFTIs.\n\n"
	if [[ $T1w_flag -eq 1 ]]; then                  # Skip this script if the T1w_flag is not set to 1
	        echo "Starting DICOM Brainlab conversion (T1w_flag=$T1w_flag)."
		./Bash_Functions/DataExport/GH_convert_MRSI_to_Brainlab.sh
		#read -p "Brainlab conversion should be done... Please check!"
	else
        	echo "Skipping Brainlab conversion because T1w_flag=$T1w_flag."
	fi
fi

#11. 
############ Compress the SNR_Computations/failed and /succeeded folders ############
if [[ $compute_SNR_flag -eq 1 ]]; then
	echo -e "\n\n11. COMPRESS the SNR computation output.\n\n"
	# jump to the folder
	cd $out_dir/SNR_Computations
	# Compress it
	tar cfz ./failed_n_succeeded.tar.gz failed succeeded
	# remove the uncompressed stuff 
	rm -R ./failed ./succeeded
	# jump back to original folder
	cd $curdir
else
	echo -e "\n\n11. COMPRESS the SNR computation output: SKIPPED.\n\n"
fi





#12.
############ Compress the CoordFiles ############
if [ -d "${local_folder}/spectra/CoordFiles" ]; then
	echo -e "\n\n12. COMPRESS THE CoordFiles.\n\n"
	# jump to the folder
	cd $local_folder/spectra
	# Compress it
	tar cfz ${local_folder}/CoordFiles.tar.gz CoordFiles
	# remove the uncompressed stuff 
	rm -R ./CoordFiles
	if [[ ! "$local_folder" == "$out_dir" ]]; then
		cp $local_folder/CoordFiles.tar.gz $out_dir/CoordFiles.tar.gz	
	fi
	# jump back to original folder
	cd $curdir
else
	echo -e "\n\n12. COMPRESS the CoordFiles: SKIPPED.\n\n"
fi

#13.
############ Remove Seg_temp ############
echo -e "\n\n13. REMOVE Seg_temp FOLDER.\n\n"
rm -R -f ${out_dir}/maps/Seg_temp
cd $curdir

#14. Compress the Spectra Folders
if [ $dont_compress_spectra_flag -eq 0 ]; then
	echo -e "\n\n14. COMPRESS folders spectra/ and water_spectra/ using data_compression.sh (running in the background).\n\n"
	$curdir/Bash_Functions/DataCompression/data_compression.sh -s 1 -w 1 -o $out_dir && echo "Compression of spectra completed." &  # v3 -> no output, ampersand -> runs in background
else
	echo -e "\n\n14. COMPRESS folders spectra/ and water_spectra/: SKIPPED.\n\n"		
fi

#14.
############ WRITE THE SOURCECODE THAT WAS USED TO OUT-DIR ############
echo -e "\n\n10. WRITE THE USED SOURCECODE TO out-dir.\n\n"

# Copy the logfile
echo "Copy logfile from $logfile to $local_folder"
cp $logfile $local_folder/logfile_part2.log
cp $logfile $out_path/UsedSourcecode/logfile.log

# Copy Program where this program lies in
curdir_folder=${curdir##*/}
mkdir -p "$local_folder/UsedSourcecode/$curdir_folder"
rsync -a --skip-compress="*" $curdir/* $local_folder/UsedSourcecode/$curdir_folder --exclude .git --exclude ${tmp_dir}
rm -R ${tmp_dir}

# Copy Matlab Functions
MatlabFolderFound=$(find $local_folder/UsedSourcecode -maxdepth 2 -type d -name 'Matlab_Functions' | grep -c Matlab_Functions)
if [[ $MatlabFolderFound -eq 0 ]]; then
	rsync -a --skip-compress="*" $MatlabFunctionsFolder $local_folder/UsedSourcecode --exclude .git
fi

## Copy the Run-files one level above the program
#abovecurdir=${curdir%/*}	# Delete the thing that follows the last /
#cp $abovecurdir/Run*.sh $out_dir/UsedSourcecode

# Copy the Parameter2.m file
cp ${tmp_dir}/Parameter2.m $local_folder/UsedSourcecode/Parameter2.m
# Remove all backup-files
find $local_folder/UsedSourcecode -name \*.*~ -type f -delete 2> /dev/null
find $local_folder/UsedSourcecode -name \*.git -type d -exec rm -r {} \; 2> /dev/null
# Compress the folder
if [ -e $out_dir/UsedSourcecode_Part2.tar.gz ]; then
	rm $out_dir/UsedSourcecode_Part2.tar.gz
fi
cd $local_folder

tar cfz $local_folder/UsedSourcecode_Part2.tar.gz UsedSourcecode
# Go back to the original folder
cd $curdir
# Delete the uncompressed stuff
rm -R -f $local_folder/UsedSourcecode
if [[ ! "$local_folder" == "$out_dir" ]]; then
	cp $local_folder/UsedSourcecode_Part2.tar.gz $out_dir/UsedSourcecode_Part2.tar.gz
fi



date

TerminateProgram $DebugFlag

