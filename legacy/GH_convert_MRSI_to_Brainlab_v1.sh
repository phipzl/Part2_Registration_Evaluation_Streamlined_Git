#!/bin/bash

##todo: -run in the cript -parse all niftis


		####Converts nii files o dicoms for the BRAINLAB system.


echo "DICOM conversion started"

cd ${out_dir}/maps/

rm -R -f ./Export_Brainlab
mkdir Export_Brainlab

echo "Search reference DICOM"

dicomdir=$T1w_path
DICOM_reference=$(ls $dicomdir/*.IMA| head -1)

#echo "DICOM: $T1w_path $dicomdir $DICOM_reference "

echo "Activating conda/Karawun!"

##karawun start

source activate KarawunEnv2

##MAPS is source directory aka the nifti export
MAPS=${out_dir}/maps/Export_Neuronav/

	for f in $MAPS/*.nii.gz; do					
			echo "NII2DICOM $f !"
		importTractography -n $f -o ./Export_Brainlab/ -d $DICOM_reference -t $f		
	done



source deactivate KarawunEnv2

##karawun end

rm -d ./Export_Brainlab/*.nii

echo "DICOM conversion successful. Would you kindly export them to the Brainlab?"
