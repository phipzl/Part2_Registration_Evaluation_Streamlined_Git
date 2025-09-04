%% matlab -nodisplay -batch "run('compile.m')"
% The matlab version for compiling the code must match the matlab runtime version (MCR) for running it. MCR can be downloaded from the MathWorks website and be used without a license.

%% Compile extract_met_maps.m
file = "extract_met_maps.m"
additionalFiles = [
    "ComputeSNR.m"
    "Matlab_Functions/Read_Data/readRawFile/read_RawFiles.m"
    "Matlab_Functions/Read_Data/ReadLCMFiles/read_coord_file/read_coord_file_1_1.m"
    "Matlab_Functions/NaNStatisticsToolBoxCopies/nanmedian_own.m"
    "Matlab_Functions/NaNStatisticsToolBoxCopies/prctile_own.m"
    "Matlab_Functions/NaNStatisticsToolBoxCopies/mad_own.m"
    "Matlab_Functions/AdditionalMatlabFunctions/myrepmat/myrepmat.m"
    "Matlab_Functions/AdditionalMatlabFunctions/mysize/size_MultiDims.m"
    "Matlab_Functions/SignalPostProcessing/B1correction/B1_Correction_Script.m"
    "Matlab_Functions/SignalPostProcessing/B1correction/B1correction.m"
    "Matlab_Functions/SignalPostProcessing/B1correction/B1correction_CreateExcitationProfile.m"
    "Matlab_Functions/SignalPostProcessing/B1correction/resampleobject.m"
    "Matlab_Functions/SignalPostProcessing/B1correction/WriteB1CorrectionMaps.m"
    "Matlab_Functions/SignalAnalysis/FWHM/fwhm_cr.m"
    "Matlab_Functions/MatlabSourceCode_3rdParty/Inpaint_nans/Inpaint_nans/inpaint_nans.m"
];
buildResults = compiler.build.standaloneApplication(file, 'AdditionalFiles', additionalFiles, 'OutputDir', 'Matlab_Compiled')

%% Compile extract_spectra.m
file = "extract_spectra.m"
additionalFiles = [
    "Matlab_Functions/Read_Data/readRawFile/read_RawFiles.m"
];
buildResults = compiler.build.standaloneApplication(file, 'AdditionalFiles', additionalFiles, 'OutputDir', 'Matlab_Compiled')

%% Compile segmentation_simple.m
file = "Matlab_Functions/ImageAnalysis/segmentation_simple.m"
nifti_toolbox_folder = "Matlab_Functions/MatlabSourceCode_3rdParty/NIfTI_toolbox";
nifti_toolbox = dir(fullfile(nifti_toolbox_folder, '*.m'));
nifti_toolbox_files = fullfile(nifti_toolbox_folder, cellstr({nifti_toolbox.name}))';
resize_toolbox_folder = "Matlab_Functions/MatlabSourceCode_3rdParty/resize";
resize_toolbox = dir(fullfile(resize_toolbox_folder, '*.m'));
resize_toolbox_files = fullfile(resize_toolbox_folder, cellstr({resize_toolbox.name}))';
additionalFiles = [
    "Matlab_Functions/WriteData/write_RawFiles/write_RawFiles.m"
    "Matlab_Functions/SignalPreProcessing/ZerofillOrCutkSpace/ZerofillOrCutkSpace.m"
    "Matlab_Functions/SignalPreProcessing/EllipticalFilter/EllipticalFilter.m"
    "Matlab_Functions/SignalPreProcessing/HammingFilter/HammingFilter.m"
    "Matlab_Functions/AdditionalMatlabFunctions/myrepmat/myrepmat.m"
    "Matlab_Functions/MatlabSourceCode_3rdParty/Inpaint_nans/Inpaint_nans/inpaint_nans.m"
];
additionalFiles = vertcat(additionalFiles, nifti_toolbox_files, resize_toolbox_files);
buildResults = compiler.build.standaloneApplication(file, 'AdditionalFiles', additionalFiles, 'OutputDir', 'Matlab_Compiled')

%% Compile CreatespectralNiftiMap.m
file = "CreateSpectralNiftiMap.m"
additionalFiles = [
    "Matlab_Functions/Read_Data/ReadLCMFiles/read_coord_file/read_coord_file.m"
    "Matlab_Functions/SignalAnalysis/chemshift_vector/compute_chemshift_vector.m"
];
buildResults = compiler.build.standaloneApplication(file, 'AdditionalFiles', additionalFiles, 'OutputDir', 'Matlab_Compiled')
