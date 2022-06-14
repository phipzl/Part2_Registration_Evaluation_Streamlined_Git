%% 1. Load Data, Return to Invoking Script if Necessary

load([out_dir '/CombinedCSI.mat'])

if(~compute_SNR_flag && ~exist('NoiseScalingMatrix_spectral','var'))
	return		% to the calling script, without doing nothing.
end
mkdir(sprintf('%s/SNR_Computations',out_dir))
save([out_dir '/SNR_Computations/AllSNRMaps.mat'], 'out_dir');



%% 1D. DEBUG MODE: Create mask

% InData.mask = zeros(size(InData.mask));
% InData.mask(8,8,5) = 1;



%% 2. Compute SNR with own program

if(compute_SNR_flag)
	display([ char(10) char(10) 'Compute SNR Using Home-Brewed Method.'])
    
    % 2.1 Variable Renaming
    InData.csi = csi;
    InData.mask = mask;
    InData.Linewidth = MetData_extra(:,:,:,1);
    LCM_phasemap = MetData_extra(:,:,:,4);

    
    % 2.2 Phase Data with LCM-phasemap
    display([ char(10) char(10) 'PHASE CSI DATA WITH LCM PHASE'])
    LCM_phasemap = deg2rad(LCM_phasemap);    
    InData.csi = InData.csi .* repmat(exp(1i*LCM_phasemap),[1 1 1 size(InData.csi,4)]);
    %InData.csi = InData.csi .* repmat(exp((1i*(LCM_phasemap-pi*0.00))),[1 1 1 size(InData.csi,4)]);   %% GH: phase for the different slices!
    clear LCM_phasemap

    
    
    % 2.2.D DEBUG MODE: Display phasemap and CSI phase
    % figure
    % imagesc(-LCM_phasemap)
    % figure
    % imagesc(rad2deg(angle(squeeze(csi(:,:,1,1)))))
    % waitforbuttonpress
    


  % 2.3 Compute SNR
    display([ char(10) char(10) 'COMPUTE SNR FOR EACH VOXEL'])

    % Create struct for SNR-computation function
    OutInfo.out_dir = sprintf('%s/SNR_Computations',out_dir);
    OutInfo.quiet = 0;
    OutInfo.print_individual_spectra_flag = print_individual_spectra_flag; clear print_individual_spectra_flag

    [SNR_mat,Shift_mat] = compute_SNR_matrix(InData,OutInfo,ReadInInfo.Par.LarmorFreq,ReadInInfo.Par.Dwelltime*2,Par.Flags.use_phantom_flag, compute_SNR_ControlFile);

    save([out_dir '/SNR_Computations/AllSNRMaps.mat'], 'SNR_mat','Shift_mat','-append');


    clear InData OutInfo 
    
end



%% 3. Compute Spectral and Time SNR with Adapted Pseudo-Replica Method NAA

if(exist('NoiseScalingMatrix_spectral','var'))
	display([ char(10) char(10) 'Compute SNR Using Adapted Pseudo Replica Method: NAA.'])
    
    
    % 3.1 Time SNR
    Signal_name = 'NAA+NAAG';
    Signal_pos = find(logical(cellfun(@numel,regexpi(MetData_amp_title, Signal_name))));
    if(isempty(Signal_pos))
        fprintf('\n%s not found. Compute SNR for NAA instead. \n',Signal_name)
        Signal_pos = find(logical(cellfun(@numel,regexpi(MetData_amp_title, 'NAA'))));
    end
    SNR_time_NAA = squeeze(MetData_amp(:,:,:,Signal_pos)) ./ NoiseScalingMatrix_time;
    SNR_time_NAA(SNR_time_NAA == 0) = NaN;

    
    
    

    % 3.2 Spectral SNR (NAA)
    Signal_spectral = zeros([size(csi,1) size(csi,2) size(csi,3)]);
    NAARegion_SP_done = false;
    FWHM_NAA = zeros([size(csi,1) size(csi,2) size(csi,3)]);
    for z = 1:size(csi,3)    
    	fprintf('--- %i ',z);
        for y = 1:size(csi,2)
            for x = 1:size(csi,1)

                
                voxel_raw_in = sprintf('%s/spectra/CoordFiles/%s_x%02d_y%02d_z%02d.coord', local_folder, Par.CSI.PatName, x, y, z);

                if(~exist(voxel_raw_in,'file'))
                    Signal_spectral(x,y,z) = NaN;
                    FWHM_NAA(x,y,z) = NaN;
                    continue;

                else

                    [ppm,spec,base,naa] = read_coord_file_1_1(voxel_raw_in);

                    if(ppm == 0 | isempty(naa))
                        Signal_spectral(x,y,z) = NaN;
                        FWHM_NAA(x,y,z) = NaN;
                        continue
                    end                   
                    if(~SubBas_flag)
                        spec = spec - base;
			naa = naa - base;
                    end
                    if(~NAARegion_SP_done)
                        NAARegion_SP = find(min(abs(ppm - 1.9)) == abs(ppm - 1.9));
                        NAARegion_SP(2) = find(min(abs(ppm - 2.1)) == abs(ppm - 2.1));
                        NAARegion_SP_done = true;
                    end
                    Signal_spectral(x,y,z) = max(spec(NAARegion_SP(2):NAARegion_SP(1)));

%                     figure; plot(spec); hold on; plot(base,'-r'); hold off
%                     waitforbuttonpress
%                     close gcf
                    
   %                 if(size(naa,1)>1 && Par.Flags.FirstOrderPhaseCorr_flag)
    %                    data = [ppm,naa];
     %                   FWHM_NAA(x,y,z)=fwhm(data);
      %              else
       %                 FWHM_NAA(x,y,z) = NaN;
                        
        %            end
 		 if (size(naa,1)>1)
                        FWHM_NAA(x,y,z)=fwhm(ppm,naa,size(csi,4));
                        continue
                    else
                        FWHM_NAA(x,y,z) = NaN;
                        continue
                    end

                end
                
                
            end
        end
    end
    fprintf('---\n');
    
    
    SNR_spectral_NAA = Signal_spectral ./ NoiseScalingMatrix_spectral;
    

    
    % 3.3 Clip SNRs
    SNR_spectral_NAA(SNR_spectral_NAA < 0) = NaN;
    SNR_mat_Reshape = reshape(SNR_spectral_NAA, [numel(SNR_spectral_NAA) 1]);            
    SNR_mat_MedMad = nanmedian_own(SNR_mat_Reshape) + 13*mad_own(SNR_mat_Reshape,1);                  % clip values that are 13 median-absolute-deviations away from the median.
    SNR_spectral_NAA(SNR_spectral_NAA > repmat(SNR_mat_MedMad,size(SNR_spectral_NAA))) = NaN;
    SNR_mat_Reshape = reshape(SNR_time_NAA, [numel(SNR_time_NAA) 1]);            
    SNR_mat_MedMad = nanmedian_own(SNR_mat_Reshape) + 13*mad_own(SNR_mat_Reshape,1);                  % clip values that are 13 median-absolute-deviations away from the median.
    SNR_time_NAA(SNR_time_NAA > repmat(SNR_mat_MedMad,size(SNR_time_NAA))) = NaN;    
    
    if(Par.Flags.FirstOrderPhaseCorr_flag)
        FWHM_NAA(FWHM_NAA < 0) = NaN;
        FWHM_mat_Reshape = reshape(FWHM_NAA, [numel(FWHM_NAA) 1]);            
        FWHM_mat_MedMad = nanmedian_own(FWHM_mat_Reshape) + 13*mad_own(FWHM_mat_Reshape,1);                  % clip values that are 13 median-absolute-deviations away from the median.
        FWHM_NAA(FWHM_NAA > repmat(FWHM_mat_MedMad,size(FWHM_NAA))) = NaN;
    end
    
%    fprintf('\nSize of SNR_spectral_NAA: ');
%    size(SNR_spectral_NAA)
%    fprintf('\nSize of csi: ');
%    size(csi)
%    fprintf('\n');
    
fprintf('\nCreate SNR for slices: ');    
    % 3.4 Create SNR Images
	for z = 1:size(csi,3)
        fprintf('%i ',z);
        SNRMap_fig = figure('visible','off');
        imagesc(squeeze(SNR_spectral_NAA(:,:,z)))
        colorbar
        saveas(SNRMap_fig,sprintf('%s/SNR_Computations/SNR_spectral_slice%d', out_dir,z),'epsc2')
        close(SNRMap_fig)

        SNRMap_fig = figure('visible','off');
        imagesc(squeeze(SNR_time_NAA(:,:,z)))
        colorbar
        saveas(SNRMap_fig,sprintf('%s/SNR_Computations/SNR_time_slice%d', out_dir,z),'epsc2')
        close(SNRMap_fig)
        
        if(Par.Flags.FirstOrderPhaseCorr_flag)
            FWHMMap_fig = figure('visible','off');
            imagesc(squeeze(FWHM_NAA(:,:,z)))
            colorbar
            saveas(FWHMMap_fig,sprintf('%s/SNR_Computations/FWHM_slice%d', out_dir,z),'epsc2')
            close(FWHMMap_fig)
        end
        
        if(exist('g_FactorMap','var'))
            g_fig = figure('visible','off');
            imagesc(squeeze(g_FactorMap(:,:,z)))
            colorbar
            saveas(g_fig,sprintf('%s/SNR_Computations/g_FactorMap_slice%d', out_dir,z),'epsc2')
            close(g_fig)            
        end
        
        
	end
    
    
    % 3.5 Save to File
	save([out_dir '/SNR_Computations/AllSNRMaps.mat'], 'SNR_spectral_NAA','SNR_time_NAA','-append');
    if(Par.Flags.FirstOrderPhaseCorr_flag)
  		save([out_dir '/SNR_Computations/AllSNRMaps.mat'], 'FWHM_NAA','-append');
	end
    if(exist('g_FactorMap','var'))
        save([out_dir '/SNR_Computations/AllSNRMaps.mat'], 'g_FactorMap','-append');
    end	
    
    clear Signal_name Signal_pos Signal_spectral NAARegion_SP_done x y z voxel_raw_in ppm spec base naa NAARegion_SP SNR_mat_Reshape FWHM_mat_Reshape SNR_mat_MedMad FWHM_mat_MedMad SNRMap_fig FWHMMap_fig g_fig
    
    
end



%% 3. Compute Spectral and Time SNR with Adapted Pseudo-Replica Method Cr


if(exist('NoiseScalingMatrix_spectral','var'))
	display([ char(10) char(10) 'Compute SNR Using Adapted Pseudo Replica Method: Cr.'])
    
  
    
    % 3.1 Time SNR
    Signal_name = 'Cr\+PCr';
    Signal_pos = find(logical(cellfun(@numel,regexpi(MetData_amp_title, Signal_name))));
    if(isempty(Signal_pos))
        fprintf('\n%s not found. Compute SNR for NAA instead. \n',Signal_name)
        Signal_pos = find(logical(cellfun(@numel,regexpi(MetData_amp_title, 'NAA'))));
    end
    SNR_time_Cr = squeeze(MetData_amp(:,:,:,Signal_pos)) ./ NoiseScalingMatrix_time;
    SNR_time_Cr(SNR_time_Cr == 0) = NaN;

    
    
    

    % 3.2 Spectral SNR (Cr)
    Signal_spectral = zeros([size(csi,1) size(csi,2) size(csi,3)]);
    NAARegion_SP_done = false;
    FWHM_Cr = zeros([size(csi,1) size(csi,2) size(csi,3)]);
    for z = 1:size(csi,3)
    	fprintf('--- %i ',z);
        for y = 1:size(csi,2)
            for x = 1:size(csi,1)

                
                voxel_raw_in = sprintf('%s/spectra/CoordFiles/%s_x%02d_y%02d_z%02d.coord', local_folder, Par.CSI.PatName, x, y, z);

                if(~exist(voxel_raw_in,'file'))
                    Signal_spectral(x,y,z) = NaN;
                    FWHM_Cr(x,y,z) = NaN;
                    continue;

                else

                    [ppm,spec,base,naa] = read_coord_file_1_1_cr(voxel_raw_in);

                    if(ppm == 0 | isempty(naa))
                        Signal_spectral(x,y,z) = NaN;
                        FWHM_Cr(x,y,z) = NaN;
                        continue
                    end                   
                    if(~SubBas_flag)
                        spec = spec - base;
			naa = naa - base;
                    end
                    if(~NAARegion_SP_done)
                        NAARegion_SP = find(min(abs(ppm - 2.9)) == abs(ppm - 2.9));
                        NAARegion_SP(2) = find(min(abs(ppm - 3.1)) == abs(ppm - 3.1));
                        NAARegion_SP_done = true;
                    end
                    Signal_spectral(x,y,z) = -min(spec(NAARegion_SP(2):NAARegion_SP(1)));

%                     figure; plot(spec); hold on; plot(base,'-r'); hold off
%                     waitforbuttonpress
%                     close gcf
                    
   %                 if(size(naa,1)>1 && Par.Flags.FirstOrderPhaseCorr_flag)
    %                    data = [ppm,naa];
     %                   FWHM_Cr(x,y,z)=fwhm(data);
      %              else
       %                 FWHM_Cr(x,y,z) = NaN;
                        
        %            end
 		 if (size(naa,1)>1)
                        FWHM_Cr(x,y,z)=fwhm_cr(ppm,naa,size(csi,4));
                        continue
                    else
                        FWHM_Cr(x,y,z) = NaN;
                        continue
                    end

                end
                
                
            end
        end
    end
    fprintf('---\n');
    SNR_spectral_Cr = Signal_spectral ./ NoiseScalingMatrix_spectral;
    
    
    % 3.3 Clip SNRs
    SNR_spectral_Cr(SNR_spectral_Cr < 0) = NaN;
    SNR_mat_Reshape = reshape(SNR_spectral_Cr, [numel(SNR_spectral_Cr) 1]);            
    SNR_mat_MedMad = nanmedian_own(SNR_mat_Reshape) + 13*mad_own(SNR_mat_Reshape,1);                  % clip values that are 13 median-absolute-deviations away from the median.
    SNR_spectral_Cr(SNR_spectral_Cr > repmat(SNR_mat_MedMad,size(SNR_spectral_Cr))) = NaN;
    SNR_mat_Reshape = reshape(SNR_time_Cr, [numel(SNR_time_Cr) 1]);            
    SNR_mat_MedMad = nanmedian_own(SNR_mat_Reshape) + 13*mad_own(SNR_mat_Reshape,1);                  % clip values that are 13 median-absolute-deviations away from the median.
    SNR_time_Cr(SNR_time_Cr > repmat(SNR_mat_MedMad,size(SNR_time_Cr))) = NaN;    
    
    if(Par.Flags.FirstOrderPhaseCorr_flag)
        FWHM_Cr(FWHM_Cr < 0) = NaN;
        FWHM_mat_Reshape = reshape(FWHM_Cr, [numel(FWHM_Cr) 1]);            
        FWHM_mat_MedMad = nanmedian_own(FWHM_mat_Reshape) + 13*mad_own(FWHM_mat_Reshape,1);                  % clip values that are 13 median-absolute-deviations away from the median.
        FWHM_Cr(FWHM_Cr > repmat(FWHM_mat_MedMad,size(FWHM_Cr))) = NaN;
    end
    
    % 3.4 Create SNR Images
	for z = 1:size(csi,3)
        SNRMap_fig = figure('visible','off');
        imagesc(squeeze(SNR_spectral_Cr(:,:,z)))
        colorbar
        saveas(SNRMap_fig,sprintf('%s/SNR_Computations/SNR_spectral_slice%d', out_dir,z),'epsc2')
        close(SNRMap_fig)

        SNRMap_fig = figure('visible','off');
        imagesc(squeeze(SNR_time_Cr(:,:,z)))
        colorbar
        saveas(SNRMap_fig,sprintf('%s/SNR_Computations/SNR_time_slice%d', out_dir,z),'epsc2')
        close(SNRMap_fig)
        
        if(Par.Flags.FirstOrderPhaseCorr_flag)
            FWHMMap_fig = figure('visible','off');
            imagesc(squeeze(FWHM_Cr(:,:,z)))
            colorbar
            saveas(FWHMMap_fig,sprintf('%s/SNR_Computations/FWHM_slice%d', out_dir,z),'epsc2')
            close(FWHMMap_fig)
        end
        
        if(exist('g_FactorMap','var'))
            g_fig = figure('visible','off');
            imagesc(squeeze(g_FactorMap(:,:,z)))
            colorbar
            saveas(g_fig,sprintf('%s/SNR_Computations/g_FactorMap_slice%d', out_dir,z),'epsc2')
            close(g_fig)            
        end
        
        
	end
    
    
    % 3.5 Save to File
	save([out_dir '/SNR_Computations/AllSNRMaps.mat'], 'SNR_spectral_Cr','SNR_time_Cr','-append');
    if(Par.Flags.FirstOrderPhaseCorr_flag)
  		save([out_dir '/SNR_Computations/AllSNRMaps.mat'], 'FWHM_Cr','-append');
	end
    if(exist('g_FactorMap','var'))
        save([out_dir '/SNR_Computations/AllSNRMaps.mat'], 'g_FactorMap','-append');
    end	
    
    clear Signal_name Signal_pos Signal_spectral NAARegion_SP_done x y z voxel_raw_in ppm spec base naa NAARegion_SP SNR_mat_Reshape FWHM_mat_Reshape SNR_mat_MedMad FWHM_mat_MedMad SNRMap_fig FWHMMap_fig g_fig
    
    
end










%% 5. Write matrices to a file
display([ char(10) char(10) 'WRITE SNR AND SHIFT MAP'])



if(compute_SNR_flag)
    SNR_file_fid = fopen(sprintf('%s/maps/Extra/SNR_matlab_map.raw',out_dir),'w');
    Shift_file_fid = fopen(sprintf('%s/maps/Extra/Shift_matlab_map.raw',out_dir),'w');
    FWHM_NAA_file_fid = fopen(sprintf('%s/maps/Extra/FWHM_matlab_map.raw',out_dir),'w');
    fwrite(SNR_file_fid,SNR_mat,'float');
    fwrite(Shift_file_fid,Shift_mat,'float');
    fwrite(FWHM_NAA_file_fid,FWHM_NAA_mat,'float');
    fclose(SNR_file_fid);
    fclose(Shift_file_fid);
    fclose(FWHM_NAA_file_fid);
end


if(exist('NoiseScalingMatrix_spectral','var'))
    SNR_spectral_file_fid = fopen(sprintf('%s/maps/Extra/SNR_NAA_PseudoReplica_spectral_map.raw',out_dir),'w');
    SNR_time_file_fid = fopen(sprintf('%s/maps/Extra/SNR_NAA_PseudoReplica_time_map.raw',out_dir),'w');
    FWHM_NAA_file_fid = fopen(sprintf('%s/maps/Extra/FWHM_NAA_map.raw',out_dir),'w');
    fwrite(SNR_spectral_file_fid,SNR_spectral_NAA,'float');
    fwrite(SNR_time_file_fid,SNR_time_NAA,'float');
    fwrite(FWHM_NAA_file_fid,FWHM_NAA,'float');
    fclose(SNR_spectral_file_fid);
    fclose(SNR_time_file_fid);
    fclose(FWHM_NAA_file_fid);
end

if(exist('NoiseScalingMatrix_spectral','var'))
    SNR_Cr_spectral_file_fid = fopen(sprintf('%s/maps/Extra/SNR_Cr_PseudoReplica_spectral_map.raw',out_dir),'w');
    SNR_Cr_time_file_fid = fopen(sprintf('%s/maps/Extra/SNR_Cr_PseudoReplica_time_map.raw',out_dir),'w');
    FWHM_Cr_file_fid = fopen(sprintf('%s/maps/Extra/FWHM_Cr_map.raw',out_dir),'w');
    fwrite(SNR_Cr_spectral_file_fid,SNR_spectral_Cr,'float');
    fwrite(SNR_Cr_time_file_fid,SNR_time_Cr,'float');
    fwrite(FWHM_Cr_file_fid,FWHM_Cr,'float');
    fclose(SNR_Cr_spectral_file_fid);
    fclose(SNR_Cr_time_file_fid);
    fclose(FWHM_Cr_file_fid);
end



if(exist('SNR_mat','var'))

end	

if(exist('FWHM_NAA_mat','var'))

end	





%% POSTPARATIONS




