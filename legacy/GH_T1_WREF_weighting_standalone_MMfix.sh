####TODO:
###  gly - even lower should be far less in wm? GABA - any T1 and concentration knowledge beyond guesses?

echo "WATER REFERENCE preparation"

cd /ceph/mri.meduniwien.ac.at/departments/radiology/mrsbrain/lab/Process_Results/3DMRSIMAP_Volunteers/Pub_1_Data/V_23A_Av_1/maps

mkdir Concentration_Estimate_Maps



mincmath -clobber -mult -const 59700 Concentration_Estimate_Maps_prep/Water_con_map.mnc Concentration_Estimate_Maps/Water_con_scaling_for_MMs.mnc # 1000/1.67 microM and SNR from ADC *100 to be similar to mets. conc unknown!

mincmath -clobber -mult Concentration_Estimate_Maps/Water_con_scaling_for_MMs.mnc Ratio_to_Water/MM_0_9_2W.mnc Concentration_Estimate_Maps/MM_0_9_con_map.mnc
mincmath -clobber -mult Concentration_Estimate_Maps/Water_con_scaling_for_MMs.mnc Ratio_to_Water/MM_1_2_2W.mnc Concentration_Estimate_Maps/MM_1_2_con_map.mnc
mincmath -clobber -mult Concentration_Estimate_Maps/Water_con_scaling_for_MMs.mnc Ratio_to_Water/MM_1_4_2W.mnc Concentration_Estimate_Maps/MM_1_4_con_map.mnc
mincmath -clobber -mult Concentration_Estimate_Maps/Water_con_scaling_for_MMs.mnc Ratio_to_Water/MM_1_6_2W.mnc Concentration_Estimate_Maps/MM_1_6_con_map.mnc
mincmath -clobber -mult Concentration_Estimate_Maps/Water_con_scaling_for_MMs.mnc Ratio_to_Water/MM_2_0_2W.mnc Concentration_Estimate_Maps/MM_2_0_con_map.mnc
mincmath -clobber -mult Concentration_Estimate_Maps/Water_con_scaling_for_MMs.mnc Ratio_to_Water/MM_2_2_2W.mnc Concentration_Estimate_Maps/MM_2_2_con_map.mnc
mincmath -clobber -mult Concentration_Estimate_Maps/Water_con_scaling_for_MMs.mnc Ratio_to_Water/MM_2_9_2W.mnc Concentration_Estimate_Maps/MM_2_9_con_map.mnc
mincmath -clobber -mult Concentration_Estimate_Maps/Water_con_scaling_for_MMs.mnc Ratio_to_Water/MM_3_2_2W.mnc Concentration_Estimate_Maps/MM_3_2_con_map.mnc
mincmath -clobber -mult Concentration_Estimate_Maps/Water_con_scaling_for_MMs.mnc Ratio_to_Water/MM_3_7_2W.mnc Concentration_Estimate_Maps/MM_3_7_con_map.mnc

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
