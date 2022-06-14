# Create Mincfiles out of raw files

for maptype in 'Orig/' 'Outlier_Clip/' 'QualityAndOutlier_Clip/' 'Ratio/' 'Extra/' 'SyntheticMaps/' 'Segmentation/' 'B1corr/' 'T1corr/' '' 'CorrectionMaps_B1c/' 'CorrectionMaps_T1c/'; do
	for file in ${out_dir}/maps/${maptype}*.raw; do

		# Determine if file is resampled file
		res_flag=`echo $file | grep -c "_res.raw"`

		if [[ $res_flag -ge 1 ]]; then
			file_name=${file%_res.raw}
			/opt/minc/bin/rawtominc -float -clobber -like ${out_dir}/maps/csi_template_zf.mnc -input ${file} ${file_name}.mncc				#convert raw to minc
		else
			file_name=${file%.raw}
			/opt/minc/bin/rawtominc -float -clobber -like ${out_dir}/maps/csi_template.mnc -input ${file_name}.raw ${file_name}.mnc				#convert raw to minc
			# mincresample ${file_name}.mnc -like ${tmp_dir}/csi_template_zf.mnc ${file_name}.mncc  -tricubic -clobber			#resample to doubled resolution
		fi

		filename=${file##*/}
		echo "Convert $filename to MINC."
		if [[ ! ($filename == *0_pha_map.raw || $filename == *1_pha_map.raw || $filename == *shift_map.raw || $filename == *mask.raw  || $filename == *FWHM_map.raw || $filename == B1*.raw || $filename == *_CSI_map.raw ) ]]; then  
			rm ${file}
		fi

	done
done



