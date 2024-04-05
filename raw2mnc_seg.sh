# Create Mincfiles out of raw files
# Find the first .mnc file and save its name (to be used as a template)
# csilate=$(ls ${out_dir}/maps/Orig | find ${out_dir}/maps/Orig . -name '*.mnc' | head -1)
csilate=$out_dir/maps/csi_template.mnc
echo -e "\nUsing this CSI template in raw2mnc_seg.sh:\n$csilate\n"


$rawtomincp -float -clobber -like ${out_dir}/maps/Seg_temp/template_bet_pve_1.mnc -input ${out_dir}/maps/Seg_temp/WM_CSI_map.raw ${out_dir}/maps/Seg_temp/WM_CSI_map_tmp.mnc
$rawtomincp -float -clobber -like ${out_dir}/maps/Seg_temp/template_bet_pve_2.mnc -input ${out_dir}/maps/Seg_temp/GM_CSI_map.raw ${out_dir}/maps/Seg_temp/GM_CSI_map_tmp.mnc


# From csilate - read the information needed for mincresampling the T1
step_csi=$(mincinfo $csilate -attvalue xspace:step -attvalue yspace:step -attvalue zspace:step)
dircos_csi=$(mincinfo $csilate -attvalue xspace:direction_cosines -attvalue yspace:direction_cosines -attvalue zspace:direction_cosines)
dimlength_csi=$(mincinfo $csilate -dimlength xspace -dimlength yspace -dimlength zspace)

# Convert variables into arrays
IFS=$'\n' step_csi=($step_csi)
IFS=$'\n' dircos_csi=($dircos_csi)
IFS=$'\n' dimlength_csi=($dimlength_csi)

# mincresample the segmented into csi with dircos 
echo "mincresample -clobber -like $csilate -xdircos ${dircos_csi[0]} -ydircos ${dircos_csi[1]} -zdircos ${dircos_csi[2]} -nearest_neighbour ${out_dir}/maps/Seg_temp/WM_CSI_map_tmp.mnc ${out_dir}/maps/Seg_temp/WM_CSI_map_tmp2.mnc" > ${out_dir}/maps/Seg_temp/resampletoCSI1.txt
echo "mincresample -clobber -like $csilate -xdircos ${dircos_csi[0]} -ydircos ${dircos_csi[1]} -zdircos ${dircos_csi[2]} -nearest_neighbour ${out_dir}/maps/Seg_temp/GM_CSI_map_tmp.mnc ${out_dir}/maps/Seg_temp/GM_CSI_map_tmp2.mnc" > ${out_dir}/maps/Seg_temp/resampletoCSI2.txt
bash ${out_dir}/maps/Seg_temp/resampletoCSI1.txt
bash ${out_dir}/maps/Seg_temp/resampletoCSI2.txt

### to account for different direction cosines 
$minctorawp -nonormalize -float -range 0 1 ${out_dir}/maps/Seg_temp/WM_CSI_map_tmp2.mnc > ${out_dir}/maps/Extra/WM_CSI_map_tmp.raw
$minctorawp -nonormalize -float -range 0 1 ${out_dir}/maps/Seg_temp/GM_CSI_map_tmp2.mnc > ${out_dir}/maps/Extra/GM_CSI_map_tmp.raw


$rawtomincp -like $csilate -float -clobber -input ${out_dir}/maps/Extra/WM_CSI_map_tmp.raw ${out_dir}/maps/Extra/WM_CSI_map.mnc
$rawtomincp -like $csilate -float -clobber -input ${out_dir}/maps/Extra/GM_CSI_map_tmp.raw ${out_dir}/maps/Extra/GM_CSI_map.mnc


$minctorawp -nonormalize -float -range 0 1 ${out_dir}/maps/Extra/WM_CSI_map.mnc > ${out_dir}/maps/Extra/WM_CSI_map.raw
$minctorawp -nonormalize -float -range 0 1 ${out_dir}/maps/Extra/GM_CSI_map.mnc > ${out_dir}/maps/Extra/GM_CSI_map.raw


