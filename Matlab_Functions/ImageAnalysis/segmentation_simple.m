%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%
%%%%%%%%%%%%%%                                 PROGRAM TO HELL AND BACK                           %%%%%%%%%%%%%%
%%%%%%%%%%%%%%     ENTSTANDEN DURCH DIE KUNST DES PROGRAMMIERENS DURCH KONSEQUENTES ANSTARREN     %%%%%%%%%%%%%%
%%%%%%%%%%%%%%   Create segmentation images in csi resolution for cartesian k-space sampling      %%%%%%%%%%%%%%
%%%%%%%%%%%%%%                                      from fsl output                               %%%%%%%%%%%%%%
%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%
function segmentation_simple(tmp_dir)
%% Definitions, Preparations
eval(fileread([tmp_dir '/Parameter2.m']))
load([out_dir '/Parameters.mat']);

%% Load data
% CSF %%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%
path = sprintf('%s/maps/Segmentation/magnitude_resamToCsi_bet_pve_0.nii',out_dir);
nii_0 = load_untouch_nii(path);
% GM %%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%
path = sprintf('%s/maps/Segmentation/magnitude_resamToCsi_bet_pve_1.nii',out_dir);
nii_1 = load_untouch_nii(path);
% WM %%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%
path = sprintf('%s/maps/Segmentation/magnitude_resamToCsi_bet_pve_2.nii',out_dir);
nii_2 = load_untouch_nii(path);
% Mask - BET binary mask %%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%
path = sprintf('%s/maps/Segmentation/magnitude_resamToCsi_bet_mask.nii',out_dir);
mask_bet = load_untouch_nii(path);
% Resizing mask to CSI resolution
resized_mask = resize(mask_bet.img, [Par.CSI.nFreqEnc Par.CSI.nPhasEnc Par.CSI.nPartEnc]);
resized_mask = double(resized_mask);


%% mask TODO - hardcoded weighted acquisition for 16 values in z direction
% Weights.txt is a file located in working directory with weights (surprisingly)
image_nii = ones([Par.CSI.nFreqEnc Par.CSI.nPhasEnc Par.CSI.nPartEnc]);
% image_nii = ZerofillOrCutkSpace(image_nii,[Par.CSI.nFreqEnc Par.CSI.nPhasEnc Par.CSI.nPartEnc],1);                     % This line makes no sense.
% pathToWeights = sprintf('%s/weights.txt',pwd);
% fid = textread(pathToWeights, '%s');
% S = sprintf('%s*', fid{:});
% weights = sscanf(S, '%f*');
% Apply elliptical filter
if(~isfield(Par.CSI,'AssumedSequence') || strcmpi(Par.CSI.AssumedSequence,'ViennaCRT') || strcmpi(Par.CSI.AssumedSequence,'AntoinesEccentricOrRosette') ) % Approximation of spherical sampling with circles
    mask_weight_ellip = EllipticalFilter(image_nii, [1 2 3], [Par.CSI.nFreqEnc/2 Par.CSI.nPhasEnc/2 Par.CSI.nPartEnc/2 1], 1); 
else
    mask_weight_ellip = EllipticalFilter(image_nii, [1 2], [1 1 1 Par.CSI.nFreqEnc/2], 1);
    mask_weight_ellip = repmat(mask_weight_ellip, [1 1 size(nii_1.img, 3)]);
    
end
% % Apply weights
% if Par.CSI.nPartEnc == length(weights)
%     for z_dim = 1:Par.CSI.nPartEnc
%         image_nii(1:Par.CSI.nFreqEnc, 1:Par.CSI.nPhasEnc, z_dim) = weights(z_dim);
%     end
%     mask_weight_ellip = mask_weight_ellip/max(max(max(mask_weight_ellip)));
% end

clear image_nii

%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%
%% CSF
image_nii = nii_0.img;

%DEBUG
% image_nii = circshift(image_nii,[-10 -10 -10]);

% % FFT to k-space
for filter_dim = [1 2 3]
    image_nii = ifftshift(image_nii,filter_dim);
    image_nii = ifft(image_nii,[],filter_dim);
    image_nii = fftshift(image_nii,filter_dim);
end

% if Par.Flags.hamming_flag == 1
%     image_nii = HammingFilter(image_nii, [1 2 3], Par.Settings.hamming_factor, 1);
% end
image_nii = ZerofillOrCutkSpace(image_nii,[Par.CSI.nFreqEnc Par.CSI.nPhasEnc Par.CSI.nPartEnc],0);
image_nii = image_nii.*mask_weight_ellip;

if Par.Flags.hamming_flag == 1
    image_nii = HammingFilter(image_nii, [1 2 3], Par.Settings.hamming_factor, 1);
end


% 
% % FFT to image space
for filter_dim = [1 2 3]
    image_nii = ifftshift(image_nii,filter_dim);
    image_nii = fft(image_nii,[],filter_dim);
    image_nii = fftshift(image_nii,filter_dim);
end

image_nii_0 = image_nii;
clear image_nii;
%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%
%% GM
image_nii = nii_1.img;

%DEBUG
% image_nii = circshift(image_nii,[-10 -10 -10]);
% 
% % % FFT to k-space
for filter_dim = [1 2 3]
    image_nii = ifftshift(image_nii,filter_dim);
    image_nii = ifft(image_nii,[],filter_dim);
    image_nii = fftshift(image_nii,filter_dim);
end

% if Par.Flags.hamming_flag == 1
%     image_nii = HammingFilter(image_nii, [1 2 3], Par.Settings.hamming_factor, 1);
% end
image_nii = ZerofillOrCutkSpace(image_nii,[Par.CSI.nFreqEnc Par.CSI.nPhasEnc Par.CSI.nPartEnc],0);
image_nii = image_nii.*mask_weight_ellip;

if Par.Flags.hamming_flag == 1
    image_nii = HammingFilter(image_nii, [1 2 3], Par.Settings.hamming_factor, 1);
end


% %FFT to image space
for filter_dim = [1 2 3]
    image_nii = ifftshift(image_nii,filter_dim);
    image_nii = fft(image_nii,[],filter_dim);
    image_nii = fftshift(image_nii,filter_dim);
end

image_nii_1 = image_nii;
clear image_nii;
%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%

%% WM
image_nii = nii_2.img;

%DEBUG
% image_nii = circshift(image_nii,[-10 -10 -10]);

% FFT to k-space
for filter_dim = [1 2 3]
    image_nii = ifftshift(image_nii,filter_dim);
    image_nii = ifft(image_nii,[],filter_dim);
    image_nii = fftshift(image_nii,filter_dim);
end

image_nii = ZerofillOrCutkSpace(image_nii,[Par.CSI.nFreqEnc Par.CSI.nPhasEnc Par.CSI.nPartEnc],0);
image_nii = image_nii.*mask_weight_ellip;

if Par.Flags.hamming_flag == 1
    image_nii = HammingFilter(image_nii, [1 2 3], Par.Settings.hamming_factor, 1);
end

% %FFT to image space
for filter_dim = [1 2 3]
    image_nii = ifftshift(image_nii,filter_dim);
    image_nii = fft(image_nii,[],filter_dim);
    image_nii = fftshift(image_nii,filter_dim);
end

image_nii_2 = image_nii;
clear image_nii;

%% Scale to 0-1
maxValue = max([image_nii_0(:);image_nii_1(:);image_nii_2(:)]);

image_nii_0 = image_nii_0/max(max(max(maxValue)));
image_nii_1 = image_nii_1/max(max(max(maxValue)));
image_nii_2 = image_nii_2/max(max(max(maxValue)));

%% Debug
% %plot
% figure(1); imagesc(abs(image_nii_0(:,:,8))); colormap(gray)
% figure(2); imagesc(abs(image_nii_1(:,:,8))); colormap(gray)
% figure(3); imagesc(abs(image_nii_2(:,:,8))); colormap(gray)

%% Take only the absolute value
image_nii_0 = abs(image_nii_0);
image_nii_1 = abs(image_nii_1);
image_nii_2 = abs(image_nii_2);

%% another normalization - now the sum of GM and WM should give 1
image_nii_0norm = zeros(size(image_nii_0));
image_nii_1norm = zeros(size(image_nii_1));
image_nii_2norm = zeros(size(image_nii_2));

for i = 1:size(image_nii_1, 1)
    for j = 1:size(image_nii_1, 2)
        for k = 1:size(image_nii_1, 3)
            image_nii_0norm(i,j,k) = image_nii_0(i,j,k)/(image_nii_0(i,j,k)+image_nii_1(i,j,k)+image_nii_2(i,j,k));
            image_nii_1norm(i,j,k) = image_nii_1(i,j,k)/(image_nii_0(i,j,k)+image_nii_1(i,j,k)+image_nii_2(i,j,k));
            image_nii_2norm(i,j,k) = image_nii_2(i,j,k)/(image_nii_0(i,j,k)+image_nii_1(i,j,k)+image_nii_2(i,j,k));
        end
    end
end

image_nii_0norm = image_nii_0norm.*resized_mask;
image_nii_1norm = image_nii_1norm.*resized_mask;
image_nii_2norm = image_nii_2norm.*resized_mask;



%% DEBUG - Flip data
%Flip in ZY plane
% for Slice_no = 1:size(image_nii_1, 2)
%     image_nii_0norm(Slice_no,:,:) = rot90(squeeze(image_nii_0norm(Slice_no,:,:)),-2);
%     image_nii_1norm(Slice_no,:,:) = rot90(squeeze(image_nii_1norm(Slice_no,:,:)),-2);
%     image_nii_2norm(Slice_no,:,:) = rot90(squeeze(image_nii_2norm(Slice_no,:,:)),-2);
% 
% end
% %Flip in ZX plane
% for Slice_no = 1:size(image_nii_1, 2)
%     image_nii_0norm(:,Slice_no,:) = flipud(squeeze(image_nii_0norm(:,Slice_no,:)));
%     image_nii_1norm(:,Slice_no,:) = flipud(squeeze(image_nii_1norm(:,Slice_no,:)));
%     image_nii_2norm(:,Slice_no,:) = flipud(squeeze(image_nii_2norm(:,Slice_no,:)));
% end
    % 
% image_nii_0norm = flip(image_nii_0norm,3);
% image_nii_1norm = flipud(image_nii_1norm,3);
% image_nii_2norm = flipud(image_nii_2norm);

%% Export RAW
path = sprintf('%s/maps/Seg_temp/GM_CSI_map.raw',out_dir);
% fid = fopen(path,'w+');
% fwrite(fid,image_nii_0norm,'float');
% fclose(fid);
write_RawFiles(image_nii_1norm,path,'float');

path = sprintf('%s/maps/Seg_temp/CSF_CSI_map.raw',out_dir);
% fid = fopen(path,'w+');
% fwrite(fid,image_nii_1norm,'float');
% fclose(fid);
write_RawFiles(image_nii_0norm,path,'float');


path = sprintf('%s/maps/Seg_temp/WM_CSI_map.raw',out_dir);
% fid = fopen(path,'w+');
% fwrite(fid,image_nii_2norm,'float');
% fclose(fid);
write_RawFiles(image_nii_2norm,path,'float');

end