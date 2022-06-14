#!/bin/bash

##todo: -run in the cript -parse all niftis


		####Converts nii files o dicoms for the BRAINLAB system.


echo "DICOM conversion started"

#cd ${out_dir}/maps/

cd /ceph/mri.meduniwien.ac.at/departments/radiology/mrsbrain/lab/Process_Results/Epilepsy_Patients/Epilepsy_Patient_007_2020-10-16/maps/

rm -R -f ./Export_Brainlab
mkdir Export_Brainlab

echo "Search reference DICOM"

#dicomdir="/ceph/mri.meduniwien.ac.at/departments/radiology/mrsbrain/lab/Measurement_Data/Patients/Tumor_Patient_098/UNI"
dicomdir="/ceph/mri.meduniwien.ac.at/departments/radiology/mrsbrain/lab/Measurement_Data/Epilepsy_Patients/Epilepsy_Patient_007/UNI"

DICOM_reference=$(ls $dicomdir/*.IMA| head -1)

echo "Activating conda/Karawun!"

##karawun start

source activate KarawunEnv2

#MAPS=${out_dir}/maps/Export_Brainlab/*
MAPS="/ceph/mri.meduniwien.ac.at/departments/radiology/mrsbrain/lab/Process_Results/Epilepsy_Patients/Epilepsy_Patient_007_2020-10-16/maps/Export_Neuronav"




#		##old
#	for f in $MAPS/*.nii.gz; do					
#			echo "NII2DICOM $f !"
#		importTractography -n $f -o ./Export_Brainlab/ -d $DICOM_reference -t $f		
#	done

###newer version:
importTractography -n ${MAPS}/*.nii.gz -o ./Export_Brainlab/ -d $DICOM_reference




source deactivate KarawunEnv2

##karawun end

#rm -d ./Export_Brainlab/*.nii

echo "DICOM conversion successful. Would you kindly export them to the Brainlab?"
