%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%
%%%%%%%%%%%%%% Tissue volume contribution calculation %%%%%%%%%%%%%%%%%%%%%
%%%%%%%%%%%%%%           January 2014, MP             %%%%%%%%%%%%%%%%%%%%%
%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%

% load data from previous scripts

run([tmp_dir '/Parameter2.m']);
load([out_dir '/Parameters.mat']);
%%
%%% firstly convert DICOM to nii using dcm2nii tool 

% system(' dcm2nii -i Y -o "./${tmp_dir}" $T1w_path ') NOT ON SERVER YET
% CONTACT GEORG
% system(' mnc2nii ${out_dir}/maps/magnitude.mnc ./${tmp_dir}/out.nii ') -
% for some reason not working....

%%% the converter outputs three datasets, plain converted, reoriented and
%%% reoriented and cropped, the letter one is the object of choice, since
%%% it avoids the neck region - this is valid only for dcm2nii


%%  use the pve 0, 1, 2 datasets, reslice them:

% CSF reslice and load
path = sprintf('%s/segmentation/%s.nii.gz',out_dir,'segmented_magnitude_pve_0');
path_out = sprintf('%s/segmentation/%s.nii.gz',out_dir,'resliced_pve_0');
reslice_nii(path, path_out);
nii_0 = load_nii(sprintf('%s/segmentation/%s',out_dir,'resliced_pve_0.nii.gz'));

% Grey Matter reslice and load
path = sprintf('%s/segmentation/%s.nii.gz',out_dir,'segmented_magnitude_pve_1');
path_out = sprintf('%s/segmentation/%s.nii.gz',out_dir,'resliced_pve_1');
reslice_nii(path, path_out);
nii_1 = load_nii(sprintf('%s/segmentation/%s',out_dir,'resliced_pve_1.nii.gz'));

% White Matter reslice and load
path = sprintf('%s/segmentation/%s.nii.gz',out_dir,'segmented_magnitude_pve_2');
path_out = sprintf('%s/segmentation/%s.nii.gz',out_dir,'resliced_pve_2');
reslice_nii(path, path_out);
nii_2 = load_nii(sprintf('%s/segmentation/%s',out_dir,'resliced_pve_2.nii.gz'));


%% Run spiral script from Ovidiu Andronesi to derive PSF
SpiralPSF3D_forscript

%%

% % imagesc(nii.img(:,:,100)); colormap(gray)
% % imagesc(nii.img(:,:,170)); colormap(gray)
% 
% %%% create just one plane of psf values from previously calculated values
% % %%% (Spiral_PSF)
% % PSFxy = real(PSFs(:,:,17))/max(max(real(PSFs(:,:,17))));
% % csi = nii_1.img(:,:,100);1
% % %figure(1); imagesc(abs(csi)); colormap(gray)
% % convoluted = conv2(csi, PSFxy);
% % conv_norm = convoluted/max(max(convoluted));/sacher/mokka1/projects/MRSI_Projects/Process_Results/MRSI_registration_postprocessing/Borjan_0.5cc_seg
% 
% %%% trying the 3D convolution
% tic;
% convoluted_3D = convn(nii_1.img, PSFs, 'same');
% time_needed_conv = toc;
%  fprintf('%d minutes and %f seconds\n',floor(time_needed_conv/60),rem(time_needed_conv,60));

%% Convolute Tissue images with 3D PSF using 3D FFT convolution
tic;
nii_0.img = convolution3D_FFTdomain(nii_0.img,PSFs);
nii_1.img = convolution3D_FFTdomain(nii_1.img,PSFs);
nii_2.img = convolution3D_FFTdomain(nii_2.img,PSFs);
time_needed_conv = toc;
fprintf('time needed for convolution: %d minutes and %f seconds\n',floor(time_needed_conv/60),rem(time_needed_conv,60));

%% debug
% nii_0.img = make_nii(abs(nii_0.img));
% nii_1.img = make_nii(abs(nii_1.img));
% nii_2.img = make_nii(abs(nii_2.img));

%% DEGBUG
% save_nii(nii_0.img, '/sacher/mokka1/projects/MRSI_Projects/Process_Results/MRSI_registration_postprocessing/Borjan_0.5cc_seg/segmentation/nii_debugg0.nii.gz')
% save_nii(nii_1.img, '/sacher/mokka1/projects/MRSI_Projects/Process_Results/MRSI_registration_postprocessing/Borjan_0.5cc_seg/segmentation/nii_debugg1.nii.gz')
% save_nii(nii_2.img, '/sacher/mokka1/projects/MRSI_Projects/Process_Results/MRSI_registration_postprocessing/Borjan_0.5cc_seg/segmentation/nii_debugg2.nii.gz')
%%
% normalize the convoluted images
nii_0.img = nii_0.img/max(max(max(nii_0.img)));
nii_1.img = nii_1.img/max(max(max(nii_1.img)));
nii_2.img = nii_2.img/max(max(max(nii_2.img)));

%%
% %%% resizing to wanted resolution using downloaded resize function (now in additional matlab functions folder)
% %%% the resize is done by discrete cosine function - check for the method

resized_conv_0 = resize(nii_0.img, [Par.CSI.nFreqEnc Par.CSI.nPhasEnc Par.CSI.nPartEnc*Par.CSI.nSLC]); 
resized_conv_1 = resize(nii_1.img, [Par.CSI.nFreqEnc Par.CSI.nPhasEnc Par.CSI.nPartEnc*Par.CSI.nSLC]); 
resized_conv_2 = resize(nii_2.img, [Par.CSI.nFreqEnc Par.CSI.nPhasEnc Par.CSI.nPartEnc*Par.CSI.nSLC]); 

%% Save data
nii_0_final = make_nii(abs(resized_conv_0));
nii_1_final = make_nii(abs(resized_conv_1));
nii_2_final = make_nii(abs(resized_conv_2));

nii_0_export = sprintf('%s/segmentation/nii_0.nii',out_dir);
nii_1_export = sprintf('%s/segmentation/nii_1.nii',out_dir);
nii_2_export = sprintf('%s/segmentation/nii_2.nii',out_dir);
save_nii(nii_0_final,nii_0_export)
save_nii(nii_1_final,nii_1_export)
save_nii(nii_2_final,nii_2_export)
