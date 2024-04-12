#!/bin/bash
# Script for creating masked metabolic maps.
# Originally created by Gilbert Hangel, revised by Philipp Lazen. 

echo -e "\nStarting Masking...  \n"

cd ${out_dir}/maps/	

rm -rf CRLB_Masked Cr_Masked Met_Maps_Cr_O_masked Ratio_Maps_Cr_O_masked Met_Maps_masked Ratio_Maps_masked Extra_Maps_masked Met_Maps_Outlier_masked Met_Maps_Q_O_masked NAA_based_mask Met_Maps_NAA_masked Met_Maps_Outlier_NAA_masked Met_Maps_Q_O_NAA_masked Met_Maps_double_masked
mkdir CRLB_Masked Cr_Masked Met_Maps_Cr_O_masked Ratio_Maps_Cr_O_masked Met_Maps_masked Ratio_Maps_masked Extra_Maps_masked Met_Maps_Outlier_masked Met_Maps_Q_O_masked NAA_based_mask Met_Maps_NAA_masked/CRLB_masks Met_Maps_Outlier_NAA_masked Met_Maps_Q_O_NAA_masked Met_Maps_double_masked

wait -p "Proceed with masking?"

echo "Creating CRLB_Masked..." # This takes CRLB values from tCho and tCr and calculates a joint CRLB mask
mincmath -clobber -add Orig/Cr+PCr_sd_map.mnc    	Orig/GPC+PCh_sd_map.mnc  	CRLB_Masked/2crlbs.mnc    	# for volunteers? could be an issue in tumours
mincmath -clobber -segment -const2  300 9999     	CRLB_Masked/2crlbs.mnc   	CRLB_Masked/mask_crlb300.mnc	# mask_crlb300.mnc: 	sum(CRLB) > 300 --> 1
mincmath -clobber -segment -const2 0.12 9999     	Extra/FWHM_map.mnc 		CRLB_Masked/mask_F12.mnc	# mask_F12.mnc: 	FWHM > 0.12 --> 1
mincmath -clobber -add CRLB_Masked/mask_crlb300.mnc 	CRLB_Masked/mask_F12.mnc 	CRLB_Masked/mask_sum.mnc	# mask_sum.mnc		sum of the above
mincmath -clobber -segment -const2 0.00  0.9        	CRLB_Masked/mask_sum.mnc 	CRLB_Masked/mask_new.mnc	# mask_new.mnc		mask_sum == 0 --> 1
															# mask_new thus requires:
															# (a) FWHM < 0.12 
															# (b) CRLB(tCho) + CRLB(tCr) < 300
mincresample CRLB_Masked/mask_new.mnc -like csi_template_zf.mnc CRLB_Masked/mask_new.mncc -tricubic -clobber		


echo "Creating CR_Masked..."
mincmath -clobber -segment -const2 0.00  2.5	Extra/SNR_Cr_PseudoReplica_spectral_map.mnc 	Cr_Masked/mask_SNR.mnc  # mask_SNR.mnc:		Cr SNR  < 2.50 --> 1
mincmath -clobber -segment -const2 0.15 9999	Extra/FWHM_Cr_map.mnc     			Cr_Masked/mask_FWHM.mnc # mask_FWHM.mnc: 	Cr FWHM > 0.15 --> 1
mincmath -clobber -add Cr_Masked/mask_SNR.mnc	Cr_Masked/mask_FWHM.mnc   			Cr_Masked/mask_sum.mnc  # sum of the above
mincmath -clobber -segment -const2 0.00  0.9	Cr_Masked/mask_sum.mnc    			Cr_Masked/mask_cr.mnc	# mask_cr.mnc:		mask_sum == 0 --> 1
															# mask_cr.mnc thus requires:
															# (a) Cr SNR  > 2.50
															# (b) Cr FWHM < 0.15
mincresample Cr_Masked/mask_cr.mnc -like csi_template_zf.mnc Cr_Masked/mask_cr.mncc -tricubic -clobber
 


mincmath -const2 0.0001 5 -clobber -nsegment Extra/SNR_PseudoReplica_spectral_map.mnc NAA_based_mask/mask_snr.mnc
mincmath -const2 0.15 999 -clobber -nsegment Extra/FWHM_map.mnc NAA_based_mask/mask_fwhm.mnc
mincmath -clobber -mult NAA_based_mask/mask_snr.mnc NAA_based_mask/mask_fwhm.mnc NAA_based_mask/mask_naa_based.mnc
mincresample NAA_based_mask/mask_naa_based.mnc -like csi_template_zf.mnc NAA_based_mask/mask_naa_based.mncc -tricubic -clobber


for d in Orig Ratio Extra Outlier_Clip QualityAndOutlier_Clip Met_Maps_masked Met_Maps_NAA_masked; do
	echo -e "\nMasking $d"
    	for f in ${out_dir}/maps/$d/*; do
        	file_name=$(basename "$f")
        	ext="${f##*.}"
        
        case "$d" in
            Orig | Ratio)
                mask_dir="CRLB_Masked"
                mask_file="mask_new.$ext"
                output_dir="Met_Maps_masked";;
            Outlier_Clip | QualityAndOutlier_Clip)
                mask_dir="NAA_based_mask"
                mask_file="mask_naa_based.$ext"
                case "$d" in
                    Outlier_Clip)
                        output_dir="Met_Maps_Outlier_NAA_masked";;
                    QualityAndOutlier_Clip)
                        output_dir="Met_Maps_Q_O_NAA_masked";;
                esac;;
            Extra | Met_Maps_NAA_masked | Met_Maps_double_masked)
                mask_dir="NAA_based_mask"
                mask_file="mask_naa_based.$ext"
                output_dir="Met_Maps_double_masked";;
            Met_Maps_Cr_O_masked | Ratio_Maps_Cr_O_masked)
                mask_dir="Cr_Masked"
                mask_file="mask_cr.$ext"
                output_dir="Met_Maps_Cr_O_masked";;
            Met_Maps_NAA_masked/CRLB_masks)
                mask_file="$file_name"
                output_dir="Met_Maps_NAA_masked/CRLB_masks";;
        esac
        
        mincmath -clobber -mult -quiet "$mask_dir/$mask_file" "$f" "$output_dir/$file_name"
    done
done

