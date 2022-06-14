#!/bin/bash

##GH 2019: a short function to compress 3D MRSI data slicewise. not very efficient but works.

echo -e "\n Compressing data into diamonds...  \n"

cd ${out_dir}
mkdir Compressed_Spectra

#!/bin/bash
for i in {1..9}
do
   	echo -e "Slice $i...  "
	mkdir spectra/Spectra_Slice_0$i
	cp -p $(find ./spectra -name '*z0'$i'*') ./spectra/Spectra_Slice_0$i
	spec_count=$(find ./spectra/Spectra_Slice_0$i -type f | wc -l)
	if [[ "$spec_count" -ge "1" ]]; then
	tar cfz ./Compressed_Spectra/Spectra_Slice_0$i.tar.gz spectra/Spectra_Slice_0$i
	fi
	rm -R ./spectra/Spectra_Slice_0$i
	echo -e "test $spec_count "
done


###and separately for the double digit slices.
for i in {10..50}
do
   	echo -e "Slice $i...  "
	mkdir spectra/Spectra_Slice_$i
	cp -p $(find ./spectra -name '*z'$i'*') ./spectra/Spectra_Slice_$i
	spec_count=$(find ./spectra/Spectra_Slice_$i -type f | wc -l)
	if [[ "$spec_count" -ge "1" ]]; then
	tar cfz ./Compressed_Spectra/Spectra_Slice_$i.tar.gz spectra/Spectra_Slice_$i
	fi
	rm -R ./spectra/Spectra_Slice_$i
	echo -e "test $spec_count "
done

rm -R ./spectra



#if [ "$(ls -1 ./spectra/Spectra_Slice_0$i | wc -l)" -gt 0 ]

######dump######
###single archive version
#tar -cfz ./Compressed_Spectra/spectra.tar.gz ./spectra
#rm -R ./spectra



###slice-wise-version

##SWI_lgT_01_x15_y20_z01.ps SWI_lgT_01_x15_y20_z01.table


#cp -p $(find . -name '*z03*') copy


# Main operation mode:

#  -A, --catenate, --concatenate   append tar files to an archive
#  -c, --create               create a new archive
#  -r, --append               append files to the end of an archive



##!/bin/bash
#for i in 2
#do
#	echo -e " Slice $i...  "
#	mkdir spectra/Spectra_Slice_0$i
#done




#for i in 2
#	do
#		echo -e "\n Slice $i  \n"
#		mkdir spectra/Spectra_Slice_0$i
#		#cp -p $(find . -name '*z02*') copy
#	done
