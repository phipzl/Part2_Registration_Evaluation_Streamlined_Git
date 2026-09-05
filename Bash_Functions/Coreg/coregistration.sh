########################### registration to MNI atlas #################################

# Root folder holding the MNI atlases. Override MNI_ATLAS_DIR outside Vienna (e.g. in a container).
atlas_dir=${MNI_ATLAS_DIR:-/net/mri.meduniwien.ac.at/departments/radiology/mrsbrain/lab}

MNI305_found=$(echo $non_lin_reg_type | grep -c -i "MNI305")
MNI152_found=$(echo $non_lin_reg_type | grep -c -i "MNI152")	
	
	
	############ PERFORM NON LINEAR REGISTRATION ############
	if [[ $MNI305_found > 0 ]]; then
	    echo -e "\n\n9. PERFORM NON LINEAR REGISTRATION TO 305 MNI ATLAS\n\n"
	    atlas_type=MNI_average_brain_305/average305_t1_tal_lin.mnc
	elif [[ $MNI152_found > 0 ]]; then
	    echo -e "\n\n9. PERFORM NON LINEAR REGISTRATION TO 152 NONLINEAR ATLAS\n\n"
	    atlas_type=mni_icbm152_nlin_sym_09a/mni_icbm152_t1_tal_nlin_sym_09a.mnc
	else 
	    echo -e "\n\n9. PLEASE SET THE FLAG -r TO A VALUE OF EITHER 1 OR 2 AND REPEAT THE ROUTINE\n\n"
	fi

	# Vienna keeps each atlas in its own subdirectory under the lab share; a MINC
	# toolkit installation keeps the volume directly in its model directory. Try
	# the nested layout first, then the flat one, so neither has to move.
	atlas=$atlas_dir/$atlas_type
	[ -f "$atlas" ] || atlas=$atlas_dir/$(basename "$atlas_type")
	if [ ! -f "$atlas" ]; then
	    echo "No MNI atlas found. Looked for $atlas_dir/$atlas_type and $atlas."
	    echo "    Set MNI_ATLAS_DIR to the directory holding the atlas, and check -r."
	    exit 1
	fi
	echo "Registering to $atlas"
	
		# compute linear transformation matrix
		bestlinreg_s2 -clobber ${out_dir}/maps/magnitude.mnc $atlas ${out_dir}/maps/linear_transform.xfm     
		# apply it on magnitude.mnc
		mincresample -clobber -like $atlas ${out_dir}/maps/magnitude.mnc -transformation  ${out_dir}/maps/linear_transform.xfm  ${out_dir}/maps/magnitude_linear.mnc 
		# compute non linear transformation matrix
		nlfit_s -clobber ${out_dir}/maps/magnitude_linear.mnc $atlas  ${out_dir}/maps/non_linear_transform.xfm 
		# apply it on magnitude.mnc
		mincresample -clobber -like $atlas ${out_dir}/maps/magnitude_linear.mnc -transformation  ${out_dir}/maps/non_linear_transform.xfm  ${out_dir}/maps/magnitude_nonlinear.mnc
		# concat lin & nonlin transformation matrix
		xfmconcat  ${out_dir}/maps/linear_transform.xfm  ${out_dir}/maps/non_linear_transform.xfm  ${out_dir}/maps/lin+nonlin_transform.xfm 

	# Apply transformation matrix on all .mnc files
	for mincfile in "`find ${out_dir}/maps -iname "*.mnc*" ! -iname "magnitude*.mnc" -print`";
	do
	    for z in $mincfile; do 
	    echo "$z"; # DEBUG MODE
	    mincresample -clobber -tfm_input_sampling -transformation ${out_dir}/maps/lin+nonlin_transform.xfm $z  $(dirname $z)/registered_$(basename $z);
	    done
	done


