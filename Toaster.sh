

echo "Search reference DICOM"

dicomdir="/ceph/mri.meduniwien.ac.at/departments/radiology/mrsbrain/lab/Measurement_Data/Epilepsy_Patients/Epilepsy_Patient_005/UNI"
DICOM_reference=$(ls $dicomdir/*.IMA| head -1)

echo "path: $dicomdir  file: $DICOM_reference "


#  /ceph/mri.meduniwien.ac.at/departments/radiology/mrsbrain/lab/Sourcecode/MRSI_Processing_ReleaseVersions/Part2_Registration_Evaluation_v1.x14.22
