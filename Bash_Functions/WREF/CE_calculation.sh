#!/bin/bash
# This script calculates concentration estimates based on data from an MRSI and a WREF scan. 
# The input data should already by quality filtered by Met_Map_Masking.sh.
# It also applies T1 and B1 correction maps for different metabolites which must already exist (see B1_Correction_Script.m).

echo -e "\nConcentration Estimate Calculation"

out_dir="."
debugging=0
b1_correction=0
verbose=0

# Function definitions
usage() {
  echo -e "\nUsage: $0 -o <output_directory> [-b] [-d]\n"
  echo -e "Options:"
  echo -e "  -o <output_directory>  Output directory of the maps. Default: Current directory."
  echo -e "  -b                     Apply B1 correction. Default: off."
  echo -e "  -d                     Debugging mode. Default: off."
  echo -e "  -v                     Verbose mode. Default: off."
  echo -e ""
  exit 1
}

debug_pause() {
  [ $debugging -eq 1 ] && echo -e "\n" && read -p "$1" && echo -e "\n"
}

log() {
  [ $verbose -eq 1 ] && echo -e "$1"
}

# Argument parsing
while getopts "o:bdv" opt; do
	case ${opt} in
    	o) out_dir=$OPTARG ;;
    	b) b1_correction=1 ;;
		d) debugging=1 ;;
		v) verbose=1 ;;
		\?) usage	;;
	esac
done
[ $debugging -eq 1 ] && echo -e "\nDEBUG MODE\n" && sleep 1 # && echo -e "\n" 

# Check if output directory is set and contains a maps/ folder
[ -z $out_dir ] && usage
[ ! -d $out_dir/maps ] && echo -e "Output directory does not contain a maps/ folder." && usage

cd ${out_dir}/maps/
log "\nClearing directories..."
rm -R -f Concentration_Estimate_Maps CE_stuff/WREF CE_stuff/Met_Maps_Corrected CE_stuff/Ratio_to_Water CE_stuff/Concentration_Estimate_Maps_prep CE_stuff/Concentration_Estimate_Ratio_B1cToT1c
mkdir -p Concentration_Estimate_Maps CE_stuff/WREF CE_stuff/Met_Maps_Corrected CE_stuff/Ratio_to_Water CE_stuff/Concentration_Estimate_Maps_prep CE_stuff/Concentration_Estimate_Ratio_B1cToT1c
[ -d CorrectionMaps_B1c ] && mv CorrectionMaps_B1c/* CE_stuff/CorrectionMaps/ && rm CorrectionMaps_B1c -r # backwards compatibility
[ -d CorrectionMaps_T1c ] && mv CorrectionMaps_T1c/* CE_stuff/CorrectionMaps/ && rm CorrectionMaps_T1c -r

# Just to prevent errors when manually calling the script:
# [ ! $(which mincmath) == "/opt/minc/bin/mincmath" ] && echo "Updating PATH to change the mincmath version to /opt/minc/bin/mincmath..." && which mincmath && PATH=/opt/minc/bin:/opt/minc/1.9.18/bin:$PATH && echo "->" && which mincmath && echo -e "" 

# Correction maps are calculated as suggested by Gasparovic et al. Now all this is nodone in B1correction.m and saved in ${metabolite}_Comb_{T1,B1}_corr_map.mnc 
debug_pause 1
mincmath -clobber -quiet -div Met_Maps_SNR_FWHM_CRLB/Water_amp_map.mnc CE_stuff/CorrectionMaps/water_Comb_B1_corr_map.mnc CE_stuff/WREF/Water_amp_map_b1c.mnc &
mincmath -clobber -quiet -div Met_Maps_SNR_FWHM_CRLB/Water_amp_map.mnc CE_stuff/CorrectionMaps/water_Comb_T1_corr_map.mnc CE_stuff/WREF/Water_amp_map_t1c.mnc &
wait

debug_pause 2
log "\nApply T1 and B1 weighting to Cr_O_masked maps" # omitted: Asp, Ala Cit Tn Cys Try Thr
for metabolite in NAA NAAG Glu Gln Cr+PCr GPC+PCh Ins Gly Tau GSH GABA Ser; do
	mincmath -clobber -div Met_Maps_SNR_FWHM_CRLB/${metabolite}_amp_map.mnc CE_stuff/CorrectionMaps/${metabolite}_Comb_T1_corr_map.mnc CE_stuff/Met_Maps_Corrected/${metabolite}_amp_map_t1c.mnc &
	mincmath -clobber -div Met_Maps_SNR_FWHM_CRLB/${metabolite}_amp_map.mnc CE_stuff/CorrectionMaps/${metabolite}_Comb_B1_corr_map.mnc CE_stuff/Met_Maps_Corrected/${metabolite}_amp_map_b1c.mnc &
done
wait

debug_pause 3
log "\nRatios to WATER" # omitted: Asp, Ala Cit Tn Cys Try Thr
for metabolite in NAA NAAG Glu Gln Cr+PCr GPC+PCh Ins Gly Tau GSH GABA Ser; do
	mincmath -clobber -div CE_stuff/Met_Maps_Corrected/${metabolite}_amp_map_t1c.mnc CE_stuff/WREF/Water_amp_map_t1c.mnc CE_stuff/Ratio_to_Water/${metabolite}2W_t1c.mnc &
	mincmath -clobber -div CE_stuff/Met_Maps_Corrected/${metabolite}_amp_map_b1c.mnc CE_stuff/WREF/Water_amp_map_b1c.mnc CE_stuff/Ratio_to_Water/${metabolite}2W_b1c.mnc &
done
wait

debug_pause 4
log "\nCrescendo: Creation of estimated Metabolite Maps!"
#" concentration" maps - scale by GM/WM concentration, 1000 for micromol
mincmath -clobber -mult -const 35.9 Extra/WM_CSI_map.mnc CE_stuff/Concentration_Estimate_Maps_prep/WM_con_map.mnc  #de graaf numbers mol/l #cant find them in d-g?  edden/harris has 36.1
mincmath -clobber -mult -const 43.3 Extra/GM_CSI_map.mnc CE_stuff/Concentration_Estimate_Maps_prep/GM_con_map.mnc
mincmath -clobber -add CE_stuff/Concentration_Estimate_Maps_prep/WM_con_map.mnc CE_stuff/Concentration_Estimate_Maps_prep/GM_con_map.mnc CE_stuff/Concentration_Estimate_Maps_prep/Water_con_map.mnc
# 1000/sqrt(368 ms / 211 ms)/2 = 757 (Root of ratio of ADC durations) 
# Note: this constant scales multiplicatively with the concentration estimates
# 1000/1.67=598 microM and SNR from ADC % adjusted 20211104
mincmath -clobber -mult -const 379 CE_stuff/Concentration_Estimate_Maps_prep/Water_con_map.mnc CE_stuff/Concentration_Estimate_Maps_prep/Water_con_scaling_map_microMpL.mnc 	
mincmath -clobber -mult -const 37900 CE_stuff/Concentration_Estimate_Maps_prep/Water_con_map.mnc CE_stuff/Concentration_Estimate_Maps_prep/Water_con_scaling_for_MMs.mnc 	
# 1000/1.67 microM and SNR from ADC *100 to be similar to mets. conc unknown!

debug_pause 5
# omitted: Asp, Ala Cit Tn Cys Try Thr
for metabolite in NAA NAAG Glu Gln Cr+PCr GPC+PCh Ins Gly Tau GSH GABA Ser; do
	mincmath -clobber -mult CE_stuff/Concentration_Estimate_Maps_prep/Water_con_scaling_map_microMpL.mnc CE_stuff/Ratio_to_Water/${metabolite}2W_t1c.mnc CE_stuff/Concentration_Estimate_Maps/${metabolite}_con_map_t1c.mnc &
	mincmath -clobber -mult CE_stuff/Concentration_Estimate_Maps_prep/Water_con_scaling_map_microMpL.mnc CE_stuff/Ratio_to_Water/${metabolite}2W_b1c.mnc CE_stuff/Concentration_Estimate_Maps/${metabolite}_con_map_b1c.mnc &
done
wait
log "\nEstimate Maps: Done!"

debug_pause 6
log "Now Needed: Clamping!"
for metabolite in NAA NAAG Glu Gln Cr+PCr GPC+PCh Ins Gly Tau GSH GABA Ser; do
	mincmath -clobber -const2 0 50 -clamp CE_stuff/Concentration_Estimate_Maps/${metabolite}_con_map_t1c.mnc CE_stuff/Concentration_Estimate_Maps/${metabolite}_con_map_t1c_clamped.mnc &
	mincmath -clobber -const2 0 50 -clamp CE_stuff/Concentration_Estimate_Maps/${metabolite}_con_map_b1c.mnc CE_stuff/Concentration_Estimate_Maps/${metabolite}_con_map_b1c_clamped.mnc &
done
wait

for metabolite in NAA NAAG Glu Gln Cr+PCr GPC+PCh Ins Gly Tau GSH GABA Ser; do
	cp CE_stuff/Concentration_Estimate_Maps/${metabolite}_con_map_b1c_clamped.mnc Concentration_Estimate_Maps/${metabolite}_con_map.mnc & 
done
touch Concentration_Estimate_Maps/info.txt && log "The maps in Concentration_Estimate_Maps/ are B1+ corrected and clamped to 0-50 microM." >> Concentration_Estimate_Maps/info.txt
wait

debug_pause 7
log "\nMapping relative changes between T1c and B1c..."
for metabolite in NAA NAAG Glu Gln Cr+PCr GPC+PCh Ins Gly Tau GSH GABA Ser; do
	mincmath -clobber -div CE_stuff/Concentration_Estimate_Maps/${metabolite}_con_map_b1c.mnc CE_stuff/Concentration_Estimate_Maps/${metabolite}_con_map_t1c.mnc CE_stuff/Concentration_Estimate_Ratio_B1cToT1c/${metabolite}_con_ratio_B1cToT1c.mnc &
done
wait

## Macromolecules (not parameterized)
debug_pause 8
log "\nRepeat this process for macromolecules..."
mincmath -clobber -mult -const 0.65 Extra/WM_CSI_map.mnc CE_stuff/WREF/WM_Vcor.mnc
mincmath -clobber -mult -const 0.78 Extra/GM_CSI_map.mnc CE_stuff/WREF/GM_Vcor.mnc
mincmath -clobber -add CE_stuff/WREF/GM_Vcor.mnc CE_stuff/WREF/WM_Vcor.mnc CE_stuff/WREF/GM_WM_cor.mnc
mincmath -clobber -div CE_stuff/WREF/GM_Vcor.mnc CE_stuff/WREF/GM_WM_cor.mnc CE_stuff/WREF/GM_Fcor.mnc
mincmath -clobber -div CE_stuff/WREF/WM_Vcor.mnc CE_stuff/WREF/GM_WM_cor.mnc CE_stuff/WREF/WM_Fcor.mnc
mincmath -clobber -mult -const 10.51 CE_stuff/WREF/GM_Fcor.mnc CE_stuff/WREF/GM_FTcor.mnc
mincmath -clobber -mult -const 8.26 CE_stuff/WREF/WM_Fcor.mnc CE_stuff/WREF/WM_FTcor.mnc
mincmath -clobber -add CE_stuff/WREF/WM_FTcor.mnc CE_stuff/WREF/GM_FTcor.mnc CE_stuff/WREF/Correction_Water.mnc
mincmath -clobber -mult Orig/Water_amp_map.mnc CE_stuff/WREF/Correction_Water.mnc CE_stuff/WREF/Water_amp_map_t1fc.mnc 	# fc .. fractional correction	# mult with inverse
mincmath -clobber -mult -const 1.52 CE_stuff/WREF/WM_Fcor.mnc CE_stuff/T1cor/sMM_WM_FTcor.mnc
mincmath -clobber -mult -const 1.54 CE_stuff/WREF/GM_Fcor.mnc CE_stuff/T1cor/sMM_GM_FTcor.mnc
mincmath -clobber -add CE_stuff/T1cor/sMM_WM_FTcor.mnc CE_stuff/T1cor/sMM_GM_FTcor.mnc CE_stuff/T1cor/sMM_T1_Correction.mnc
mincmath -clobber -mult Met_Maps_SNR_FWHM_CRLB/MM_mea_amp_map.mnc CE_stuff/T1cor/sMM_T1_Correction.mnc CE_stuff/Met_Maps_Corrected/MM_mea_amp_map_t1c.mnc 		# here: "map x CorrMap^(-1)" instead of "map / CorrMap"
mincmath -clobber -div CE_stuff/Met_Maps_Corrected/MM_mea_amp_map.mnc CE_stuff/WREF/Water_amp_map_t1fc.mnc CE_stuff/Ratio_to_Water/sMM2W.mnc
mincmath -clobber -mult CE_stuff/Concentration_Estimate_Maps_prep/Water_con_scaling_for_MMs.mnc CE_stuff/Ratio_to_Water/sMM2W.mnc Concentration_Estimate_Maps/MM_mea_con_map.mnc
mincmath -clobber -const2 0 50 -clamp Concentration_Estimate_Maps/MM_mea_con_map.mnc Concentration_Estimate_Maps/MM_mea_con_map.mnc


echo -e "\nConcentration Estimate calculation completed!\n\n"
