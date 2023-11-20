#!/bin/bash
# Run this script on MRF!


corecount=32

echo -e "\nRunning SynthSeg on magnitude.mnc..."

# Convert magnitude to nifti
/opt/minc/bin/mnc2nii -quiet ${out_dir}/maps/magnitude.mnc ${out_dir}/maps/Segmentation/magnitude.nii 

# Run synthseg 
/bilbo/usr/local/freesurfer-7.4.1/bin/mri_synthseg \
--i ${out_dir}/maps/Segmentation/magnitude.nii \
--o ${out_dir}/maps/Segmentation/ \
--vol ${out_dir}/maps/Segmentation/ss_volumes.csv \
--qc ${out_dir}/maps/Segmentation/ss_qc.csv \
--cpu --threads $corecount

# Clean up
rm ${out_dir}/maps/Segmentation/magnitude.nii
mv ${out_dir}/maps/Segmentation/magnitude_synthseg.nii Segmentation/ss_segmentation_fromT1.nii

echo -e "SynthSeg (MP2RAGE) done.\n"

if [ -e "${out_dir}/maps/flair.mnc" ]; then
	echo -e "\nRunning SynthSeg on flair.mnc..."
    # Proceed with your script logic here
else
    echo -e "\nNo flair.mnc found. Proceeding without SynthSeg for FLAIR.\n"
    # Exit the script without error
    exit 0
fi

# Convert flair to nifti
/opt/minc/bin/mnc2nii -quiet ${out_dir}/maps/flair.mnc ${out_dir}/maps/Segmentation/flair.nii 

# Run synthseg 
/bilbo/usr/local/freesurfer-7.4.1/bin/mri_synthseg \
--i ${out_dir}/maps/Segmentation/flair.nii \
--o ${out_dir}/maps/Segmentation/ \
--vol ${out_dir}/maps/Segmentation/ss_volumes_flair.csv \
--qc ${out_dir}/maps/Segmentation/ss_qc_flair.csv \
--cpu --threads $corecount

# Clean up
rm ${out_dir}/maps/Segmentation/flair.nii
mv ${out_dir}/maps/Segmentation/flair_synthseg.nii Segmentation/ss_segmentation_fromFLAIR.nii


echo -e "SynthSeg (FLAIR) done.\n"


# echo -e "\nTo view outputs of SynthSeg, run:\ncolumn -s, -t < Segmentation/ss_qc.csv | less -#2 -N -S\nor\ncolumn -s, -t < Segmentation/ss_volumes.csv | less -#2 -N -S\n\n"

# Show csv files:
#column -s, -t < Segmentation/ss_qc.csv | less -#2 -N -S
#column -s, -t < Segmentation/ss_volumes.csv | less -#2 -N -S
