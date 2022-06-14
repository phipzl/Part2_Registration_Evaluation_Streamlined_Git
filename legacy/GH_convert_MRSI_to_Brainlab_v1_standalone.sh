#!/bin/bash

##todo: -run in the cript -parse all niftis


		####Converts nii files o dicoms for the BRAINLAB system.


echo "DICOM conversion started"

#cd ${out_dir}/maps/

cd /ceph/mri.meduniwien.ac.at/departments/radiology/mrsbrain/lab/Process_Results/Tumor_Patients/Tumor_Patients_2020/Tumor_Patient_087_short_2020-10-06/maps

rm -R -f ./Export_Brainlab
mkdir Export_Brainlab

echo "Search reference DICOM"

dicomdir="/ceph/mri.meduniwien.ac.at/departments/radiology/mrsbrain/lab/Measurement_Data/Epilepsy_Patients/Epilepsy_Patient_001/UNI"
DICOM_reference=$(ls $dicomdir/*.IMA| head -1)

echo "Activating conda/Karawun!"

##karawun start

source activate KarawunEnv2

#MAPS=${out_dir}/maps/Export_Brainlab/*
MAPS="/ceph/mri.meduniwien.ac.at/departments/radiology/mrsbrain/lab/Process_Results/Epilepsy_Patients/Epilepsy_Patient_001_2020-07-17/maps/Export_Neuronav"

	for f in $MAPS/*.nii.gz; do					
			echo "NII2DICOM $f !"
		importTractography -n $f -o ./Export_Brainlab/ -d $DICOM_reference -t $f --label-files $f		
	done


###		or, with label images
#	importTractography --dicom-template path/to/a/dicom --nifti T1.nii.gz fa.nii.gz --tract-files left_cst.tck right_cst.tck --label-files lesion.nii.gz white_matter.nii.gz -o path/to/output/folder
#	importTractography --dicom-template path/to/a/dicom --nifti T1.nii.gz fa.nii.gz --tract-files left_cst.tck right_cst.tck -o path/to/output/folder

source deactivate KarawunEnv2

##karawun end

rm -d ./Export_Brainlab/*.nii

echo "DICOM conversion successful. Would you kindly export them to the Brainlab?"
