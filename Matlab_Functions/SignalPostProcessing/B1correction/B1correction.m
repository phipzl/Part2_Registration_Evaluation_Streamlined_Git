function [CorrectionMaps, CorrectionMaps_T1only] = B1correction(tmp_dir, out_dir, voltage, resolution)
%plotting = 0; 

tic
% Debugging
% tmp_dir='/ceph/mri.meduniwien.ac.at/departments/radiology/mrsbrain/home/plazen/WIP/3DMRSIMAP_things/B1corr/tmp123';
% out_dir='/ceph/mri.meduniwien.ac.at/departments/radiology/mrsbrain/home/plazen/WIP/3DMRSIMAP_things/B1corr/out123';
% addpath('/ceph/mri.meduniwien.ac.at/departments/radiology/mrsbrain/home/plazen/WIP/3DMRSIMAP_things/B1corr');
% addpath(genpath('/ceph/mri.meduniwien.ac.at/departments/radiology/mrsbrain/home/plazen/Software/PulseWizard/'));
% addpath(genpath('/ceph/mri.meduniwien.ac.at/departments/radiology/mrsbrain/lab/Sourcecode/MRSI_Processing_ReleaseVersions/Part2_Registration_Evaluation_v1.x14.23_PLfix/Matlab_Functions/'));
% NOT NECESSARY? % run([tmp_dir '/B1corrParameters.m'])


% Parameters 
plotting = 0;
% voltage  = 220;
load([out_dir '/Parameters.mat']); % Needed for raw import functionality:

%% Loading pulse (output from PulseWizard) and creating slab 

fprintf('Loading pulse shape...');
profile = B1correction_CreateExcitationProfile(); % Returns pulse profile and the corresponding frequency scale
% fprintf('%34.2f\n', toc); 

sliceprofile=profile(:,2);  % Unit: degrees
sp_scale=profile(:,1);      % Unit: kHz

% Downsample to lower res (150 pts) using interp1(x,v,xq)
sliceprofile = interp1(1:size(sliceprofile,1), sliceprofile, 1:4:size(sliceprofile,1))';
sp_scale = interp1(1:size(sp_scale,1), sp_scale, 1:4:size(sp_scale,1))';
% if plotting == 1; plot(profile(:,1),profile(:,2)); pause(1); close all; plot(sp_scale,sliceprofile); pause(1); close all; end

% Create 3D slab and resample to 8x MRSI Res
fprintf('Creating slab...');
slab3d = repmat(sliceprofile, [1, size(sliceprofile,1), size(sliceprofile,1)]);
slab3d = permute(slab3d, [3 2 1]); 
slab3d = resampleobject(slab3d, 2*resolution);          % go to 8x MRSI size and cut later
fprintf('\n');
clearvars sliceprofile profile
% fprintf('%18.2f\n', toc); 

%% Load B1 map and mask from RAW files and interpolate them to 2x resolution
% Load & resample
mask  = read_RawFiles(sprintf('%s/maps/mask.raw',out_dir),Par.CSI.nFreqEnc, Par.CSI.nPhasEnc, Par.CSI.nPartEnc*Par.CSI.nSLC,'float');
B1map = read_RawFiles([out_dir '/maps/Extra/B1map.raw'],resolution(1),resolution(2),resolution(3),'float');
mask  = resampleobject(mask,  2*resolution);
B1map = resampleobject(B1map, 2*resolution);      % Note that this uses NN interpolation

%% Combine B1 map &  slice profile. Voltage correction.
% Thoughts zur Korrektur: B1map * MRSI_Pulse_Profile / B1_Sequence_Pulse_Profile = B1map * MRSI_Pulse_Profile / (100% everywhere)
% This is because the B1 sequence uses a different pulse.

% Calculate correction (normalized B1map x alpha x voltage correction; units: [°] x [°]/[°] x [V]/[V] = [°])
B1deg = slab3d .* B1map/900 * voltage/270;       
% Voltage correction using the voltage that was actually set during the MRSI acquisition (reference voltage: U=270V)
% The B1map originally contains values between 0 and above 1000-ish, 
% just like the values on the Viewing tab of the scanner.
% Through devision by 900, this is normalized so that a value of 1 
% corresponds to 100% of a full excitation (90°). 

% Plots
if plotting == 1
    close all; 
    for i=1:1:2*resolution(3);  imagesc(squeeze(B1deg(:,:,i))); axis equal; title("Transversal (const. z)"); pause(0.01); end
    for i=1:1:2*resolution(2); imagesc(squeeze(B1deg(:,i,:))); axis equal; title("Coronal (const. y)");     pause(0.005); end
    for i=1:1:2*resolution(1); imagesc(squeeze(B1deg(i,:,:))); axis equal; title("Sagittal (const. x)");    pause(0.005); end
    pause(0.5);
    imagesc(squeeze(B1deg(:,:,40))); axis equal; title("Transversal (z=40)"); pause(1); 
    imagesc(squeeze(B1deg(:,50,:))); axis equal; title("Coronal  (y=50)");    pause(1);
    imagesc(squeeze(B1deg(50,:,:))); axis equal; title("Sagittal (x=50)");    pause(1);
    close all
end

%% Cut to correct resolution in kSpace
fprintf('FFT to kSpace, truncate, FFT back... \n');

% FFT -> kSpace
B1deg(:,:,:) = ifft(B1deg(:,:,:),[],1);
B1deg(:,:,:) = ifft(B1deg(:,:,:),[],2);
B1deg(:,:,:) = ifft(B1deg(:,:,:),[],3);
B1deg = fftshift(fftshift(fftshift(B1deg,1),2),3); 

% Cut
B1deg = B1deg( ... 
            size(B1deg,1)/4+1:size(B1deg,1)*3/4, ...
            size(B1deg,2)/4+1:size(B1deg,2)*3/4, ...
            ceil(size(B1deg,3)/4+1):ceil(size(B1deg,3)*3/4));         
     
% FFT -> iSpace
B1deg = ifftshift(ifftshift(ifftshift(B1deg,1),2),3); 
B1deg(:,:,:) = abs(fft(fft(fft(B1deg(:,:,:),[],1),[],2),[],3));  
% fprintf('%34.2f\n', toc);

%%
B1deg = B1deg .* resampleobject(mask, resolution);

%% Plots
if plotting == 1
    close all; for i=1:1:resolution(3); imagesc(squeeze(abs(B1deg(:,:,i)))); axis equal; title("Transversal (const. z)"); pause(0.02); end
    close all; for i=1:1:resolution(2); imagesc(squeeze(abs(B1deg(:,i,:)))); axis equal; title("Coronal (const. y)"); pause(0.01); end
    close all; for i=1:1:resolution(1); imagesc(squeeze(abs(B1deg(i,:,:)))); axis equal; title("Sagittal (const. x)"); pause(0.01); end
    close all;
end

%% Create metabolite-specific correction map for grey and white matter
TR    = 0.45;                               % 450 ms
Mzero = 1.00;                               % Normalized M0
B1rad = B1deg*pi/180;                       % Flip angle map (degree -> radians)

% T1 times for different metabolites in GM and WM [s]
% See Hangel 2021 https://analyticalsciencejournals.onlinelibrary.wiley.com/doi/full/10.1002/nbm.4596
% Asp intentionally omitted
Mets=["tCho" "tCr" "GABA" "Glu" "Gln" "Gly" "GSH" "mIns" "NAA" "NAAG" "Ser" "Tau"];	% "" necessary so the entries are treated as strings ('' are for character arrays) - only works in newer MATLAB versions (at least 2017+)
%     tCho  tCr   GABA  Glu   Gln   Gly   GSH   mIns  NAA   NAAG  Ser   Tau  
T1GM=[1.510 1.780 1.100 1.610 1.540 1.400 1.140 1.280 1.535 1.210 1.400 2.150];   
T1WM=[1.320 1.740 1.200 1.750 1.740 1.400 1.060 1.190 1.545 0.940 1.400 2.090];
TR  =[0.450 0.450 0.450 0.450 0.450 0.450 0.450 0.450 0.450 0.450 0.450 0.450];

% Load GM and WM maps for weighting
GMmap = read_RawFiles(sprintf('%s/maps/Extra/GM_CSI_map.raw',out_dir),Par.CSI.nFreqEnc, Par.CSI.nPhasEnc, Par.CSI.nPartEnc*Par.CSI.nSLC, 'float');
WMmap = read_RawFiles(sprintf('%s/maps/Extra/WM_CSI_map.raw',out_dir),Par.CSI.nFreqEnc, Par.CSI.nPhasEnc, Par.CSI.nPartEnc*Par.CSI.nSLC, 'float');

% %%% B1/T1 correction %%%
% Source of B1 corr formula: Bernstein: Handbook of MRI Pulse Sequences, equation 11.51 (Chapter: Signal Acq. and K-Space Sampling)
% https://www.sciencedirect.com/book/9780120928613/handbook-of-mri-pulse-sequences

for i=1:length(Mets)
CorrectionMaps.GM.(Mets(i)) = Mzero * sin(B1rad) * ( 1-exp(-TR(i)/T1GM(i)) ) ./ ( 1-cos(B1rad)*exp(-TR(i)/T1GM(i)) );
CorrectionMaps.WM.(Mets(i)) = Mzero * sin(B1rad) * ( 1-exp(-TR(i)/T1WM(i)) ) ./ ( 1-cos(B1rad)*exp(-TR(i)/T1WM(i)) );
CorrectionMaps.Combined.(Mets(i)) = GMmap .* CorrectionMaps.GM.(Mets(i)) + WMmap .* CorrectionMaps.WM.(Mets(i));
end

% %%% T1 correction only %%% (assume constant flip angle alpha=39°)
alphaWater = 39 * pi/180; % radians
AlphaMapWater = alphaWater * ones(size(B1rad));

for i=1:length(Mets)
CorrectionMaps_T1only.GM.(Mets(i)) = Mzero * sin(AlphaMapWater) * ( 1-exp(-TR(i)/T1GM(i)) ) ./ ( 1-cos(AlphaMapWater)*exp(-TR(i)/T1GM(i)) );
CorrectionMaps_T1only.WM.(Mets(i)) = Mzero * sin(AlphaMapWater) * ( 1-exp(-TR(i)/T1WM(i)) ) ./ ( 1-cos(AlphaMapWater)*exp(-TR(i)/T1WM(i)) );
CorrectionMaps_T1only.Combined.(Mets(i)) =  GMmap .* CorrectionMaps_T1only.GM.(Mets(i)) + ...
                                            WMmap .* CorrectionMaps_T1only.WM.(Mets(i));
end

% T1 correction only (LEGACY)
% for i=1:length(Mets)
% CorrectionMaps_T1only.GM.(Mets(i)) = (1-exp(-TR(i)/T1GM(i)));
% CorrectionMaps_T1only.WM.(Mets(i)) = (1-exp(-TR(i)/T1WM(i)));
% CorrectionMaps_T1only.Combined.(Mets(i)) =  GMmap .* CorrectionMaps_T1only.GM.(Mets(i)) + ...
%                                             WMmap .* CorrectionMaps_T1only.WM.(Mets(i));
% end

%% Analogously, create water correction map for grey and white matter
T1GM_water   = 2.000;
T1WM_water   = 1.550;
TR           = 0.200;
B1rad_water  = 27/39 * B1rad;   % flip angle for water is 27° instead of 39°

% %%% B1/T1 correction %%%
CorrectionMaps.GM.water         = Mzero * sin(B1rad_water) * ( 1-exp(-TR/T1GM_water) ) ./ ( 1-cos(B1rad_water)*exp(-TR/T1GM_water) );
CorrectionMaps.WM.water         = Mzero * sin(B1rad_water) * ( 1-exp(-TR/T1WM_water) ) ./ ( 1-cos(B1rad_water)*exp(-TR/T1WM_water) );
CorrectionMaps.Combined.water	= GMmap .* CorrectionMaps.GM.water + WMmap .* CorrectionMaps.WM.water;

% %%% T1 correction only %%% (assume constant flip angle alpha=39°)
alphaWater    = 27 * pi/180; % radians
AlphaMap = alphaWater * ones(size(B1rad_water));

CorrectionMaps_T1only.GM.water      = Mzero * sin(AlphaMap) * ( 1-exp(-TR/T1GM_water) ) ./ ( 1-cos(AlphaMap)*exp(-TR/T1GM_water) );
CorrectionMaps_T1only.WM.water      = Mzero * sin(AlphaMap) * ( 1-exp(-TR/T1WM_water) ) ./ ( 1-cos(AlphaMap)*exp(-TR/T1WM_water) );
CorrectionMaps_T1only.Combined.water= GMmap .* CorrectionMaps_T1only.GM.water + WMmap .* CorrectionMaps_T1only.WM.water;


% T1 correction only (LEGACY)
% CorrectionMaps_T1only.GM.water = (1-exp(-TR/T1GM_water));
% CorrectionMaps_T1only.WM.water = (1-exp(-TR/T1WM_water));
% CorrectionMaps_T1only.Combined.water =  GMmap .* CorrectionMaps_T1only.GM.water + ...
%                                             WMmap .* CorrectionMaps_T1only.WM.water;


%% Save general maps (B1, slab, mask etc.) for later viewing
fprintf('Writing some raw files to Extra...\n');

path = sprintf('%s/maps/Extra/B1c_slab_deg.raw',out_dir);
fid = fopen(path,'w+'); fwrite(fid,slab3d,'float'); fclose(fid);  

path = sprintf('%s/maps/Extra/B1c_B1map_uncorrected_resampled2csi.raw',out_dir); % no voltage correction, no angle normalization.
fid = fopen(path,'w+'); fwrite(fid, resampleobject(B1map, resolution), 'float'); fclose(fid);  

path = sprintf('%s/maps/Extra/B1c_B1deg.raw',out_dir);
fid = fopen(path,'w+'); fwrite(fid,B1deg,'float'); fclose(fid);  

path = sprintf('%s/maps/Extra/B1c_B1rad.raw',out_dir);
fid = fopen(path,'w+'); fwrite(fid,B1rad,'float'); fclose(fid);  

path = sprintf('%s/maps/Extra/B1c_mask.raw',out_dir);
fid = fopen(path,'w+'); fwrite(fid, resampleobject(mask, resolution), 'float'); fclose(fid);  


mask_slice = resampleobject(mask, resolution);
mask_slice(:,:,1:26)=0;
mask_slice(:,:,28:39)=0;

path = sprintf('%s/maps/Extra/B1c_masksingleslice27.raw',out_dir);
fid = fopen(path,'w+'); fwrite(fid, mask_slice, 'float'); fclose(fid);  

fprintf('B1_correction.m completed!\n');

%% Legacy: Write to raw file and wrap up
% path=sprintf('%s/B1correction.raw',tmp_dir);
% fid=fopen(path,'w+'); fwrite(fid,B1norm(:,:,:),'float'); fclose(fid);
% fprintf('Next, run this in the terminal:\n'); 
% fprintf('cd %s\n', tmp_dir);
% fprintf('/opt/minc/1.9.18/bin/rawtominc -float -clobber -like csi_template.mnc -input B1correction.raw B1correction.mnc\n');
% fprintf('register B1correction.mnc magnitude.mnc\n');

end
