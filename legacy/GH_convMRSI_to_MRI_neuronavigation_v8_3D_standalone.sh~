##to do:
###integrate into main file with 2/3d command
### set up for brainlab dicom export too

#cd ${out_dir}/maps/
cd /ceph/mri.meduniwien.ac.at/departments/radiology/mrsbrain/lab/Process_Results/Tumor_Patients/Reprocessed_Paper2_2020/P_21_2020-07-03/maps

mkdir Export_Neuronav

	echo -e "\n Converting to nii for the Neuronavigation system. 3D version! standalone mod. else use new v8 instead. care about which folder and which res you want, this was set up for paper supplementary data export  \n"

	cp magnitude.mnc Export_Neuronav/
    	# create upsampled MRSI template
	zstep_orig="$(mincinfo -attvalue zspace:step ./Met_Maps_Cr_O_masked/NAA_amp_map.mnc)"
	zstep_temp="$(echo "scale=4; 0.47" | bc)"
	zstart="$(mincinfo -attvalue zspace:start ./Met_Maps_Cr_O_masked/NAA_amp_map.mnc)"
	zstart_new="$(echo "scale=4; $zstart-$zstep_orig/2+$zstep_temp/2" | bc)"

	###naa + template
	##3D
	mincresample Met_Maps_Cr_O_masked/NAA_amp_map.mnc -step -2.2 -2.2 2.2 -nelements 100 100 70 -zstart $zstart_new Export_Neuronav/template.mnc -clobber
	##2D
	#mincresample Met_Maps_Cr_O_masked/NAA_amp_map.mnc -step -0.55 -0.55 0.588 -nelements 400 400 17 -zstart $zstart_new Export_Neuronav/template.mnc -clobber

	mincresample  -tricubic -clobber Met_Maps_Cr_O_masked/NAA_amp_map.mnc -like Export_Neuronav/template.mnc Export_Neuronav/naa.mncc
	mincresample -tricubic -clobber Export_Neuronav/naa.mncc -like Export_Neuronav/magnitude.mnc Export_Neuronav/naa_resT1.mncc
	mincmath -clobber -clamp -const2 0 9999 Export_Neuronav/naa_resT1.mncc Export_Neuronav/naa_clamped.mncc

	mnc2nii -quiet -float ./Export_Neuronav/naa_clamped.mncc ./Export_Neuronav/naa.nii

	###T1w ua
	mnc2nii -quiet -float magnitude.mnc ./Export_Neuronav/T1w_7T_reference.nii
	mincresample flair.mnc -like ./Export_Neuronav/magnitude.mnc ./Export_Neuronav/flair.mncc  -trilinear -clobber 
	mnc2nii -quiet -float ./Export_Neuronav/flair.mncc ./Export_Neuronav/flair.nii
	#mnc2nii -quiet -float segmentation.mnc ./Export_Neuronav/segmentation.nii

	##cho
	mincresample ./Met_Maps_Cr_O_masked/GPC+PCh_amp_map.mnc -like ./Export_Neuronav/template.mnc ./Export_Neuronav/cho.mncc -trilinear -clobber
	mincresample ./Export_Neuronav/cho.mncc -like Export_Neuronav/magnitude.mnc ./Export_Neuronav/cho_resT1.mncc -trilinear -clobber
	mincmath -clobber -clamp -const2 0 9999 ./Export_Neuronav/cho_resT1.mncc ./Export_Neuronav/cho_clamped.mncc
	mnc2nii -quiet -float ./Export_Neuronav/cho_clamped.mncc ./Export_Neuronav/cho.nii

#	##cr
#	mincresample ./Met_Maps_Cr_O_masked/Cr+PCr_amp_map.mnc -like ./Export_Neuronav/template.mnc ./Export_Neuronav/cr.mncc -trilinear -clobber
#	mincresample ./Export_Neuronav/cr.mncc -like Export_Neuronav/magnitude.mnc ./Export_Neuronav/cr_resT1.mncc -trilinear -clobber
#	mincmath -clobber -clamp -const2 0 9999 ./Export_Neuronav/cr_resT1.mncc ./Export_Neuronav/cr_clamped.mncc
#	mnc2nii -quiet -float ./Export_Neuronav/cr_clamped.mncc ./Export_Neuronav/cr.nii	

	##ins
	mincresample ./Met_Maps_Cr_O_masked/Ins_amp_map.mnc -like ./Export_Neuronav/template.mnc ./Export_Neuronav/ins.mncc -trilinear -clobber
	mincresample ./Export_Neuronav/ins.mncc -like Export_Neuronav/magnitude.mnc ./Export_Neuronav/ins_resT1.mncc -trilinear -clobber
	mincmath -clobber -clamp -const2 0 9999 ./Export_Neuronav/ins_resT1.mncc ./Export_Neuronav/ins_clamped.mncc
	mnc2nii -quiet -float ./Export_Neuronav/ins_clamped.mncc ./Export_Neuronav/ins.nii

	##gln
	mincresample ./Met_Maps_Cr_O_masked/Gln_amp_map.mnc -like ./Export_Neuronav/template.mnc ./Export_Neuronav/gln.mncc -trilinear -clobber
	mincresample ./Export_Neuronav/gln.mncc -like Export_Neuronav/magnitude.mnc ./Export_Neuronav/gln_resT1.mncc -trilinear -clobber
	mincmath -clobber -clamp -const2 0 9999 ./Export_Neuronav/gln_resT1.mncc ./Export_Neuronav/gln_clamped.mncc
	mnc2nii -quiet -float ./Export_Neuronav/gln_clamped.mncc ./Export_Neuronav/gln.nii

#	##glu
#	mincresample ./Met_Maps_Cr_O_masked/Glu_amp_map.mnc -like ./Export_Neuronav/template.mnc ./Export_Neuronav/glu.mncc -trilinear -clobber
#	mincresample ./Export_Neuronav/glu.mncc -like Export_Neuronav/magnitude.mnc ./Export_Neuronav/glu_resT1.mncc -trilinear -clobber
#	mincmath -clobber -clamp -const2 0 9999 ./Export_Neuronav/glu_resT1.mncc ./Export_Neuronav/glu_clamped.mncc
#	mnc2nii -quiet -float ./Export_Neuronav/glu_clamped.mncc ./Export_Neuronav/glu.nii

	##gly
	mincresample ./Met_Maps_Cr_O_masked/Gly_amp_map.mnc -like ./Export_Neuronav/template.mnc ./Export_Neuronav/gly.mncc -trilinear -clobber
	mincresample ./Export_Neuronav/gly.mncc -like Export_Neuronav/magnitude.mnc ./Export_Neuronav/gly_resT1.mncc -trilinear -clobber
	mincmath -clobber -clamp -const2 0 9999 ./Export_Neuronav/gly_resT1.mncc ./Export_Neuronav/gly_clamped.mncc
	mnc2nii -quiet -float ./Export_Neuronav/gly_clamped.mncc ./Export_Neuronav/gly.nii

	##gln2naa
	mincmath -clobber -zero -div Met_Maps_Cr_O_masked/Gln_amp_map.mnc Met_Maps_Cr_O_masked/NAA+NAAG_amp_map.mnc Export_Neuronav/gln2naa.mnc
	mincmath -clobber -clamp -const2 0 10 Export_Neuronav/gln2naa.mnc Export_Neuronav/gln2naa_clamped.mnc
	mincresample ./Export_Neuronav/gln2naa_clamped.mnc -like ./Export_Neuronav/template.mnc ./Export_Neuronav/gln2naa.mncc -trilinear -clobber
	mincresample ./Export_Neuronav/gln2naa.mncc -like Export_Neuronav/magnitude.mnc ./Export_Neuronav/gln2naa_resT1.mncc -trilinear -clobber
	mincmath -clobber -clamp -const2 0 9999 ./Export_Neuronav/gln2naa_resT1.mncc ./Export_Neuronav/gln2naa_clamped.mncc
	mnc2nii -quiet -float ./Export_Neuronav/gln2naa_clamped.mncc ./Export_Neuronav/gln2naa.nii

	##gln2cr
	#mincmath -clobber -zero -div Met_Maps_Cr_O_masked/Gln_amp_map.mnc Met_Maps_Cr_O_masked/Cr+PCr_amp_map.mnc Export_Neuronav/gln2cr.mnc
	#mincmath -clobber -clamp -const2 0 10 Export_Neuronav/gln2cr.mnc Export_Neuronav/gln2cr_clamped.mnc	
	#mincresample ./Export_Neuronav/gln2cr_clamped.mnc -like ./Export_Neuronav/template.mnc ./Export_Neuronav/gln2cr.mncc -trilinear -clobber
	#mincresample ./Export_Neuronav/gln2cr.mncc -like Export_Neuronav/magnitude.mnc ./Export_Neuronav/gln2cr_resT1.mncc -trilinear -clobber
	#mincmath -clobber -clamp -const2 0 9999 ./Export_Neuronav/gln2cr_resT1.mncc ./Export_Neuronav/gln2cr_clamped.mncc
	#mnc2nii -quiet -float ./Export_Neuronav/gln2cr_clamped.mncc ./Export_Neuronav/gln2cr.nii


	##gly2naa
	mincmath -clobber -zero -div Met_Maps_Cr_O_masked/Gly_amp_map.mnc Met_Maps_Cr_O_masked/NAA+NAAG_amp_map.mnc Export_Neuronav/gly2naa.mnc
	mincmath -clobber -clamp -const2 0 10 Export_Neuronav/gly2naa.mnc Export_Neuronav/gly2naa_clamped.mnc
	mincresample ./Export_Neuronav/gly2naa_clamped.mnc -like ./Export_Neuronav/template.mnc ./Export_Neuronav/gly2naa.mncc -trilinear -clobber
	mincresample ./Export_Neuronav/gly2naa.mncc -like Export_Neuronav/magnitude.mnc ./Export_Neuronav/gly2naa_resT1.mncc -trilinear -clobber
	mincmath -clobber -clamp -const2 0 9999 ./Export_Neuronav/gly2naa_resT1.mncc ./Export_Neuronav/gly2naa_clamped.mncc
	mnc2nii -quiet -float ./Export_Neuronav/gly2naa_clamped.mncc ./Export_Neuronav/gly2naa.nii

	##gly2cr
#	mincmath -clobber -zero -div Met_Maps_Cr_O_masked/Gly_amp_map.mnc Met_Maps_Cr_O_masked/Cr+PCr_amp_map.mnc Export_Neuronav/gly2cr.mnc
#	mincmath -clobber -clamp -const2 0 10 Export_Neuronav/gly2cr.mnc Export_Neuronav/gly2cr_clamped.mnc	
#	mincresample ./Export_Neuronav/gly2cr_clamped.mnc -like ./Export_Neuronav/template.mnc ./Export_Neuronav/gly2cr.mncc -trilinear -clobber
#	mincresample ./Export_Neuronav/gly2cr.mncc -like Export_Neuronav/magnitude.mnc ./Export_Neuronav/gly2cr_resT1.mncc -trilinear -clobber
#	mincmath -clobber -clamp -const2 0 9999 ./Export_Neuronav/gly2cr_resT1.mncc ./Export_Neuronav/gly2cr_clamped.mncc
#	mnc2nii -quiet -float ./Export_Neuronav/gly2cr_clamped.mncc ./Export_Neuronav/gly2cr.nii


	##cho2naa
	mincmath -clobber -zero -div ./Met_Maps_Cr_O_masked/GPC+PCh_amp_map.mnc ./Met_Maps_Cr_O_masked/NAA+NAAG_amp_map.mnc ./Export_Neuronav/cho2naa.mnc
	mincmath -clobber -clamp -const2 0 10 Export_Neuronav/cho2naa.mnc ./Export_Neuronav/cho2naa_clamped.mnc
	mincresample ./Export_Neuronav/cho2naa_clamped.mnc -like ./Export_Neuronav/template.mnc ./Export_Neuronav/cho2naa.mncc -trilinear -clobber
	mincresample ./Export_Neuronav/cho2naa.mncc -like Export_Neuronav/magnitude.mnc ./Export_Neuronav/cho2naa_resT1.mncc -trilinear -clobber
	mincmath -clobber -clamp -const2 0 9999 ./Export_Neuronav/cho2naa_resT1.mncc ./Export_Neuronav/cho2naa_clamped.mncc
	mnc2nii -quiet -float ./Export_Neuronav/cho2naa_clamped.mncc ./Export_Neuronav/cho2naa.nii

	##cho2cr
#	mincmath -clobber -zero -div ./Met_Maps_Cr_O_masked/GPC+PCh_amp_map.mnc ./Met_Maps_Cr_O_masked/Cr+PCr_amp_map.mnc ./Export_Neuronav/cho2cr.mnc
#	mincmath -clobber -clamp -const2 0 10 ./Export_Neuronav/cho2cr.mnc ./Export_Neuronav/cho2cr_clamped.mnc
#	mincresample ./Export_Neuronav/cho2cr_clamped.mnc -like ./Export_Neuronav/template.mnc ./Export_Neuronav/cho2cr.mncc -trilinear -clobber
#	mincresample ./Export_Neuronav/cho2cr.mncc -like Export_Neuronav/magnitude.mnc ./Export_Neuronav/cho2cr_resT1.mncc -trilinear -clobber
#	mincmath -clobber -clamp -const2 0 9999 ./Export_Neuronav/cho2cr_resT1.mncc ./Export_Neuronav/cho2cr_clamped.mncc
#	mnc2nii -quiet -float ./Export_Neuronav/cho2cr_clamped.mncc ./Export_Neuronav/cho2cr.nii


	##ins2naa
	mincmath -clobber -zero -div ./Met_Maps_Cr_O_masked/Ins_amp_map.mnc ./Met_Maps_Cr_O_masked/NAA+NAAG_amp_map.mnc ./Export_Neuronav/ins2naa.mnc
	mincmath -clobber -clamp -const2 0 10 Export_Neuronav/ins2naa.mnc ./Export_Neuronav/ins2naa_clamped.mnc
	mincresample ./Export_Neuronav/ins2naa_clamped.mnc -like ./Export_Neuronav/template.mnc ./Export_Neuronav/ins2naa.mncc -trilinear -clobber
	mincresample ./Export_Neuronav/ins2naa.mncc -like Export_Neuronav/magnitude.mnc ./Export_Neuronav/ins2naa_resT1.mncc -trilinear -clobber
	mincmath -clobber -clamp -const2 0 9999 ./Export_Neuronav/ins2naa_resT1.mncc ./Export_Neuronav/ins2naa_clamped.mncc
	mnc2nii -quiet -float ./Export_Neuronav/ins2naa_clamped.mncc ./Export_Neuronav/ins2naa.nii

	##ins2cr
#	mincmath -clobber -zero -div ./Met_Maps_Cr_O_masked/Ins_amp_map.mnc ./Met_Maps_Cr_O_masked/Cr+PCr_amp_map.mnc ./Export_Neuronav/ins2cr.mnc
#	mincmath -clobber -clamp -const2 0 10 ./Export_Neuronav/ins2cr.mnc ./Export_Neuronav/ins2cr_clamped.mnc
#	mincresample ./Export_Neuronav/ins2cr_clamped.mnc -like ./Export_Neuronav/template.mnc ./Export_Neuronav/ins2cr.mncc -trilinear -clobber
#	mincresample ./Export_Neuronav/ins2cr.mncc -like Export_Neuronav/magnitude.mnc ./Export_Neuronav/ins2cr_resT1.mncc -trilinear -clobber
#	mincmath -clobber -clamp -const2 0 9999 ./Export_Neuronav/ins2cr_resT1.mncc ./Export_Neuronav/ins2cr_clamped.mncc
#	mnc2nii -quiet -float ./Export_Neuronav/ins2cr_clamped.mncc ./Export_Neuronav/ins2cr.nii


	gzip Export_Neuronav/*.nii

	rm -f Export_Neuronav/*.mnc
	rm -f Export_Neuronav/*.mncc


###insert remove of priors!

###add other mets
