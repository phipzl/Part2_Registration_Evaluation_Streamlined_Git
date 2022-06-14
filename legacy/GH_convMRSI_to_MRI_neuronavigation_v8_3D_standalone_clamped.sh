##to do:
###integrate into main file with 2/3d command
### set up for brainlab dicom export too

#cd ${out_dir}/maps/
cd /ceph/mri.meduniwien.ac.at/departments/radiology/mrsbrain/lab/Process_Results/Tumor_Patients/Reprocessed_Paper2_2020/P_67_2020-07-20/maps

mkdir Export_Final_NIFTI

	echo -e "\n Converting to nii for the Neuronavigation system. 3D version! standalone mod. else use new v8 instead. care about which folder and which res you want, this was set up for paper supplementary data export  \n"

	cp magnitude.mnc Export_Final_NIFTI/
    	# create upsampled MRSI template
	zstep_orig="$(mincinfo -attvalue zspace:step ./Met_Maps_Cr_O_masked/NAA_amp_map.mnc)"
	zstep_temp="$(echo "scale=4; 0.47" | bc)"
	zstart="$(mincinfo -attvalue zspace:start ./Met_Maps_Cr_O_masked/NAA_amp_map.mnc)"
	zstart_new="$(echo "scale=4; $zstart-$zstep_orig/2+$zstep_temp/2" | bc)"

	###naa + template
	##3D
	mincresample Met_Maps_Cr_O_masked/NAA_amp_map.mnc -step -2.2 -2.2 2.2 -nelements 100 100 70 -zstart $zstart_new Export_Final_NIFTI/template.mnc -clobber
	##2D
	#mincresample Met_Maps_Cr_O_masked/NAA_amp_map.mnc -step -0.55 -0.55 0.588 -nelements 400 400 17 -zstart $zstart_new Export_Final_NIFTI/template.mnc -clobber

	mincresample  -tricubic -clobber Met_Maps_Cr_clamped/NAA_amp_map.mnc -like Export_Final_NIFTI/template.mnc Export_Final_NIFTI/naa.mncc
	mincresample -tricubic -clobber Export_Final_NIFTI/naa.mncc -like Export_Final_NIFTI/magnitude.mnc Export_Final_NIFTI/naa_resT1.mncc
	mincmath -clobber -clamp -const2 0 9999 Export_Final_NIFTI/naa_resT1.mncc Export_Final_NIFTI/naa_clamped.mncc

	mnc2nii -quiet -float ./Export_Final_NIFTI/naa_clamped.mncc ./Export_Final_NIFTI/naa.nii

	###T1w ua
	mnc2nii -quiet -float magnitude.mnc ./Export_Final_NIFTI/T1w_7T_reference.nii
	mincresample flair.mnc -like ./Export_Final_NIFTI/magnitude.mnc ./Export_Final_NIFTI/flair.mncc  -trilinear -clobber 
	mnc2nii -quiet -float ./Export_Final_NIFTI/flair.mncc ./Export_Final_NIFTI/flair.nii
	#mnc2nii -quiet -float segmentation.mnc ./Export_Final_NIFTI/segmentation.nii

	##cho
	mincresample ./Met_Maps_Cr_clamped/GPC+PCh_amp_map.mnc -like ./Export_Final_NIFTI/template.mnc ./Export_Final_NIFTI/cho.mncc -trilinear -clobber
	mincresample ./Export_Final_NIFTI/cho.mncc -like Export_Final_NIFTI/magnitude.mnc ./Export_Final_NIFTI/cho_resT1.mncc -trilinear -clobber
	mincmath -clobber -clamp -const2 0 9999 ./Export_Final_NIFTI/cho_resT1.mncc ./Export_Final_NIFTI/cho_clamped.mncc
	mnc2nii -quiet -float ./Export_Final_NIFTI/cho_clamped.mncc ./Export_Final_NIFTI/cho.nii

	##ins
	mincresample ./Met_Maps_Cr_clamped/Ins_amp_map.mnc -like ./Export_Final_NIFTI/template.mnc ./Export_Final_NIFTI/ins.mncc -trilinear -clobber
	mincresample ./Export_Final_NIFTI/ins.mncc -like Export_Final_NIFTI/magnitude.mnc ./Export_Final_NIFTI/ins_resT1.mncc -trilinear -clobber
	mincmath -clobber -clamp -const2 0 9999 ./Export_Final_NIFTI/ins_resT1.mncc ./Export_Final_NIFTI/ins_clamped.mncc
	mnc2nii -quiet -float ./Export_Final_NIFTI/ins_clamped.mncc ./Export_Final_NIFTI/ins.nii

	##gln
	mincresample ./Met_Maps_Cr_clamped/Gln_amp_map.mnc -like ./Export_Final_NIFTI/template.mnc ./Export_Final_NIFTI/gln.mncc -trilinear -clobber
	mincresample ./Export_Final_NIFTI/gln.mncc -like Export_Final_NIFTI/magnitude.mnc ./Export_Final_NIFTI/gln_resT1.mncc -trilinear -clobber
	mincmath -clobber -clamp -const2 0 9999 ./Export_Final_NIFTI/gln_resT1.mncc ./Export_Final_NIFTI/gln_clamped.mncc
	mnc2nii -quiet -float ./Export_Final_NIFTI/gln_clamped.mncc ./Export_Final_NIFTI/gln.nii

	##glu
	mincresample ./Met_Maps_Cr_clamped/Glu_amp_map.mnc -like ./Export_Final_NIFTI/template.mnc ./Export_Final_NIFTI/glu.mncc -trilinear -clobber
	mincresample ./Export_Final_NIFTI/glu.mncc -like Export_Final_NIFTI/magnitude.mnc ./Export_Final_NIFTI/glu_resT1.mncc -trilinear -clobber
	mincmath -clobber -clamp -const2 0 9999 ./Export_Final_NIFTI/glu_resT1.mncc ./Export_Final_NIFTI/glu_clamped.mncc
	mnc2nii -quiet -float ./Export_Final_NIFTI/glu_clamped.mncc ./Export_Final_NIFTI/glu.nii

	##gly
	mincresample ./Met_Maps_Cr_clamped/Gly_amp_map.mnc -like ./Export_Final_NIFTI/template.mnc ./Export_Final_NIFTI/gly.mncc -trilinear -clobber
	mincresample ./Export_Final_NIFTI/gly.mncc -like Export_Final_NIFTI/magnitude.mnc ./Export_Final_NIFTI/gly_resT1.mncc -trilinear -clobber
	mincmath -clobber -clamp -const2 0 9999 ./Export_Final_NIFTI/gly_resT1.mncc ./Export_Final_NIFTI/gly_clamped.mncc
	mnc2nii -quiet -float ./Export_Final_NIFTI/gly_clamped.mncc ./Export_Final_NIFTI/gly.nii


	##gln2naa
	mincresample ./Met_Maps_Cr_clamped/GLN2NAA.mnc -like ./Export_Final_NIFTI/template.mnc ./Export_Final_NIFTI/gln2naa.mncc -trilinear -clobber
	mincresample ./Export_Final_NIFTI/gln2naa.mncc -like Export_Final_NIFTI/magnitude.mnc ./Export_Final_NIFTI/gln2naa_resT1.mncc -trilinear -clobber
	mincmath -clobber -clamp -const2 0 9999 ./Export_Final_NIFTI/gln2naa_resT1.mncc ./Export_Final_NIFTI/gln2naa_clamped.mncc
	mnc2nii -quiet -float ./Export_Final_NIFTI/gln2naa_clamped.mncc ./Export_Final_NIFTI/gln2naa.nii


	##gly2naa

	mincresample ./Met_Maps_Cr_clamped/GLY2NAA.mnc -like ./Export_Final_NIFTI/template.mnc ./Export_Final_NIFTI/gly2naa.mncc -trilinear -clobber
	mincresample ./Export_Final_NIFTI/gly2naa.mncc -like Export_Final_NIFTI/magnitude.mnc ./Export_Final_NIFTI/gly2naa_resT1.mncc -trilinear -clobber
	mincmath -clobber -clamp -const2 0 9999 ./Export_Final_NIFTI/gly2naa_resT1.mncc ./Export_Final_NIFTI/gly2naa_clamped.mncc
	mnc2nii -quiet -float ./Export_Final_NIFTI/gly2naa_clamped.mncc ./Export_Final_NIFTI/gly2naa.nii


	##cho2naa

	mincresample ./Met_Maps_Cr_clamped/CHO2NAA.mnc -like ./Export_Final_NIFTI/template.mnc ./Export_Final_NIFTI/cho2naa.mncc -trilinear -clobber
	mincresample ./Export_Final_NIFTI/cho2naa.mncc -like Export_Final_NIFTI/magnitude.mnc ./Export_Final_NIFTI/cho2naa_resT1.mncc -trilinear -clobber
	mincmath -clobber -clamp -const2 0 9999 ./Export_Final_NIFTI/cho2naa_resT1.mncc ./Export_Final_NIFTI/cho2naa_clamped.mncc
	mnc2nii -quiet -float ./Export_Final_NIFTI/cho2naa_clamped.mncc ./Export_Final_NIFTI/cho2naa.nii



	##ins2naa

	mincresample ./Met_Maps_Cr_clamped/INS2NAA.mnc -like ./Export_Final_NIFTI/template.mnc ./Export_Final_NIFTI/ins2naa.mncc -trilinear -clobber
	mincresample ./Export_Final_NIFTI/ins2naa.mncc -like Export_Final_NIFTI/magnitude.mnc ./Export_Final_NIFTI/ins2naa_resT1.mncc -trilinear -clobber
	mincmath -clobber -clamp -const2 0 9999 ./Export_Final_NIFTI/ins2naa_resT1.mncc ./Export_Final_NIFTI/ins2naa_clamped.mncc
	mnc2nii -quiet -float ./Export_Final_NIFTI/ins2naa_clamped.mncc ./Export_Final_NIFTI/ins2naa.nii


	gzip Export_Final_NIFTI/*.nii

	rm -f Export_Final_NIFTI/*.mnc
	rm -f Export_Final_NIFTI/*.mncc


###insert remove of priors!

###add other mets
