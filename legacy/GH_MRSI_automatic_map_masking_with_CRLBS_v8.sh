
echo -e "\n Masking...  \n"

#define working directory -- get thet form the part 2 prot anyways
cd ${out_dir}/maps/	

rm -R -f /CRLB_Masked
mkdir CRLB_Masked
mincmath -clobber -add Orig/Cr+PCr_sd_map.mnc Orig/GPC+PCh_sd_map.mnc 2crlbs.mnc    ###for volunteers? could be an issue in tumours
mincmath -const2 300 9999 -clobber -segment 2crlbs.mnc mask_crlb300.mnc
mincmath -const2 0.12 9999 -clobber -segment Extra/FWHM_map.mnc mask_F12.mnc
mincmath -clobber -add mask_crlb300.mnc mask_F12.mnc mask_sum.mnc
mincmath -const2 0 0.9 -clobber -segment mask_sum.mnc CRLB_Masked/mask_new.mnc
mincresample CRLB_Masked/mask_new.mnc -like csi_template_zf.mnc CRLB_Masked/mask_new.mncc  -tricubic -clobber

###new part A: filter all previously done maps using these!

rm -R -f /Met_Maps_masked
mkdir Met_Maps_masked

rm -R -f /Ratio_Maps_masked
mkdir Ratio_Maps_masked

rm -R -f /Extra_Maps_masked
mkdir Extra_Maps_masked

rm -R -f /Met_Maps_Outlier_masked
mkdir Met_Maps_Outlier_masked

rm -R -f /Met_Maps_Q_O_masked
mkdir Met_Maps_Q_O_masked

# ${out_dir}/maps/


		MAPS=${out_dir}/maps/Orig/*
	for f in $MAPS; do
			file_name=$(basename $f)		
			ext="${f##*.}"			
			echo "Mask $file_name with mask_new!"
			if [[ "$ext" = "mnc" ]]; then			
			mincmath -clobber -mult -quiet CRLB_Masked/mask_new.mnc $f Met_Maps_masked/${file_name}
			fi
			if [[ "$ext" = "mncc" ]]; then	
			mincmath -clobber -mult -quiet CRLB_Masked/mask_new.mncc $f Met_Maps_masked/${file_name}
			fi			
	done


		MAPS=${out_dir}/maps/Ratio/*
	for f in $MAPS; do
			file_name=$(basename $f)		
			ext="${f##*.}"			
			echo "Mask $file_name with mask_new!"
			if [[ "$ext" = "mnc" ]]; then
			mincmath -clobber -mult -quiet CRLB_Masked/mask_new.mnc $f Ratio_Maps_masked/${file_name}
			fi
			if [[ "$ext" = "mncc" ]]; then	
			mincmath -clobber -mult -quiet CRLB_Masked/mask_new.mncc $f Ratio_Maps_masked/${file_name}
			fi
	done

		MAPS=${out_dir}/maps/Extra/*
	for f in $MAPS; do
			file_name=$(basename $f)		
			ext="${f##*.}"			
			echo "Mask $file_name with mask_new!"
			if [[ "$ext" = "mnc" ]]; then
			mincmath -clobber -mult -quiet CRLB_Masked/mask_new.mnc $f Extra_Maps_masked/${file_name}
			fi
			if [[ "$ext" = "mncc" ]]; then	
			mincmath -clobber -mult -quiet CRLB_Masked/mask_new.mncc $f Extra_Maps_masked/${file_name}
			fi
	done

		MAPS=${out_dir}/maps/Outlier_Clip/*
	for f in $MAPS; do
			file_name=$(basename $f)		
			ext="${f##*.}"			
			echo "Mask $file_name with mask_new!"
			if [[ "$ext" = "mnc" ]]; then
			mincmath -clobber -mult -quiet CRLB_Masked/mask_new.mnc $f Met_Maps_Outlier_masked/${file_name}
			fi
			if [[ "$ext" = "mncc" ]]; then	
			mincmath -clobber -mult -quiet CRLB_Masked/mask_new.mncc $f Met_Maps_Outlier_masked/${file_name}
			fi
	done

		MAPS=${out_dir}/maps/QualityAndOutlier_Clip/*
	for f in $MAPS; do
			file_name=$(basename $f)		
			ext="${f##*.}"			
			echo "Mask $file_name with mask_new!"
			if [[ "$ext" = "mnc" ]]; then
			mincmath -clobber -mult -quiet CRLB_Masked/mask_new.mnc $f Met_Maps_Q_O_masked/${file_name}
			fi
			if [[ "$ext" = "mncc" ]]; then	
			mincmath -clobber -mult -quiet CRLB_Masked/mask_new.mncc $f Met_Maps_Q_O_masked/${file_name}
			fi
	done


