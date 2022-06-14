#!/bin/bash

# GH 2019: 	a short function to compress 3D MRSI data slicewise. not very efficient but works.
# PL 20210701: 	update - utilize parallelization for moving and packing
#		also adding support for water_spectra


# Initialize
export data_compression_spectra=0
export data_compression_water_spectra=0
export out_flag=0

while getopts 's:w:o:?' OPTION
do
	case $OPTION in 
		s)	export data_compression_spectra=1
				export data_compression_spectra="$OPTARG"			
			;;
		w) 	export data_compression_water_spectra=1
				export data_compression_water_spectra="$OPTARG"
			;;
		o)	export out_flag=1
				out_dir="$OPTARG"
			;;
		?)	printf "\ndata_compression_v2.sh
Flags: 
-s	Turns on compression of metabolite spectra
-w	Turns on compression of water spectra
-o	Defines variable out_dir. 
	This is not needed in Part2, as Part2_EvaluateMRSI.sh has already run 'export out_dir'.
	When running as a standalone, consider using '-o \$PWD' or similar.
-?	Displays this short help.

Example usage: ./data_compression_v2.sh -s 1 -w 1 -o \$PWD\n"
			exit 2
			;;
	esac
done

[ $data_compression_spectra == 0 ] && [ $data_compression_water_spectra == 0 ] && echo "No flags set for data_compression_v2.sh! Not compressing anything." && exit 0


echo -e "\nCompressing data into diamonds (now in parallel :D). \n"
echo "Folder: "$out_dir
cd ${out_dir}
timerstart=`date +%s`


##################### Metabolite Spectra ##################### 

if [ $data_compression_spectra == 1 ]; then
	echo "Handling metabolite spectra..."
	while true; do 		# infinite while loops enables the use of break 
		[ ! -d ./spectra ] && echo "Can't find spectra/ in this directory - skipping..." && pwd && break # Quick check if folder exists
		
######## Moving spectra in subfolders based on slice 
		mkdir -p Compressed_Spectra	# Prepare folders
		for i in {01..39}		# Hardcoded to our resolution
		do
		   	printf "Slice $i: "
			spec_count=0		# Only process folders that actually contain spectra
			spec_count=$(find ./spectra/*z$i* -type f 2> /dev/null | wc -l) 
			if [[ "$spec_count" -ge "1" ]]; then
				mkdir -p spectra/$i
				printf "Moving %5d files...   " $spec_count		
				ls ./spectra/*z$i* | parallel mv {} ./spectra/$i
			#	mv $(find ./spectra -name '*z'$i'*') ./spectra/$i
			#	parallel -m mv $(find ./spectra -name '*z'$i'*') ./spectra/$i
			
			else
				printf "Not moving any files.   "	
			fi
						
			# For a cleaner log: check if i mod 3 == 0. If yes, print a linebreak
			[ $((${i#0} % 3)) == 0 ] && printf "\n"
			
			# echo -e "test $spec_count "
		done
		
######## Packing spectra 		
		echo -e "Commencing parallel \e[9mparking\e[0m packing of spectra..."
		# Packing in parallel. For safety, recreate folder spectra/ to
		# avoid catastrophic events that would happen if it was missing
		mkdir -p spectra && cd spectra	
		ls ./ | parallel -P 20 "tar cfz Spectra_Slice_{}.tar.gz {}/"		# this is where the magic happens
		# mv *.tar.gz ../Compressed_Spectra 					# moving serially (legacy)
		ls ./*.tar.gz | parallel mv {} ../Compressed_Spectra			# moving parallelly

		cd ${out_dir}
		rm -R ./spectra
		echo "Metabolite spectra are done."					# removing original directory
	break	# exit infinite loop now
	done	
fi
timerend1=`date +%s`

##################### Water Spectra ##################### 
# Same as above

if [ $data_compression_water_spectra == 1 ]; then
	echo "Let's get to the water spectra..."

	while true; do
		[ ! -d ./water_spectra ] && echo "Can't find water_spectra/ in this directory - skipping..." && pwd && break

		mkdir -p Compressed_Water_Spectra
		for i in {01..39}
		do
		   	printf "Slice $i: "
			spec_count=0
			spec_count=$(find ./water_spectra/*z$i* -type f 2> /dev/null | wc -l) 
			if [[ "$spec_count" -ge "1" ]]; then
				mkdir -p water_spectra/$i
				printf "Moving %5d files...   " $spec_count
				ls ./water_spectra/*z$i* | parallel mv {} ./water_spectra/$i
			else
				printf "Not moving any files.   "		
			fi
			
			# Chyeck if i mod 5 == 0
			[ $((${i#0} % 3)) == 0 ] && printf "\n"
		done
			
		echo -e "Packing water spectra..."

		mkdir -p water_spectra && cd water_spectra	# for safety 
		ls ./ | parallel -P 20 "tar cfz Water_Spectra_Slice_{}.tar.gz {}/" 
		ls ./*.tar.gz | parallel mv {} ../Compressed_Water_Spectra		 
		cd ${out_dir}
		rm -R ./water_spectra						

	break
	done
fi
timerend2=`date +%s`

echo "Diamonds generated! This process took around "$((((timerend1-timerstart))/60))" minutes for the metabolite spectra and "$((((timerend2-timerend1))/60))" minutes for the water spectra."


