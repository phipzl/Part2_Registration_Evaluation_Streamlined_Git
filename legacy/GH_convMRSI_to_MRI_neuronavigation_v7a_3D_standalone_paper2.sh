##to do:
###integrate into main file with 2/3d command
### set up for brainlab dicom export too

#cd ${out_dir}/maps/
cd /ceph/mri.meduniwien.ac.at/departments/radiology/mrsbrain/lab/Process_Results/3DMRSIMAP_Volunteers/Pub_1_Data/V_26A_Av_1/maps

mkdir Export_Paper

	echo -e "\n Only for qMRSI paper! \n"

	#cp magnitude.mnc Export_Paper/
    	# create upsampled MRSI template
#	zstep_orig="$(mincinfo -attvalue zspace:step ./Met_Maps_masked/NAA_amp_map.mnc)"
#	zstep_temp="$(echo "scale=4; 0.47" | bc)"
#	zstart="$(mincinfo -attvalue zspace:start ./Met_Maps_masked/NAA_amp_map.mnc)"
#	zstart_new="$(echo "scale=4; $zstart-$zstep_orig/2+$zstep_temp/2" | bc)"

	###naa + template
	##3D
	#mincresample Concentration_Estimate_Maps_clamped/NAA_con_map.mnc -step -2.2 -2.2 2 -nelements 100 100 70 -zstart $zstart_new Export_Paper/template.mnc -clobber
	##2D
	#mincresample Met_Maps_masked/NAA_amp_map.mnc -step -0.55 -0.55 0.588 -nelements 400 400 17 -zstart $zstart_new Export_Neuronav/template.mnc -clobber

	#mincresample  -tricubic -clobber Concentration_Estimate_Maps_clamped/NAA_con_map.mnc -like Export_Neuronav/template.mnc Export_Paper/naa.mncc
	#mincresample -tricubic -clobber Export_Neuronav/naa.mncc -like Export_Neuronav/magnitude.mnc Export_Neuronav/naa_resT1.mncc
	#mincmath -clobber -clamp -const2 0 9999 Export_Neuronav/naa_resT1.mncc Export_Neuronav/naa_clamped.mncc

	mnc2nii -quiet -float ./magnitude.mnc ./Export_Paper/T1w.nii

	mnc2nii -quiet -float ./Concentration_Estimate_Maps_clamped/NAA_con_map.mnc ./Export_Paper/NAA.nii
	mnc2nii -quiet -float ./Concentration_Estimate_Maps_clamped/NAAG_con_map.mnc ./Export_Paper/NAAG.nii

	mnc2nii -quiet -float ./Concentration_Estimate_Maps_clamped/Cr+PCr_con_map.mnc ./Export_Paper/tCr.nii
	mnc2nii -quiet -float ./Concentration_Estimate_Maps_clamped/GPC+PCh_con_map.mnc ./Export_Paper/tCho.nii

	mnc2nii -quiet -float ./Concentration_Estimate_Maps_clamped/Glu_con_map.mnc ./Export_Paper/Glu.nii
	mnc2nii -quiet -float ./Concentration_Estimate_Maps_clamped/Gln_con_map.mnc ./Export_Paper/Gln.nii
	mnc2nii -quiet -float ./Concentration_Estimate_Maps_clamped/Gly_con_map.mnc ./Export_Paper/Gly.nii
	mnc2nii -quiet -float ./Concentration_Estimate_Maps_clamped/Ins_con_map.mnc ./Export_Paper/mIns.nii

	mnc2nii -quiet -float ./Concentration_Estimate_Maps_clamped/GABA_con_map.mnc ./Export_Paper/GABA.nii
	mnc2nii -quiet -float ./Concentration_Estimate_Maps_clamped/GSH_con_map.mnc ./Export_Paper/GSH.nii

	mnc2nii -quiet -float ./Concentration_Estimate_Maps_clamped/Ser_con_map.mnc ./Export_Paper/Ser.nii
	mnc2nii -quiet -float ./Concentration_Estimate_Maps_clamped/Tau_con_map.mnc ./Export_Paper/Tau.nii
	mnc2nii -quiet -float ./Concentration_Estimate_Maps_clamped/Cys_con_map.mnc ./Export_Paper/Cys.nii

	mnc2nii -quiet -float ./Concentration_Estimate_Maps/Water_con_scaling_map_microMpL.mnc ./Export_Paper/Water.nii


#	###T1w ua
#	mnc2nii -quiet -float magnitude.mnc ./Export_Neuronav/T1w.nii
#	mincresample flair.mnc -like Export_Neuronav/magnitude.mnc Export_Neuronav/flair.mncc  -trilcubic -clobber 
##	mnc2nii -quiet -float Export_Neuronav/flair.mncc ./Export_Neuronav/flair.nii
##	mnc2nii -quiet -float segmentation.mnc ./Export_Neuronav/segmentation.nii

#	##cho
#	mincresample ./QualityAndOutlier_Clip/GPC+PCh_amp_map.mnc -like ./Export_Neuronav/template.mnc ./Export_Neuronav/cho.mncc -trilinear -clobber
#	mincresample ./Export_Neuronav/cho.mncc -like Export_Neuronav/magnitude.mnc ./Export_Neuronav/cho_resT1.mncc -trilinear -clobber
#	mincmath -clobber -clamp -const2 0 9999 ./Export_Neuronav/cho_resT1.mncc ./Export_Neuronav/cho_clamped.mncc
#	mnc2nii -quiet -float ./Export_Neuronav/cho_clamped.mncc ./Export_Neuronav/cho.nii






	gzip Export_Paper/*.nii

#	rm -f Export_Neuronav/*.mnc
#	rm -f Export_Neuronav/*.mncc


###insert remove of priors!

###add other mets
