#!/bin/bash
# This script calculates concentration estimates based on data from an MRSI and a WREF scan. 
# The input data should already by quality filtered by Met_Map_Masking.sh.
# It also applies T1 and B1 correction maps for different metabolites which must already exist (see B1_Correction_Script.m).

echo -e "\n\e[1m--- Concentration Estimate Calculation ---\e[0m\n"

# General stuff ----------------------------------------------------------------	
# Default values
out_dir="$PWD"
debug=0
b1_correction=0
verbose=0
metabolites="NAA NAAG Glu Gln Cr+PCr GPC+PCh Ins Gly Tau GSH GABA Ser" # MM_mea currently not implemented

# Function definitions 
usage() {
  echo -e "\nUsage: $0 -o <output_directory> [-b] [-d]\n"
  echo -e "Options:"
  echo -e "  -o <output_directory>  Output directory of the maps. Default: Current directory."
  echo -e "  -m <metabolites>       Metabolites to calculate concentration estimates for.\n\t\t\t Default: $metabolites."
  echo -e "  -b                     Apply B1 correction. Default: on."
  echo -e "  -d                     Debugging mode. Default: off."
  echo -e "  -v                     Verbose mode. Default: off."
  echo -e "  -?                     Show this help message."
  echo -e ""
  exit 1
}

debug_pause() {
  [ $debug -eq 1 ] && read -p "$1" 
}

log() {
  [ $debug -eq 1 ] && read -p "$1" 
  [ $verbose -eq 1 ] && [ $debug -eq 0 ]  && echo -e "$1"
}

# Argument parsing 
while getopts "o:m:bdv?" opt; do
	case ${opt} in
        o) out_dir=$(realpath $OPTARG) ;;
    	m) metabolites=$OPTARG ;;
		b) b1_correction=1 ;;
		d) debug=1 ;;
		v) verbose=1 ;;
		\?) usage	;;
	esac
done

# debug mode
if [ "$debug" == 1 ]; then
    echo -e "Debug mode enabled!"
    echo -e "out_dir: $(basename ${out_dir}), full path:\n${out_dir}"
	echo -e "B1_correction: $b1_correction"
	echo -e "Verbose: $verbose"
	echo -e "Metabolites: $metabolites\n"
fi

# Shift the positional parameters to ignore parsed options & check if there are any additional arguments
shift $((OPTIND - 1))
if [ "$#" -ne 0 ]; then
    echo "Error: Unexpected arguments." >&2
    usage
    exit 1
fi

# Check folder structure / out_dir
if [ ! -d "$out_dir/maps" ]; then # if there is no subfolder "maps", check if we are already in "maps"
    if [ -d "$out_dir/../maps" ]; then
        out_dir=$out_dir/..
        echo "Note: It appears the variable out_dir pointed to the 'maps' folder. I fixed that for you." 
    else
        echo "Error: 'maps' directory not found in the specified output directory (${out_dir})." >&2 && exit 1
    fi
elif [ ! -d "$out_dir/maps/Orig" ] || [ -z "$(ls -A $out_dir/maps/Orig)" ]; then
    echo "Error: 'Orig' directory in 'maps' is not found or empty (${out_dir}/maps/Orig)." >&2 && exit 1
fi


# Main script ----------------------------------------------------------------
debug_pause "Starting with main script..."

cd ${out_dir}/maps/
log "Clearing directories..."
rm -R -f Concentration_Estimate_Maps CE_stuff/Concentration_Estimate_Maps CE_stuff/WREF CE_stuff/T1cor CE_stuff/Met_Maps_Corrected CE_stuff/Ratio_to_Water CE_stuff/Concentration_Estimate_Maps_prep CE_stuff/Concentration_Estimate_Ratio_B1cToT1c
mkdir -p Concentration_Estimate_Maps CE_stuff/Concentration_Estimate_Maps CE_stuff/WREF CE_stuff/T1cor CE_stuff/Met_Maps_Corrected CE_stuff/Ratio_to_Water CE_stuff/Concentration_Estimate_Maps_prep CE_stuff/Concentration_Estimate_Ratio_B1cToT1c
mkdir -p CE_stuff/CorrectionMaps
[ -d CorrectionMaps_B1c ] && mv CorrectionMaps_B1c/* CE_stuff/CorrectionMaps/ && rm CorrectionMaps_B1c -r # backwards compatibility
[ -d CorrectionMaps_T1c ] && mv CorrectionMaps_T1c/* CE_stuff/CorrectionMaps/ && rm CorrectionMaps_T1c -r

# Just to prevent errors when manually calling the script:
# [ ! $(which mincmath) == "/opt/minc/bin/mincmath" ] && echo "Updating PATH to change the mincmath version to /opt/minc/bin/mincmath..." && which mincmath && PATH=/opt/minc/bin:/opt/minc/1.9.18/bin:$PATH && echo "->" && which mincmath && echo -e "" 

# Correction maps are calculated as suggested by Gasparovic et al. Now all this is done in B1correction.m and saved in ${metabolite}_Comb_{T1,B1}_corr_map.mnc 

log "Normalize water..."
mincmath -clobber -quiet -div Met_Maps_SNR_FWHM_CRLB/Water_amp_map.mnc CE_stuff/CorrectionMaps/water_Comb_B1_corr_map.mnc CE_stuff/WREF/Water_amp_map_b1c.mnc &
mincmath -clobber -quiet -div Met_Maps_SNR_FWHM_CRLB/Water_amp_map.mnc CE_stuff/CorrectionMaps/water_Comb_T1_corr_map.mnc CE_stuff/WREF/Water_amp_map_t1c.mnc &
wait

log "Apply T1 and B1 weighting to Cr_O_masked maps..." # omitted: Asp, Ala Cit Tn Cys Try Thr
for metabolite in $metabolites; do
	mincmath -clobber -quiet -div Met_Maps_SNR_FWHM_CRLB/${metabolite}_amp_map.mnc CE_stuff/CorrectionMaps/${metabolite}_Comb_T1_corr_map.mnc CE_stuff/Met_Maps_Corrected/${metabolite}_amp_map_t1c.mnc &
	mincmath -clobber -quiet -div Met_Maps_SNR_FWHM_CRLB/${metabolite}_amp_map.mnc CE_stuff/CorrectionMaps/${metabolite}_Comb_B1_corr_map.mnc CE_stuff/Met_Maps_Corrected/${metabolite}_amp_map_b1c.mnc &
done
wait

log "Ratios to WATER..." # omitted: Asp, Ala Cit Tn Cys Try Thr
for metabolite in $metabolites; do
	mincmath -clobber -quiet -div CE_stuff/Met_Maps_Corrected/${metabolite}_amp_map_t1c.mnc CE_stuff/WREF/Water_amp_map_t1c.mnc CE_stuff/Ratio_to_Water/${metabolite}2W_t1c.mnc &
	mincmath -clobber -quiet -div CE_stuff/Met_Maps_Corrected/${metabolite}_amp_map_b1c.mnc CE_stuff/WREF/Water_amp_map_b1c.mnc CE_stuff/Ratio_to_Water/${metabolite}2W_b1c.mnc &
done
wait

log "Creation of CE maps..."
#" concentration" maps - scale by GM/WM concentration, 1000 for micromol
mincmath -clobber -quiet -mult -const 35.9 Extra/WM_CSI_map.mnc CE_stuff/Concentration_Estimate_Maps_prep/WM_con_map.mnc  #de graaf numbers mol/l #cant find them in d-g?  edden/harris has 36.1
mincmath -clobber -quiet -mult -const 43.3 Extra/GM_CSI_map.mnc CE_stuff/Concentration_Estimate_Maps_prep/GM_con_map.mnc
mincmath -clobber -quiet -add CE_stuff/Concentration_Estimate_Maps_prep/WM_con_map.mnc CE_stuff/Concentration_Estimate_Maps_prep/GM_con_map.mnc CE_stuff/Concentration_Estimate_Maps_prep/Water_con_map.mnc
# x 1000 (conversion to microM), x 345/158 (ADC duration ratio: the signal is proportional to the duration!) 
# Note: this constant scales multiplicatively with the concentration estimates
mincmath -clobber -quiet -mult -const 598   CE_stuff/Concentration_Estimate_Maps_prep/Water_con_map.mnc CE_stuff/Concentration_Estimate_Maps_prep/Water_con_scaling_map_microMpL.mnc 	
mincmath -clobber -quiet -mult -const 59800 CE_stuff/Concentration_Estimate_Maps_prep/Water_con_map.mnc CE_stuff/Concentration_Estimate_Maps_prep/Water_con_scaling_for_MMs.mnc 	
# 1000/1.67 microM and SNR from ADC *100 to be similar to mets. conc unknown!
wait

log "Apply concentration scaling..."
# omitted: Asp, Ala Cit Tn Cys Try Thr
for metabolite in $metabolites; do
	mincmath -clobber -quiet -mult CE_stuff/Concentration_Estimate_Maps_prep/Water_con_scaling_map_microMpL.mnc CE_stuff/Ratio_to_Water/${metabolite}2W_t1c.mnc CE_stuff/Concentration_Estimate_Maps/${metabolite}_con_map_t1c.mnc &
	mincmath -clobber -quiet -mult CE_stuff/Concentration_Estimate_Maps_prep/Water_con_scaling_map_microMpL.mnc CE_stuff/Ratio_to_Water/${metabolite}2W_b1c.mnc CE_stuff/Concentration_Estimate_Maps/${metabolite}_con_map_b1c.mnc &
done
wait

log "Estimate Maps created. Clamping..."
for metabolite in $metabolites; do
	mincmath -clobber -quiet -const2 0 50 -clamp CE_stuff/Concentration_Estimate_Maps/${metabolite}_con_map_t1c.mnc CE_stuff/Concentration_Estimate_Maps/${metabolite}_con_map_t1c_clamped.mnc &
	mincmath -clobber -quiet -const2 0 50 -clamp CE_stuff/Concentration_Estimate_Maps/${metabolite}_con_map_b1c.mnc CE_stuff/Concentration_Estimate_Maps/${metabolite}_con_map_b1c_clamped.mnc &
done
wait

for metabolite in $metabolites; do
	cp CE_stuff/Concentration_Estimate_Maps/${metabolite}_con_map_b1c_clamped.mnc Concentration_Estimate_Maps/${metabolite}_con_map.mnc & 
done
wait

touch Concentration_Estimate_Maps/info.txt 
log "The maps in Concentration_Estimate_Maps/ are B1+ corrected and clamped to 0-50 microM." 
echo "The maps in Concentration_Estimate_Maps/ are B1+ corrected and clamped to 0-50 microM." >> Concentration_Estimate_Maps/info.txt

log "Mapping relative changes between T1c and B1c..."
for metabolite in $metabolites; do
	mincmath -clobber -quiet -div CE_stuff/Concentration_Estimate_Maps/${metabolite}_con_map_b1c.mnc CE_stuff/Concentration_Estimate_Maps/${metabolite}_con_map_t1c.mnc CE_stuff/Concentration_Estimate_Ratio_B1cToT1c/${metabolite}_con_ratio_B1cToT1c.mnc &
done
wait

## Macromolecules (not parameterized)
# log "Repeat this process for macromolecules..."
# mincmath -clobber -quiet -mult -const 0.65 Extra/WM_CSI_map.mnc CE_stuff/WREF/WM_Vcor.mnc
# mincmath -clobber -quiet -mult -const 0.78 Extra/GM_CSI_map.mnc CE_stuff/WREF/GM_Vcor.mnc
# mincmath -clobber -quiet -add CE_stuff/WREF/GM_Vcor.mnc CE_stuff/WREF/WM_Vcor.mnc CE_stuff/WREF/GM_WM_cor.mnc
# mincmath -clobber -quiet -div CE_stuff/WREF/GM_Vcor.mnc CE_stuff/WREF/GM_WM_cor.mnc CE_stuff/WREF/GM_Fcor.mnc
# mincmath -clobber -quiet -div CE_stuff/WREF/WM_Vcor.mnc CE_stuff/WREF/GM_WM_cor.mnc CE_stuff/WREF/WM_Fcor.mnc
# mincmath -clobber -quiet -mult -const 10.51 CE_stuff/WREF/GM_Fcor.mnc CE_stuff/WREF/GM_FTcor.mnc
# mincmath -clobber -quiet -mult -const 8.26 CE_stuff/WREF/WM_Fcor.mnc CE_stuff/WREF/WM_FTcor.mnc
# mincmath -clobber -quiet -add CE_stuff/WREF/WM_FTcor.mnc CE_stuff/WREF/GM_FTcor.mnc CE_stuff/WREF/Correction_Water.mnc
# mincmath -clobber -quiet -mult Orig/Water_amp_map.mnc CE_stuff/WREF/Correction_Water.mnc CE_stuff/WREF/Water_amp_map_t1fc.mnc 	# fc .. fractional correction	# mult with inverse
# mincmath -clobber -quiet -mult -const 1.52 CE_stuff/WREF/WM_Fcor.mnc CE_stuff/T1cor/sMM_WM_FTcor.mnc
# mincmath -clobber -quiet -mult -const 1.54 CE_stuff/WREF/GM_Fcor.mnc CE_stuff/T1cor/sMM_GM_FTcor.mnc
# mincmath -clobber -quiet -add CE_stuff/T1cor/sMM_WM_FTcor.mnc CE_stuff/T1cor/sMM_GM_FTcor.mnc CE_stuff/T1cor/sMM_T1_Correction.mnc
# mincmath -clobber -quiet -mult Met_Maps_SNR_FWHM_CRLB/MM_mea_amp_map.mnc CE_stuff/T1cor/sMM_T1_Correction.mnc CE_stuff/Met_Maps_Corrected/MM_mea_amp_map_t1c.mnc 		# here: "map x CorrMap^(-1)" instead of "map / CorrMap"
# mincmath -clobber -quiet -div CE_stuff/Met_Maps_Corrected/MM_mea_amp_map.mnc CE_stuff/WREF/Water_amp_map_t1fc.mnc CE_stuff/Ratio_to_Water/sMM2W.mnc
# mincmath -clobber -quiet -mult CE_stuff/Concentration_Estimate_Maps_prep/Water_con_scaling_for_MMs.mnc CE_stuff/Ratio_to_Water/sMM2W.mnc Concentration_Estimate_Maps/MM_mea_con_map.mnc
# mincmath -clobber -quiet -const2 0 50 -clamp Concentration_Estimate_Maps/MM_mea_con_map.mnc Concentration_Estimate_Maps/MM_mea_con_map.mnc


echo -e "CE calculation completed!\n"
