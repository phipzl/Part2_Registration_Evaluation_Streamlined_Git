####TODO:
###  gly - even lower should be far less in wm? GABA - any T1 and concentration knowledge beyond guesses? research!

echo "WATER REFERENCE preparation"

cd ${out_dir}/maps/

rm -R -f ./WREF
mkdir WREF

rm -R -f ./T1cor
mkdir T1cor

rm -R -f ./Met_Maps_m_t1c
mkdir Met_Maps_m_t1c

rm -R -f ./Ratio_to_Water
mkdir Ratio_to_Water

rm -R -f ./Concentration_Estimate_Maps
mkdir Concentration_Estimate_Maps

rm -R -f ./Concentration_Estimate_Maps_prep
mkdir Concentration_Estimate_Maps_prep

rm -R -f ./Concentration_Estimate_Maps_clamped
mkdir Concentration_Estimate_Maps_clamped



#mincmath -clobber -mult -const 0.121 Extra/WM_CSI_map.mnc Segmentation/WM_T1cor.mnc
#mincmath -clobber -mult -const 0.095 Extra/GM_CSI_map.mnc Segmentation/GM_T1cor.mnc

#mincmath -clobber -add Segmentation/GM_T1cor.mnc Segmentation/WM_T1cor.mnc Segmentation/Water_weighting.mnc &

#mincmath -clobber -mult Orig/Water_amp_map.mnc Segmentation/Water_weighting.mnc Segmentation/Water_amp_map_t1c.mnc &

### simulated t1
#mincmath -clobber -mult -const 1550 Extra/WM_CSI_map.mnc Segmentation/WM_T1_calc.mnc
#mincmath -clobber -mult -const 2000 Extra/GM_CSI_map.mnc Segmentation/GM_T1_calc.mnc
#mincmath -clobber -add Segmentation/WM_T1_calc.mnc Segmentation/GM_T1_calc.mnc Segmentation/T1_calculated.mnc &

####dump
#mincmath -clobber -mult Orig/Water_amp_map.mnc Extra/WM_CSI_map.mnc Segmentation/W_WM_fraction.mnc
#mincmath -clobber -mult Orig/Water_amp_map.mnc Extra/GM_CSI_map.mnc Segmentation/W_GM_fraction.mnc


#mincmath -clobber -invert -const -200 Segmentation/T1map_resampled.mnc Segmentation/T1_inverted.mnc
#mincmath -clobber -exp Segmentation/T1_inverted.mnc Segmentation/T1_i_e.mnc
#mincmath -clobber -const -1 -mult Segmentation/T1_i_e.mnc Segmentation/T1_i_e_n.mnc
#mincmath -clobber -const 1 -add Segmentation/T1_i_e_n.mnc Segmentation/T1_corr_voxelwise.mnc
#mincmath -clobber -invert Segmentation/T1_corr_voxelwise.mnc Segmentation/T1_corr_voxelwise_inverted.mnc
#mincmath -clobber -mult Segmentation/T1_corr_voxelwise_inverted.mnc mask.mnc Segmentation/T1_corr_voxelwise_inverted_masked.mnc

#mincmath -clobber -mult Orig/Water_amp_map.mnc Segmentation/T1_corr_voxelwise_inverted_masked.mnc Segmentation/Water_amp_map_t1c_vw.mnc &


#####USED: genau nach gasparovic

mincmath -clobber -mult -const 0.65 Extra/WM_CSI_map.mnc WREF/WM_Vcor.mnc
mincmath -clobber -mult -const 0.78 Extra/GM_CSI_map.mnc WREF/GM_Vcor.mnc
mincmath -clobber -add WREF/GM_Vcor.mnc WREF/WM_Vcor.mnc WREF/GM_WM_cor.mnc

mincmath -clobber -div WREF/GM_Vcor.mnc WREF/GM_WM_cor.mnc WREF/GM_Fcor.mnc
mincmath -clobber -div WREF/WM_Vcor.mnc WREF/GM_WM_cor.mnc WREF/WM_Fcor.mnc

mincmath -clobber -mult -const 10.51 WREF/GM_Fcor.mnc WREF/GM_FTcor.mnc
mincmath -clobber -mult -const 8.26 WREF/WM_Fcor.mnc WREF/WM_FTcor.mnc
mincmath -clobber -add WREF/WM_FTcor.mnc WREF/GM_FTcor.mnc WREF/Correction_Water.mnc
mincmath -clobber -mult Orig/Water_amp_map.mnc WREF/Correction_Water.mnc WREF/Water_amp_map_t1fc.mnc 


#mincmath -clobber -div Met_Maps_Cr_O_masked/NAAG_amp_map.mnc WREF/Water_amp_map_t1fc.mnc WREF/NAAG2W.mnc
#mincmath -clobber -div Met_Maps_Cr_O_masked/Glu_amp_map.mnc WREF/Water_amp_map_t1fc.mnc WREF/Glu2W.mnc



echo "T1 weighting!"

####test metabolite- glutamate

## use WREF/GM_Fcor.mnc and WREF/WM_Fcor.mnc from above!

##average t1 form resonances for NAA
mincmath -clobber -mult -const 3.96 WREF/WM_Fcor.mnc T1cor/NAA_WM_FTcor.mnc
mincmath -clobber -mult -const 3.94 WREF/GM_Fcor.mnc T1cor/NAA_GM_FTcor.mnc
mincmath -clobber -add T1cor/NAA_WM_FTcor.mnc T1cor/NAA_GM_FTcor.mnc T1cor/NAA_T1_Correction.mnc
mincmath -clobber -mult Met_Maps_Cr_O_masked/NAA_amp_map.mnc T1cor/NAA_T1_Correction.mnc Met_Maps_m_t1c/NAA_amp_map.mnc

mincmath -clobber -mult -const 2.63 WREF/WM_Fcor.mnc T1cor/NAAG_WM_FTcor.mnc
mincmath -clobber -mult -const 3.22 WREF/GM_Fcor.mnc T1cor/NAAG_GM_FTcor.mnc
mincmath -clobber -add T1cor/NAAG_WM_FTcor.mnc T1cor/NAAG_GM_FTcor.mnc T1cor/NAAG_T1_Correction.mnc
mincmath -clobber -mult Met_Maps_Cr_O_masked/NAAG_amp_map.mnc T1cor/NAAG_T1_Correction.mnc Met_Maps_m_t1c/NAAG_amp_map.mnc

mincmath -clobber -mult -const 4.41 WREF/WM_Fcor.mnc T1cor/Glu_WM_FTcor.mnc
mincmath -clobber -mult -const 4.10 WREF/GM_Fcor.mnc T1cor/Glu_GM_FTcor.mnc
mincmath -clobber -add T1cor/Glu_WM_FTcor.mnc T1cor/Glu_GM_FTcor.mnc T1cor/Glu_T1_Correction.mnc
mincmath -clobber -mult Met_Maps_Cr_O_masked/Glu_amp_map.mnc T1cor/Glu_T1_Correction.mnc Met_Maps_m_t1c/Glu_amp_map.mnc

mincmath -clobber -mult -const 4.39 WREF/WM_Fcor.mnc T1cor/Gln_WM_FTcor.mnc
mincmath -clobber -mult -const 4.17 WREF/GM_Fcor.mnc T1cor/Gln_GM_FTcor.mnc
mincmath -clobber -add T1cor/Gln_WM_FTcor.mnc T1cor/Gln_GM_FTcor.mnc T1cor/Gln_T1_Correction.mnc
mincmath -clobber -mult Met_Maps_Cr_O_masked/Gln_amp_map.mnc T1cor/Gln_T1_Correction.mnc Met_Maps_m_t1c/Gln_amp_map.mnc


##average t1 form resonances for cr ---> currently only the 3ppm res!
mincmath -clobber -mult -const 4.48 WREF/WM_Fcor.mnc T1cor/Cr_WM_FTcor.mnc
mincmath -clobber -mult -const 4.39 WREF/GM_Fcor.mnc T1cor/Cr_GM_FTcor.mnc
mincmath -clobber -add T1cor/Cr_WM_FTcor.mnc T1cor/Cr_GM_FTcor.mnc T1cor/Cr_T1_Correction.mnc
mincmath -clobber -mult Met_Maps_Cr_O_masked/Cr+PCr_amp_map.mnc T1cor/Cr_T1_Correction.mnc Met_Maps_m_t1c/Cr+PCr_amp_map.mnc

mincmath -clobber -mult -const 3.88 WREF/WM_Fcor.mnc T1cor/Cho_WM_FTcor.mnc
mincmath -clobber -mult -const 3.46 WREF/GM_Fcor.mnc T1cor/Cho_GM_FTcor.mnc
mincmath -clobber -add T1cor/Cho_WM_FTcor.mnc T1cor/Cho_GM_FTcor.mnc T1cor/Cho_T1_Correction.mnc
mincmath -clobber -mult Met_Maps_Cr_O_masked/GPC+PCh_amp_map.mnc T1cor/Cho_T1_Correction.mnc Met_Maps_m_t1c/GPC+PCh_amp_map.mnc

mincmath -clobber -mult -const 3.88 WREF/WM_Fcor.mnc T1cor/Cho_WM_FTcor.mnc
mincmath -clobber -mult -const 3.46 WREF/GM_Fcor.mnc T1cor/Cho_GM_FTcor.mnc
mincmath -clobber -add T1cor/Cho_WM_FTcor.mnc T1cor/Cho_GM_FTcor.mnc T1cor/Cho_T1_Correction.mnc
mincmath -clobber -mult Met_Maps_Cr_O_masked/GPC+PCh_amp_map.mnc T1cor/Cho_T1_Correction.mnc Met_Maps_m_t1c/GPC+PCh_amp_map.mnc

mincmath -clobber -mult -const 3.18 WREF/WM_Fcor.mnc T1cor/Ins_WM_FTcor.mnc
mincmath -clobber -mult -const 3.73 WREF/GM_Fcor.mnc T1cor/Ins_GM_FTcor.mnc
mincmath -clobber -add T1cor/Ins_WM_FTcor.mnc T1cor/Ins_GM_FTcor.mnc T1cor/Ins_T1_Correction.mnc
mincmath -clobber -mult Met_Maps_Cr_O_masked/Ins_amp_map.mnc T1cor/Ins_T1_Correction.mnc Met_Maps_m_t1c/Ins_amp_map.mnc

mincmath -clobber -mult -const 3.64 WREF/WM_Fcor.mnc T1cor/Gly_WM_FTcor.mnc
mincmath -clobber -mult -const 3.64 WREF/GM_Fcor.mnc T1cor/Gly_GM_FTcor.mnc
mincmath -clobber -add T1cor/Gly_WM_FTcor.mnc T1cor/Gly_GM_FTcor.mnc T1cor/Gly_T1_Correction.mnc
mincmath -clobber -mult Met_Maps_Cr_O_masked/Gly_amp_map.mnc T1cor/Gly_T1_Correction.mnc Met_Maps_m_t1c/Gly_amp_map.mnc

mincmath -clobber -mult -const 2.76 WREF/WM_Fcor.mnc T1cor/Asp_WM_FTcor.mnc
mincmath -clobber -mult -const 2.76 WREF/GM_Fcor.mnc T1cor/Asp_GM_FTcor.mnc
mincmath -clobber -add T1cor/Asp_WM_FTcor.mnc T1cor/Asp_GM_FTcor.mnc T1cor/Asp_T1_Correction.mnc
mincmath -clobber -mult Met_Maps_Cr_O_masked/Asp_amp_map.mnc T1cor/Asp_T1_Correction.mnc Met_Maps_m_t1c/Asp_amp_map.mnc

mincmath -clobber -mult -const 5.16 WREF/WM_Fcor.mnc T1cor/Tau_WM_FTcor.mnc
mincmath -clobber -mult -const 5.30 WREF/GM_Fcor.mnc T1cor/Tau_GM_FTcor.mnc
mincmath -clobber -add T1cor/Tau_WM_FTcor.mnc T1cor/Tau_GM_FTcor.mnc T1cor/Tau_T1_Correction.mnc
mincmath -clobber -mult Met_Maps_Cr_O_masked/Tau_amp_map.mnc T1cor/Tau_T1_Correction.mnc Met_Maps_m_t1c/Tau_amp_map.mnc

mincmath -clobber -mult -const 2.89 WREF/WM_Fcor.mnc T1cor/GSH_WM_FTcor.mnc
mincmath -clobber -mult -const 3.07 WREF/GM_Fcor.mnc T1cor/GSH_GM_FTcor.mnc
mincmath -clobber -add T1cor/GSH_WM_FTcor.mnc T1cor/GSH_GM_FTcor.mnc T1cor/GSH_T1_Correction.mnc
mincmath -clobber -mult Met_Maps_Cr_O_masked/GSH_amp_map.mnc T1cor/GSH_T1_Correction.mnc Met_Maps_m_t1c/GSH_amp_map.mnc

mincmath -clobber -mult -const 3.20 WREF/WM_Fcor.mnc T1cor/GABA_WM_FTcor.mnc
mincmath -clobber -mult -const 3.20 WREF/GM_Fcor.mnc T1cor/GABA_GM_FTcor.mnc
mincmath -clobber -add T1cor/GABA_WM_FTcor.mnc T1cor/GABA_GM_FTcor.mnc T1cor/GABA_T1_Correction.mnc
mincmath -clobber -mult Met_Maps_Cr_O_masked/GABA_amp_map.mnc T1cor/GABA_T1_Correction.mnc Met_Maps_m_t1c/GABA_amp_map.mnc


##Estimated ones!
#av 3.64 b/c unknown
mincmath -clobber -mult -const 3.64 WREF/WM_Fcor.mnc T1cor/Estimator_WM_FTcor.mnc
mincmath -clobber -mult -const 3.64 WREF/GM_Fcor.mnc T1cor/Estimator_GM_FTcor.mnc
mincmath -clobber -add T1cor/Estimator_WM_FTcor.mnc T1cor/Estimator_GM_FTcor.mnc T1cor/Estimator_T1_Correction.mnc

mincmath -clobber -mult Met_Maps_Cr_O_masked/Ala_amp_map.mnc T1cor/Estimator_T1_Correction.mnc Met_Maps_m_t1c/Ala_amp_map.mnc
mincmath -clobber -mult Met_Maps_Cr_O_masked/Cit_amp_map.mnc T1cor/Estimator_T1_Correction.mnc Met_Maps_m_t1c/Cit_amp_map.mnc
mincmath -clobber -mult Met_Maps_Cr_O_masked/Ctn_amp_map.mnc T1cor/Estimator_T1_Correction.mnc Met_Maps_m_t1c/Ctn_amp_map.mnc
mincmath -clobber -mult Met_Maps_Cr_O_masked/Cys_amp_map.mnc T1cor/Estimator_T1_Correction.mnc Met_Maps_m_t1c/Cys_amp_map.mnc
mincmath -clobber -mult Met_Maps_Cr_O_masked/Ser_amp_map.mnc T1cor/Estimator_T1_Correction.mnc Met_Maps_m_t1c/Ser_amp_map.mnc
mincmath -clobber -mult Met_Maps_Cr_O_masked/Try_amp_map.mnc T1cor/Estimator_T1_Correction.mnc Met_Maps_m_t1c/Try_amp_map.mnc
mincmath -clobber -mult Met_Maps_Cr_O_masked/Thr_amp_map.mnc T1cor/Estimator_T1_Correction.mnc Met_Maps_m_t1c/Thr_amp_map.mnc

######MMs

mincmath -clobber -mult -const 1.52 WREF/WM_Fcor.mnc T1cor/sMM_WM_FTcor.mnc
mincmath -clobber -mult -const 1.54 WREF/GM_Fcor.mnc T1cor/sMM_GM_FTcor.mnc
mincmath -clobber -add T1cor/sMM_WM_FTcor.mnc T1cor/sMM_GM_FTcor.mnc T1cor/sMM_T1_Correction.mnc
mincmath -clobber -mult Met_Maps_Cr_O_masked/MM_mea_amp_map.mnc T1cor/sMM_T1_Correction.mnc Met_Maps_m_t1c/MM_mea_amp_map.mnc

##pMMs too!
#mincmath -clobber -mult -const 1.52 WREF/WM_Fcor.mnc T1cor/pMM_WM_FTcor.mnc
#mincmath -clobber -mult -const 1.54 WREF/GM_Fcor.mnc T1cor/pMM_GM_FTcor.mnc
#mincmath -clobber -add T1cor/pMM_WM_FTcor.mnc T1cor/pMM_GM_FTcor.mnc T1cor/pMM_T1_Correction.mnc
#mincmath -clobber -mult Met_Maps_Cr_O_masked/MM_0_9_amp_map.mnc T1cor/pMM_T1_Correction.mnc Met_Maps_m_t1c/MM_0_9_amp_map.mnc
#mincmath -clobber -mult Met_Maps_Cr_O_masked/MM_1_2_amp_map.mnc T1cor/pMM_T1_Correction.mnc Met_Maps_m_t1c/MM_1_2_amp_map.mnc
#mincmath -clobber -mult Met_Maps_Cr_O_masked/MM_1_4_amp_map.mnc T1cor/pMM_T1_Correction.mnc Met_Maps_m_t1c/MM_1_4_amp_map.mnc
#mincmath -clobber -mult Met_Maps_Cr_O_masked/MM_1_6_amp_map.mnc T1cor/pMM_T1_Correction.mnc Met_Maps_m_t1c/MM_1_6_amp_map.mnc
#mincmath -clobber -mult Met_Maps_Cr_O_masked/MM_2_0_amp_map.mnc T1cor/pMM_T1_Correction.mnc Met_Maps_m_t1c/MM_2_0_amp_map.mnc
#mincmath -clobber -mult Met_Maps_Cr_O_masked/MM_2_2_amp_map.mnc T1cor/pMM_T1_Correction.mnc Met_Maps_m_t1c/MM_2_2_amp_map.mnc
#mincmath -clobber -mult Met_Maps_Cr_O_masked/MM_2_9_amp_map.mnc T1cor/pMM_T1_Correction.mnc Met_Maps_m_t1c/MM_2_9_amp_map.mnc
#mincmath -clobber -mult Met_Maps_Cr_O_masked/MM_3_2_amp_map.mnc T1cor/pMM_T1_Correction.mnc Met_Maps_m_t1c/MM_3_2_amp_map.mnc
#mincmath -clobber -mult Met_Maps_Cr_O_masked/MM_3_7_amp_map.mnc T1cor/pMM_T1_Correction.mnc Met_Maps_m_t1c/MM_3_7_amp_map.mnc

echo "Ratios to WATER"

### ratios to water
mincmath -clobber -div Met_Maps_m_t1c/NAA_amp_map.mnc WREF/Water_amp_map_t1fc.mnc Ratio_to_Water/NAA2W.mnc
mincmath -clobber -div Met_Maps_m_t1c/NAAG_amp_map.mnc WREF/Water_amp_map_t1fc.mnc Ratio_to_Water/NAAG2W.mnc
mincmath -clobber -div Met_Maps_m_t1c/Glu_amp_map.mnc WREF/Water_amp_map_t1fc.mnc Ratio_to_Water/Glu2W.mnc
mincmath -clobber -div Met_Maps_m_t1c/Gln_amp_map.mnc WREF/Water_amp_map_t1fc.mnc Ratio_to_Water/Gln2W.mnc

mincmath -clobber -div Met_Maps_m_t1c/Cr+PCr_amp_map.mnc WREF/Water_amp_map_t1fc.mnc Ratio_to_Water/Cr+PCr2W.mnc
mincmath -clobber -div Met_Maps_m_t1c/GPC+PCh_amp_map.mnc WREF/Water_amp_map_t1fc.mnc Ratio_to_Water/GPC+PCh2W.mnc

mincmath -clobber -div Met_Maps_m_t1c/Ins_amp_map.mnc WREF/Water_amp_map_t1fc.mnc Ratio_to_Water/Ins2W.mnc
mincmath -clobber -div Met_Maps_m_t1c/Gly_amp_map.mnc WREF/Water_amp_map_t1fc.mnc Ratio_to_Water/Gly2W.mnc
mincmath -clobber -div Met_Maps_m_t1c/Asp_amp_map.mnc WREF/Water_amp_map_t1fc.mnc Ratio_to_Water/Asp2W.mnc
mincmath -clobber -div Met_Maps_m_t1c/Tau_amp_map.mnc WREF/Water_amp_map_t1fc.mnc Ratio_to_Water/Tau2W.mnc
mincmath -clobber -div Met_Maps_m_t1c/GSH_amp_map.mnc WREF/Water_amp_map_t1fc.mnc Ratio_to_Water/GSH2W.mnc
mincmath -clobber -div Met_Maps_m_t1c/GABA_amp_map.mnc WREF/Water_amp_map_t1fc.mnc Ratio_to_Water/GABA2W.mnc

mincmath -clobber -div Met_Maps_m_t1c/Ala_amp_map.mnc WREF/Water_amp_map_t1fc.mnc Ratio_to_Water/Ala2W.mnc
mincmath -clobber -div Met_Maps_m_t1c/Cit_amp_map.mnc WREF/Water_amp_map_t1fc.mnc Ratio_to_Water/Cit2W.mnc
mincmath -clobber -div Met_Maps_m_t1c/Ctn_amp_map.mnc WREF/Water_amp_map_t1fc.mnc Ratio_to_Water/Ctn2W.mnc
mincmath -clobber -div Met_Maps_m_t1c/Cys_amp_map.mnc WREF/Water_amp_map_t1fc.mnc Ratio_to_Water/Cys2W.mnc
mincmath -clobber -div Met_Maps_m_t1c/Ser_amp_map.mnc WREF/Water_amp_map_t1fc.mnc Ratio_to_Water/Ser2W.mnc
mincmath -clobber -div Met_Maps_m_t1c/Try_amp_map.mnc WREF/Water_amp_map_t1fc.mnc Ratio_to_Water/Try2W.mnc
mincmath -clobber -div Met_Maps_m_t1c/Thr_amp_map.mnc WREF/Water_amp_map_t1fc.mnc Ratio_to_Water/Thr2W.mnc

###sMM
mincmath -clobber -div Met_Maps_m_t1c/MM_mea_amp_map.mnc WREF/Water_amp_map_t1fc.mnc Ratio_to_Water/sMM2W.mnc

###pMM
#mincmath -clobber -div Met_Maps_m_t1c/MM_0_9_amp_map.mnc WREF/Water_amp_map_t1fc.mnc Ratio_to_Water/MM_0_9_2W.mnc
#mincmath -clobber -div Met_Maps_m_t1c/MM_1_2_amp_map.mnc WREF/Water_amp_map_t1fc.mnc Ratio_to_Water/MM_1_2_2W.mnc
#mincmath -clobber -div Met_Maps_m_t1c/MM_1_4_amp_map.mnc WREF/Water_amp_map_t1fc.mnc Ratio_to_Water/MM_1_4_2W.mnc
#mincmath -clobber -div Met_Maps_m_t1c/MM_1_6_amp_map.mnc WREF/Water_amp_map_t1fc.mnc Ratio_to_Water/MM_1_6_2W.mnc
#mincmath -clobber -div Met_Maps_m_t1c/MM_2_0_amp_map.mnc WREF/Water_amp_map_t1fc.mnc Ratio_to_Water/MM_2_0_2W.mnc
#mincmath -clobber -div Met_Maps_m_t1c/MM_2_2_amp_map.mnc WREF/Water_amp_map_t1fc.mnc Ratio_to_Water/MM_2_2_2W.mnc
#mincmath -clobber -div Met_Maps_m_t1c/MM_2_9_amp_map.mnc WREF/Water_amp_map_t1fc.mnc Ratio_to_Water/MM_2_9_2W.mnc
#mincmath -clobber -div Met_Maps_m_t1c/MM_3_2_amp_map.mnc WREF/Water_amp_map_t1fc.mnc Ratio_to_Water/MM_3_2_2W.mnc
#mincmath -clobber -div Met_Maps_m_t1c/MM_3_7_amp_map.mnc WREF/Water_amp_map_t1fc.mnc Ratio_to_Water/MM_3_7_2W.mnc

echo "Crescendo: Creation of estimated Metabolite Maps!"

####"concentration" maps - scale by GM/WM concentration, 1000 for micromol

mincmath -clobber -mult -const 35.9 Extra/WM_CSI_map.mnc Concentration_Estimate_Maps_prep/WM_con_map.mnc  #de graaf numbers mol/l #cant find them in d-g?  edden/harris has 36.1
mincmath -clobber -mult -const 43.3 Extra/GM_CSI_map.mnc Concentration_Estimate_Maps_prep/GM_con_map.mnc
mincmath -clobber -add Concentration_Estimate_Maps_prep/WM_con_map.mnc Concentration_Estimate_Maps_prep/GM_con_map.mnc Concentration_Estimate_Maps_prep/Water_con_map.mnc
mincmath -clobber -mult -const 597 Concentration_Estimate_Maps_prep/Water_con_map.mnc Concentration_Estimate_Maps/Water_con_scaling_map_microMpL.mnc # 1000/1.67 microM and SNR from ADC
mincmath -clobber -mult -const 59700 Concentration_Estimate_Maps_prep/Water_con_map.mnc Concentration_Estimate_Maps/Water_con_scaling_for_MMs.mnc # 1000/1.67 microM and SNR from ADC *100 to be similar to mets. conc unknown!

mincmath -clobber -mult Concentration_Estimate_Maps/Water_con_scaling_map_microMpL.mnc Ratio_to_Water/NAA2W.mnc Concentration_Estimate_Maps/NAA_con_map.mnc
mincmath -clobber -mult Concentration_Estimate_Maps/Water_con_scaling_map_microMpL.mnc Ratio_to_Water/NAAG2W.mnc Concentration_Estimate_Maps/NAAG_con_map.mnc
mincmath -clobber -mult Concentration_Estimate_Maps/Water_con_scaling_map_microMpL.mnc Ratio_to_Water/Glu2W.mnc Concentration_Estimate_Maps/Glu_con_map.mnc
mincmath -clobber -mult Concentration_Estimate_Maps/Water_con_scaling_map_microMpL.mnc Ratio_to_Water/Gln2W.mnc Concentration_Estimate_Maps/Gln_con_map.mnc

mincmath -clobber -mult Concentration_Estimate_Maps/Water_con_scaling_map_microMpL.mnc Ratio_to_Water/Cr+PCr2W.mnc Concentration_Estimate_Maps/Cr+PCr_con_map.mnc
mincmath -clobber -mult Concentration_Estimate_Maps/Water_con_scaling_map_microMpL.mnc Ratio_to_Water/GPC+PCh2W.mnc Concentration_Estimate_Maps/GPC+PCh_con_map.mnc

mincmath -clobber -mult Concentration_Estimate_Maps/Water_con_scaling_map_microMpL.mnc Ratio_to_Water/Ins2W.mnc Concentration_Estimate_Maps/Ins_con_map.mnc
mincmath -clobber -mult Concentration_Estimate_Maps/Water_con_scaling_map_microMpL.mnc Ratio_to_Water/Gly2W.mnc Concentration_Estimate_Maps/Gly_con_map.mnc
mincmath -clobber -mult Concentration_Estimate_Maps/Water_con_scaling_map_microMpL.mnc Ratio_to_Water/Asp2W.mnc Concentration_Estimate_Maps/Asp_con_map.mnc
mincmath -clobber -mult Concentration_Estimate_Maps/Water_con_scaling_map_microMpL.mnc Ratio_to_Water/Tau2W.mnc Concentration_Estimate_Maps/Tau_con_map.mnc
mincmath -clobber -mult Concentration_Estimate_Maps/Water_con_scaling_map_microMpL.mnc Ratio_to_Water/GSH2W.mnc Concentration_Estimate_Maps/GSH_con_map.mnc
mincmath -clobber -mult Concentration_Estimate_Maps/Water_con_scaling_map_microMpL.mnc Ratio_to_Water/GABA2W.mnc Concentration_Estimate_Maps/GABA_con_map.mnc

mincmath -clobber -mult Concentration_Estimate_Maps/Water_con_scaling_map_microMpL.mnc Ratio_to_Water/Ala2W.mnc Concentration_Estimate_Maps/Ala_con_map.mnc
mincmath -clobber -mult Concentration_Estimate_Maps/Water_con_scaling_map_microMpL.mnc Ratio_to_Water/Cit2W.mnc Concentration_Estimate_Maps/Cit_con_map.mnc
mincmath -clobber -mult Concentration_Estimate_Maps/Water_con_scaling_map_microMpL.mnc Ratio_to_Water/Cys2W.mnc Concentration_Estimate_Maps/Cys_con_map.mnc
mincmath -clobber -mult Concentration_Estimate_Maps/Water_con_scaling_map_microMpL.mnc Ratio_to_Water/Ctn2W.mnc Concentration_Estimate_Maps/Ctn_con_map.mnc
mincmath -clobber -mult Concentration_Estimate_Maps/Water_con_scaling_map_microMpL.mnc Ratio_to_Water/Ser2W.mnc Concentration_Estimate_Maps/Ser_con_map.mnc
mincmath -clobber -mult Concentration_Estimate_Maps/Water_con_scaling_map_microMpL.mnc Ratio_to_Water/Try2W.mnc Concentration_Estimate_Maps/Try_con_map.mnc
mincmath -clobber -mult Concentration_Estimate_Maps/Water_con_scaling_map_microMpL.mnc Ratio_to_Water/Thr2W.mnc Concentration_Estimate_Maps/Thr_con_map.mnc

#sMMs
mincmath -clobber -mult Concentration_Estimate_Maps/Water_con_scaling_for_MMs Ratio_to_Water/sMM2W.mnc Concentration_Estimate_Maps/MM_mea_con_map.mnc
#pMMs
mincmath -clobber -mult Concentration_Estimate_Maps/Water_con_scaling_for_MMs.mnc Ratio_to_Water/MM_0_9_2W.mnc Concentration_Estimate_Maps/MM_0_9_con_map.mnc
mincmath -clobber -mult Concentration_Estimate_Maps/Water_con_scaling_for_MMs.mnc Ratio_to_Water/MM_1_2_2W.mnc Concentration_Estimate_Maps/MM_1_2_con_map.mnc
mincmath -clobber -mult Concentration_Estimate_Maps/Water_con_scaling_for_MMs.mnc Ratio_to_Water/MM_1_4_2W.mnc Concentration_Estimate_Maps/MM_1_4_con_map.mnc
mincmath -clobber -mult Concentration_Estimate_Maps/Water_con_scaling_for_MMs.mnc Ratio_to_Water/MM_1_6_2W.mnc Concentration_Estimate_Maps/MM_1_6_con_map.mnc
mincmath -clobber -mult Concentration_Estimate_Maps/Water_con_scaling_for_MMs.mnc Ratio_to_Water/MM_2_0_2W.mnc Concentration_Estimate_Maps/MM_2_0_con_map.mnc
mincmath -clobber -mult Concentration_Estimate_Maps/Water_con_scaling_for_MMs.mnc Ratio_to_Water/MM_2_2_2W.mnc Concentration_Estimate_Maps/MM_2_2_con_map.mnc
mincmath -clobber -mult Concentration_Estimate_Maps/Water_con_scaling_for_MMs.mnc Ratio_to_Water/MM_2_9_2W.mnc Concentration_Estimate_Maps/MM_2_9_con_map.mnc
mincmath -clobber -mult Concentration_Estimate_Maps/Water_con_scaling_for_MMs.mnc Ratio_to_Water/MM_3_2_2W.mnc Concentration_Estimate_Maps/MM_3_2_con_map.mnc
mincmath -clobber -mult Concentration_Estimate_Maps/Water_con_scaling_for_MMs.mnc Ratio_to_Water/MM_3_7_2W.mnc Concentration_Estimate_Maps/MM_3_7_con_map.mnc

echo "Estimate Maps: Done!"
echo "Now Needed: Clamping!"

mincmath -clobber -const2 0 50 -clamp Concentration_Estimate_Maps/NAA_con_map.mnc Concentration_Estimate_Maps_clamped/NAA_con_map.mnc
mincmath -clobber -const2 0 50 -clamp Concentration_Estimate_Maps/NAAG_con_map.mnc Concentration_Estimate_Maps_clamped/NAAG_con_map.mnc
mincmath -clobber -const2 0 50 -clamp Concentration_Estimate_Maps/Glu_con_map.mnc Concentration_Estimate_Maps_clamped/Glu_con_map.mnc
mincmath -clobber -const2 0 50 -clamp Concentration_Estimate_Maps/Gln_con_map.mnc Concentration_Estimate_Maps_clamped/Gln_con_map.mnc

mincmath -clobber -const2 0 50 -clamp Concentration_Estimate_Maps/Cr+PCr_con_map.mnc Concentration_Estimate_Maps_clamped/Cr+PCr_con_map.mnc
mincmath -clobber -const2 0 50 -clamp Concentration_Estimate_Maps/GPC+PCh_con_map.mnc Concentration_Estimate_Maps_clamped/GPC+PCh_con_map.mnc

mincmath -clobber -const2 0 50 -clamp Concentration_Estimate_Maps/Ins_con_map.mnc Concentration_Estimate_Maps_clamped/Ins_con_map.mnc
mincmath -clobber -const2 0 50 -clamp Concentration_Estimate_Maps/Gly_con_map.mnc Concentration_Estimate_Maps_clamped/Gly_con_map.mnc
mincmath -clobber -const2 0 50 -clamp Concentration_Estimate_Maps/Asp_con_map.mnc Concentration_Estimate_Maps_clamped/Asp_con_map.mnc
mincmath -clobber -const2 0 50 -clamp Concentration_Estimate_Maps/Tau_con_map.mnc Concentration_Estimate_Maps_clamped/Tau_con_map.mnc
mincmath -clobber -const2 0 50 -clamp Concentration_Estimate_Maps/GSH_con_map.mnc Concentration_Estimate_Maps_clamped/GSH_con_map.mnc
mincmath -clobber -const2 0 50 -clamp Concentration_Estimate_Maps/GABA_con_map.mnc Concentration_Estimate_Maps_clamped/GABA_con_map.mnc

mincmath -clobber -const2 0 50 -clamp Concentration_Estimate_Maps/Ala_con_map.mnc Concentration_Estimate_Maps_clamped/Ala_con_map.mnc
mincmath -clobber -const2 0 50 -clamp Concentration_Estimate_Maps/Cit_con_map.mnc Concentration_Estimate_Maps_clamped/Cit_con_map.mnc
mincmath -clobber -const2 0 50 -clamp Concentration_Estimate_Maps/Cys_con_map.mnc Concentration_Estimate_Maps_clamped/Cys_con_map.mnc
mincmath -clobber -const2 0 50 -clamp Concentration_Estimate_Maps/Ctn_con_map.mnc Concentration_Estimate_Maps_clamped/Ctn_con_map.mnc
mincmath -clobber -const2 0 50 -clamp Concentration_Estimate_Maps/Ser_con_map.mnc Concentration_Estimate_Maps_clamped/Ser_con_map.mnc
mincmath -clobber -const2 0 50 -clamp Concentration_Estimate_Maps/Try_con_map.mnc Concentration_Estimate_Maps_clamped/Try_con_map.mnc
mincmath -clobber -const2 0 50 -clamp Concentration_Estimate_Maps/Thr_con_map.mnc Concentration_Estimate_Maps_clamped/Thr_con_map.mnc
#sMMs
mincmath -clobber -const2 0 50 -clamp Concentration_Estimate_Maps/MM_mea_con_map.mnc Concentration_Estimate_Maps_clamped/MM_mea_con_map.mnc
#pMMs
mincmath -clobber -const2 0 50 -clamp Concentration_Estimate_Maps/MM_0_9_con_map.mnc Concentration_Estimate_Maps_clamped/MM_0_9_con_map.mnc
mincmath -clobber -const2 0 50 -clamp Concentration_Estimate_Maps/MM_1_2_con_map.mnc Concentration_Estimate_Maps_clamped/MM_1_2_con_map.mnc
mincmath -clobber -const2 0 50 -clamp Concentration_Estimate_Maps/MM_1_4_con_map.mnc Concentration_Estimate_Maps_clamped/MM_1_4_con_map.mnc
mincmath -clobber -const2 0 50 -clamp Concentration_Estimate_Maps/MM_1_6_con_map.mnc Concentration_Estimate_Maps_clamped/MM_1_6_con_map.mnc
mincmath -clobber -const2 0 50 -clamp Concentration_Estimate_Maps/MM_2_0_con_map.mnc Concentration_Estimate_Maps_clamped/MM_2_0_con_map.mnc
mincmath -clobber -const2 0 50 -clamp Concentration_Estimate_Maps/MM_2_2_con_map.mnc Concentration_Estimate_Maps_clamped/MM_2_2_con_map.mnc
mincmath -clobber -const2 0 50 -clamp Concentration_Estimate_Maps/MM_2_9_con_map.mnc Concentration_Estimate_Maps_clamped/MM_2_9_con_map.mnc
mincmath -clobber -const2 0 50 -clamp Concentration_Estimate_Maps/MM_3_2_con_map.mnc Concentration_Estimate_Maps_clamped/MM_3_2_con_map.mnc
mincmath -clobber -const2 0 50 -clamp Concentration_Estimate_Maps/MM_3_7_con_map.mnc Concentration_Estimate_Maps_clamped/MM_3_7_con_map.mnc


echo "Checkout: Done!"



#mincmath -clobber -mult Concentration_Estimate_Maps/Water_con_map.mnc Ratio_to_Water/NAAG2W.mnc Concentration_Estimate_Maps/NAAG_pre_map.mnc
#mincmath -clobber -mult -const 617 Concentration_Estimate_Maps/NAAG_pre_map.mnc Concentration_Estimate_Maps/NAAG_con_map.mnc

#mincmath -clobber -clamp -const2 0 25 Concentration_Estimate_Maps/GPC+PCh_con_map.mnc Concentration_Estimate_Maps/GPC+PCh_con_map_clamped.mnc
