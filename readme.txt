################################################################################################################
##############################          Readme of Part2_EvaluateMRSI.sh         ################################
################################################################################################################


###### Script Summary:

The evaluates the results of LCModel, reads those in to store them in .mat and in minc-files, it outputs metabolic maps in original size and resampled to double the resolution
and also "quality maps" - maps of linewidth, SNR and CRLB maps to assure the quality throughout the whole volume. It also creates a grid of spectra from .coord files 
(output of LCModel) to display the spectra overlaid with their LCModel-fits.
Rigid and non rigid registration can be applied on all metabolic maps, quality maps and MRI present in the folder.
The SNR can be computed by three different methods: LCModel, home-brewn, Pseudo-Replica method. The first is always performed by LCModel, but very inaccurate for high SNRs.
The second is performed if option -d was set, but is very unstable. The third is performed if option -g was set in Part1 of the script-package and is very reliable.



###### How to use this script: 

You need a linux computer (preferable Ubuntu 12.04.3 - it's tested there). If you are not in front of this computer,
Connect to it via ssh. In a terminal, go to the the folder containing this script.
Edit the InstallProgramPaths.sh to adapt the script to your paths and needs.
Type "./Part2_EvaluateMRSI.sh [options]"
You can save these commands for your datasets in a file like "Run_File_Template.sh" and then run this file via 
"bash Run_Multichannel_Combination.sh". Best practice is to create such a file with the Matlab-script "Part0_GUI/Run_script_creator.m".



The [options] are as follows:

mandatory:
-o	[output directory]			Same folder as the one processed with Part1 of the script-package.

optional: 
-d	[print_indiv..._flag]   	If this option is set, the SNR gets computed by our own matlab program. If the
								print_individual_spectra_flag=1 (by using option -d 1) all spectra for 
								computing the SNR are printed (takes very long).
-b  [segmentation_matrix_size]	user need to set the matrix size of csi data for spiral csi PSF calculation
								segmentation is working only for spiral CSI sequence (Andronesi et al., 2012) 
								Options: -b "8", "16", "22", "30"
-s	[CRLB_treshold_value]		user can set the treshold value for CRLB in the metabolic maps
-n	[SNR_treshold_value]    	if this option is set (user set the value of SNR threshold after the flag),
								SNR binary mask is computed either for LC model SNR or (if the -d flag is set) for
								custom SNR computation method and LCmodel            
-f	[FWHM_treshold_value]   	if this option is set (user set the value of FWHM threshold after the flag),
								FWHM binary mask is computed from LCmodel results
-k	[spectra_stack_range]		if this option is set, the .Coord files from LCmodel are used to create stacks of spectra
								to visualize the fit in corresponding voxels (results stored in form of .eps)
      							user can set the starting point of range for stack of spectra for display purposes (in ppm)
								user can set the ending point of range for stack of spectra for display purposes (in ppm)
								Options: \"['fullrange']\", \"[ppm_start; ppm_end]\"
-r	[non_lin_reg_type]			if this option is set, the non-linear registration is computed using minctools, Options: -r \"MNI305\", \"MNI152\"
-w	[compute_reg_only_flag] 	If this option is set, only the non-linear registration is computed 

You have to input the mandatory options.

Water reference Processing
If W2 was used, water and metabolite maps are created



###### Workflow of Script
# (Not yet written)



--- Bernhard Strasser, March 27, 2015

  
