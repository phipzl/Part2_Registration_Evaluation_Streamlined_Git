%% 0. DEFINITIONS, PREPARATIONS

close all; clearvars -except tmp_dir; clear functions;

%% 1. Run Parameter2.m
fprintf('Checkpoint 1\n');


run([tmp_dir '/Parameter2.m'])
load([out_dir '/CombinedCSI.mat'],'mask'); % Add ",'csi')" if CombinedCSI.mat is used for spectra 
load([out_dir '/Parameters.mat']);


%% 2. Get the VOI size
fprintf('Checkpoint 2\n');
fn = transpose(fieldnames(Par.CSI));
for fn_dummy = fn
    eval([fn_dummy{:} ' = Par.CSI.' fn_dummy{:} ';']);
end
clear fn fn_dummy

% Added - difference if VOI exist or not
if(FoV_Read == VoI_Read)
    VOI_X_MIN = 1;
    VOI_X_MAX = nFreqEnc;
    VOI_Y_MIN = 1;
    VOI_Y_MAX = nPhasEnc;
    VOI_Z_MIN = 1;
    VOI_Z_MAX = nPartEnc;
else
    VOI_X_MIN = floor((FoV_Read(1)-VoI_Read(1))/(2*FoV_Read(1)/nFreqEnc)+0.5);
    VOI_X_MAX = ceil((FoV_Read(1)+VoI_Read(1))/(2*FoV_Read(1)/nFreqEnc)+0.5);
    VOI_Y_MIN = floor((FoV_Phase(1)-VoI_Phase(1))/(2*FoV_Phase(1)/nPhasEnc)+0.5);
    VOI_Y_MAX = ceil((FoV_Phase(1)+VoI_Phase(1))/(2*FoV_Phase(1)/nPhasEnc)+0.5);
    VOI_Z_MIN = floor((FoV_Partition-VoI_Partition)/(2*FoV_Partition/(nPartEnc*nSLC))+0.5);
    VOI_Z_MAX = ceil((FoV_Partition+VoI_Partition)/(2*FoV_Partition/(nPartEnc*nSLC))+0.5);
end

%% 3. Get the ppm Range - decides wheter to use full range of spectra or only chosen region
fprintf('Checkpoint 3\n');

ppm_start = regexp(Par.LCMControl.PPMST,'\d*\.?\d*','match');
ppm_start = str2num(ppm_start{:});
ppm_end = regexp(Par.LCMControl.PPMEND,'\d*\.?\d*','match');
ppm_end = str2num(ppm_end{:});

%% DEBUG FFT the data from CombinedCSI.mat %%%% 
% % COMMENT - might be used in version where spectra are taken from
% CombinedCSI.mat rather than from coord files
% 
% % csi_fft = fftshift(fft(csi,[],4),4);

%% 4. CREATE A LIST WITH ALL COORD-FILES
fprintf('Checkpoint 4\n');

cur_dir = cd(sprintf('%s/spectra/CoordFiles',local_folder));                                    % save current directory and then go to directory out_dir_spectra
coord_list = struct2cell(dir(sprintf('%s/spectra/CoordFiles/*.coord',local_folder)));           % dir(folder) creates a struct of all matching files; the structure fields are: name, date, bytes, isdir, datenum; create a cell out of struct
coord_list = coord_list(1,:);                                                   % only the first entry (the former .name, that is now the first row) is of interest.
cd(sprintf('%s',cur_dir)); 
   

%% 5. READ SPECTRA OF ALL COORD files
fprintf('Checkpoint 5\n');

%determin number of LCmodel spectral sample points
extract_samples = fileread(sprintf('%s/spectra/CoordFiles/%s', local_folder, coord_list{5})); % for some reason, in first coord files, there are no data...
[LCmodel_samples_str dummy] = regexp(extract_samples,'[0-9]+(?= points on ppm-axis = NY)','match','split', 'once'); LCmodel_samples = str2num(LCmodel_samples_str);

%calculate the start and end ppm value if neccessary for LCmodel plots
if (strcmpi(spectra_stack_range,'fullrange') == 1)
    ppm_axis_first = 1;
    ppm_axis_last = LCmodel_samples;   
else
    ppm_start_value=spectra_stack_range(1);
    ppm_end_value=spectra_stack_range(2);
%     ppm_axis_first = round((ppm_end_value-ppm_end)/((ppm_start-ppm_end)/LCmodel_samples));
%     ppm_axis_last = round((ppm_start_value-ppm_end)/((ppm_start-ppm_end)/LCmodel_samples));
ppm_axis_first = floor((ppm_start-ppm_start_value)/((ppm_start-ppm_end)/LCmodel_samples));
ppm_axis_last = ceil((ppm_start-ppm_end_value)/((ppm_start-ppm_end)/LCmodel_samples));
end

%% 6. Read in mask.raw 
fprintf('Checkpoint 6\n');

mask_bin = read_RawFiles([out_dir '/maps/mask.raw'],size(mask,1),size(mask,2),size(mask,3),'float32');
%rotate it by 90 degrees
%mask_bin = rot90(mask_bin,-1);
%% 7. Create dummy matrices
fprintf('Checkpoint 7\n');

%preallocate memory for data - thats faster
ppm_axis    = NaN(size(mask,1),size(mask,2),size(mask,3),LCmodel_samples);
spectra_pc  = NaN(size(mask,1),size(mask,2),size(mask,3),LCmodel_samples);
spectra_f   = NaN(size(mask,1),size(mask,2),size(mask,3),LCmodel_samples);
baseline    = zeros(size(mask,1),size(mask,2),size(mask,3),LCmodel_samples);
          
%% 8. Apply mask
fprintf('Checkpoint 8\n');
%%%% if full FOV is used, export spectra solely within brain mask %%%%%%%%%%%
%%%% If VOI exists, only spectra within VOI are exported          %%%%%%%%%%%

% if VOI mask is set, read only VOI spectra
if (Par.Flags.mask_flag == 1)
    z_min=VOI_Z_MIN; z_max=VOI_Z_MAX; y_min=VOI_Y_MIN; y_max=VOI_Y_MAX; x_min=VOI_X_MIN; x_max=VOI_X_MAX;
else
    z_min=1; z_max=size(mask,3); y_min=1; y_max=size(mask,2); x_min=1; x_max=size(mask,1);
end 

%%%% COMENTED OUT - VERSION WITH CombinedCSI.mat
% % create NaN where mask is zero
% for z=z_min:z_max
%     for y=y_min:y_max
%         for x=x_min:x_max
%             if(mask_bin(x,y,z) == 1)
%                 continue;
%             else
%                 csi_fft(x,y,z,:) = NaN;
%             end
%         end
%     end
% end

%% 9. read COORD files and store data in matrix
fprintf('Checkpoint 9\n');
% Differ between 2D and 3D data
if (ThreeD_flag == 0)
    z=1;
    for y=y_min:y_max
        for x=x_min:x_max
            %check if file exists at all
            voxel_raw_in = sprintf('%s/spectra/CoordFiles/%s_x%02d_y%02d_z%02d.coord', local_folder, Par.CSI.PatName, x, y, z);
            fid_vox = fopen(voxel_raw_in,'r');
            if (fid_vox == -1)              %if file doesnt exist continue ...
                continue;
            else
                coord_ascii = fileread(voxel_raw_in);
                [dummy split_spectra] = regexp(coord_ascii, 'points on ppm-axis = NY|NY phased data points follow|NY points of the fit to the data follow|NY background values follow|[a-zA-Z ]+    Conc. =', 'match', 'split');
                
                no_fragments = size(split_spectra);
                if (no_fragments <5)
                    continue;
                end;
                
                %read, convert, and store spectral information in matrix
                %ppm scale
                [ppm_axis_current dummy] = regexp(split_spectra{2},'[0-9.E+-]+','match','split'); ppm_axis(x,y,z,:) = cellfun(@str2num,ppm_axis_current);
                %phased corrected data
                [spectra_pc_current dummy] = regexp(split_spectra{3},'[0-9.E+-]+','match','split'); spectra_pc(x,y,z,:) = cellfun(@str2num,spectra_pc_current);
                %fitted data
                [spectra_f_current dummy] = regexp(split_spectra{4},'[0-9.E+-]+','match','split'); spectra_f(x,y,z,:) = cellfun(@str2num,spectra_f_current);
                %add baseline
                if(isfield(Par.LCMControl,'SUBBAS') && isempty(regexpi(Par.LCMControl.SUBBAS,'\s?=\s?T')))              % True only if 'SUBBAS = F'. \s: whitespace char, ?: 0 or 1 times
                    [baseline_current dummy] = regexp(split_spectra{5},'[0-9.E+-]+','match','split'); baseline(x,y,z,:) = cellfun(@str2num,baseline_current);
                end
            end
            fclose(fid_vox);
        end
    end
else
    for z=z_min:z_max
        for y=y_min:y_max
            for x=x_min:x_max
                %check if file exists at all
                voxel_raw_in = sprintf('%s/spectra/CoordFiles/%s_x%02d_y%02d_z%02d.coord', local_folder, Par.CSI.PatName, x, y, z);
                fid_vox = fopen(voxel_raw_in,'r');
                if (fid_vox == -1)              %if file doesnt exist continue ...
                    continue;
                else
                    coord_ascii = fileread(voxel_raw_in);
                    [dummy split_spectra] = regexp(coord_ascii, 'points on ppm-axis = NY|NY phased data points follow|NY points of the fit to the data follow|NY background values follow|[a-zA-Z ]+    Conc. =', 'match', 'split');
                    
                    no_fragments = size(split_spectra);
                    if (no_fragments <5)
                        continue;
                    end;
                    
                    %read, convert, and store spectral information in matrix
                    %ppm scale
                    [ppm_axis_current dummy] = regexp(split_spectra{2},'[0-9.E+-]+','match','split'); ppm_axis(x,y,z,:) = cellfun(@str2num,ppm_axis_current);
                    %phased corrected data
                    [spectra_pc_current dummy] = regexp(split_spectra{3},'[0-9.E+-]+','match','split'); spectra_pc(x,y,z,:) = cellfun(@str2num,spectra_pc_current);
                    %fitted data
                    [spectra_f_current dummy] = regexp(split_spectra{4},'[0-9.E+-]+','match','split'); spectra_f(x,y,z,:) = cellfun(@str2num,spectra_f_current);
                    %add baseline
                    if(isfield(Par.LCMControl,'SUBBAS') && isempty(regexpi(Par.LCMControl.SUBBAS,'\s?=\s?T')))              % True only if 'SUBBAS = F'. \s: whitespace char, ?: 0 or 1 times
                        [baseline_current dummy] = regexp(split_spectra{5},'[0-9.E+-]+','match','split'); baseline(x,y,z,:) = cellfun(@str2num,baseline_current);
                    end
                end
                fclose(fid_vox);
            end
        end
    end
end

%perform baseline correction - Baseline is subtracted
spectra_pc_bc = spectra_pc - baseline;
spectra_f_bc = spectra_f - baseline;

%% 4. PLOT SPECTRA OF ALL COORD files PER SLICE in all 3 dimensions
% Differ between 2D and 3D data

if (ThreeD_flag == 0)
    
    ppm_split = max(max(max(max(ppm_axis(:,:,z,ppm_axis_first:ppm_axis_last))))) - min(min(min(min(ppm_axis(:,:,z,ppm_axis_first:ppm_axis_last)))));
    spec_split = max(max(max(max(spectra_pc_bc(:,:,z,ppm_axis_first:ppm_axis_last))))) -min(min(min(min(spectra_pc_bc(:,:,z,ppm_axis_first:ppm_axis_last)))));
    h1 = figure(1);
    %The section commented out is prepared for using spectra from
    %CombinedCSI.mat instead of COORD files
    %...........................................................................................
    %     ppm_split_comb = 400;
    %     spec_split_comb = max(max(max(max(real(csi_fft(:,:,z,1100:1499)))))) -min(min(min(min(real(csi_fft(:,:,z,1100:1499))))));
    %     ax_testing = 1:400;
    %     h2 = figure(2);
    %...........................................................................................
    
    title('phase and baseline corrected spectra + fit');          %write here which SLC is displayed
    % SPECTRUM - black
    for y=y_min:y_max
        for x=x_min:x_max
            figure(h1)
            dat = spectra_pc_bc(x,y,z,ppm_axis_first:ppm_axis_last);
            plot( -squeeze(ppm_axis(x,y,z,ppm_axis_first:ppm_axis_last))+ppm_split*x*1.2,squeeze(dat)-(y-1)*spec_split,'k', 'LineWidth', 0.3 ); hold on; axis off
            %             figure(h2)
            %             plot(ax_testing+ppm_split_comb*x*1.2,real(squeeze(csi_fft(x,y,z,1100:1499)))-(y-1)*spec_split_comb,'k', 'LineWidth', 0.3 ); hold on; axis off
        end
    end
    % FIT - red
    for y=y_min:y_max
        for x=x_min:x_max
            figure(h1)
            dat = spectra_f_bc(x,y,z,ppm_axis_first:ppm_axis_last);
            plot( -squeeze(ppm_axis(x,y,z,ppm_axis_first:ppm_axis_last))+ppm_split*x*1.2,squeeze(dat)-(y-1)*spec_split,'r', 'LineWidth', 0.2 ); hold on; axis off;
        end
    end
    
    saveas(h1,sprintf('%s/figures/%s_z%02d_orig+fit.eps', out_dir, Par.CSI.PatName, z), 'epsc');           %save figure
    saveas(h1,sprintf('%s/figures/%s_z%02d_orig+fit.fig', out_dir, Par.CSI.PatName, z), 'fig');           %save figure
    %     saveas(h2,sprintf('%s/figures/%s_z%02d_fromCombined.fig', out_dir, Par.CSI.PatName, z),'fig');     %save figure
    %     saveas(h2,sprintf('%s/figures/%s_z%02d_fit.eps', out_dir, Par.CSI.PatName, z), 'eps');           %save figure
    
    close (h1)
    
else
    %%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%
    %%%%%%%%%%%%%%%%%%%%%%%%%%%%%%   AXIAL SLICES  %%%%%%%%%%%%%%%%%%%%%%%%
    for z=z_min:z_max
        ppm_split = max(max(max(max(ppm_axis(:,:,z,ppm_axis_first:ppm_axis_last))))) - min(min(min(min(ppm_axis(:,:,z,ppm_axis_first:ppm_axis_last)))));
        spec_split = max(max(max(max(spectra_pc_bc(:,:,z,ppm_axis_first:ppm_axis_last))))) -min(min(min(min(spectra_pc_bc(:,:,z,ppm_axis_first:ppm_axis_last)))));
        h1 = figure(1);
        %...........................................................................................
        %         ppm_split_comb = 400;
        %         spec_split_comb = max(max(max(max(real(csi_fft(:,:,z,1100:1499)))))) -min(min(min(min(real(csi_fft(:,:,z,1100:1499))))));
        %         ax_testing = 1:400;
        %         h2 = figure(2);
        %...........................................................................................
        
        title('phase and baseline corrected spectra + fit');          %write here which SLC is displayed
        % SPECTRUM - black
        for y=y_min:y_max
            for x=x_min:x_max
                dat = spectra_pc_bc(x,y,z,ppm_axis_first:ppm_axis_last);
                plot( -squeeze(ppm_axis(x,y,z,ppm_axis_first:ppm_axis_last))+ppm_split*x*1.2,squeeze(dat)-(y-1)*spec_split,'k', 'LineWidth', 0.3 ); hold on; axis off
                %             plot( -squeeze(ppm_axis(x,y,z,:)+x*4),squeeze(dat)-(y-1)*50,'b' ); hold on; axis off;
                %                             figure(h2)
                %             plot(ax_testing+ppm_split_comb*x*1.2,real(squeeze(csi_fft(x,y,z,1100:1499)))-(y-1)*spec_split_comb,'k', 'LineWidth', 0.3 ); hold on; axis off
            end
        end
        
        % FIT - red
        for y=y_min:y_max
            for x=x_min:x_max
                dat = spectra_f_bc(x,y,z,ppm_axis_first:ppm_axis_last);
                plot( -squeeze(ppm_axis(x,y,z,ppm_axis_first:ppm_axis_last))+ppm_split*x*1.2,squeeze(dat)-(y-1)*spec_split,'r', 'LineWidth', 0.2 ); hold on; axis off;
            end
        end
        
        saveas(h1,sprintf('%s/figures/%s_z%02d_orig+fit.eps', out_dir, Par.CSI.PatName, z), 'epsc');           %save figure
        saveas(h1,sprintf('%s/figures/%s_z%02d_orig+fit.fig', out_dir, Par.CSI.PatName, z),'fig');
        %         saveas(h2,sprintf('%s/figures/%s_z%02d_fromCombined.fig', out_dir, Par.CSI.PatName, z),'fig');
        %     saveas(h2,sprintf('%s/figures/%s_z%02d_fit.eps', out_dir, Par.CSI.PatName, z), 'eps');           %save figure
        
        close (h1)
    end
    %%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%
    %%%%%%%%%%%%%%%%%%%%%%%%%%%   AXIAL SLICES - end   %%%%%%%%%%%%%%%%%%%%
    
    %%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%
    %%%%%%%%%%%%%%%%%%%%%%%%%%    SAGITTAL SLICES  %%%%%%%%%%%%%%%%%%%%%%%%
    for y=y_min:y_max
        
        ppm_split = max(max(max(max(ppm_axis(:,y,:,ppm_axis_first:ppm_axis_last))))) - min(min(min(min(ppm_axis(:,y,:,ppm_axis_first:ppm_axis_last)))));
        spec_split = max(max(max(max(spectra_pc_bc(:,y,:,ppm_axis_first:ppm_axis_last))))) - min(min(min(min(spectra_pc_bc(:,y,:,ppm_axis_first:ppm_axis_last)))));
        h1 = figure(1);
        %...........................................................................................
        %         ppm_split_comb = 400;
        %         spec_split_comb = max(max(max(max(real(csi_fft(:,y,:,1100:1499)))))) -min(min(min(min(real(csi_fft(:,y,:,1100:1499))))));
        %         ax_testing = 1:400;
        %         h2 = figure(2);
        %...........................................................................................
        
        
        title('phase and baseline corrected spectra + fit');          %write here which SLC is displayed
        for z=z_min:z_max
            for x=x_min:x_max
                dat = spectra_pc_bc(x,y,z,ppm_axis_first:ppm_axis_last);
                %plot( -squeeze(ppm_axis(x,y,z,:))+ppm_split*x,squeeze(dat)-(z-1)*spec_split,'b' ); hold on; axis off;
                plot( -squeeze(ppm_axis(x,y,z,ppm_axis_first:ppm_axis_last))+ppm_split*x*1.2,squeeze(dat)-(z_max-z)*spec_split,'k', 'LineWidth', 0.3 ); hold on; axis off;
                %                 plot(ax_testing+ppm_split_comb*x*1.2,real(squeeze(csi_fft(x,y,z,1100:1499)))-(y-1)*spec_split_comb,'k', 'LineWidth', 0.3 ); hold on; axis off
                
            end
        end
        
        %     h2 = figure(2);
        
        for z=z_min:z_max
            for x=x_min:x_max
                dat = spectra_f_bc(x,y,z,ppm_axis_first:ppm_axis_last);
                %plot( -squeeze(ppm_axis(x,y,z,:))+ppm_split*x,squeeze(dat)-(z-1)*spec_split,'b' ); hold on; axis off;
                plot( -squeeze(ppm_axis(x,y,z,ppm_axis_first:ppm_axis_last))+ppm_split*x*1.2,squeeze(dat)-(z_max-z)*spec_split,'r', 'LineWidth', 0.2 ); hold on; axis off;
            end
        end
        
        saveas(h1,sprintf('%s/figures/%s_y%02d_orig+fit.eps', out_dir, Par.CSI.PatName, y), 'epsc');           %save figure
        saveas(h1,sprintf('%s/figures/%s_y%02d_orig+fit.fig', out_dir, Par.CSI.PatName, y),'fig');
        %         saveas(h2,sprintf('%s/figures/%s_z%02d_fromcombined', out_dir, Par.CSI.PatName, y),'fig');
        %         saveas(h2,sprintf('%s/figures/%s_y%02d_fit.eps', out_dir, Par.CSI.PatName, y), 'eps');           %save figure
        
        close (h1)
    end
    %%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%
    %%%%%%%%%%%%%%%%%%%%%%    SAGITTAL SLICES - end  %%%%%%%%%%%%%%%%%%%%%%
    
    %%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%
    %%%%%%%%%%%%%%%%%%%%%%%%%%    CORONAL SLICES  %%%%%%%%%%%%%%%%%%%%%%%%%
    for x=x_min:x_max
        
        ppm_split = max(max(max(max(ppm_axis(x,:,:,ppm_axis_first:ppm_axis_last))))) -  min(min(min(min(ppm_axis(x,:,:,ppm_axis_first:ppm_axis_last)))));
        spec_split = max(max(max(max(spectra_pc_bc(x,:,:,ppm_axis_first:ppm_axis_last))))) - min(min(min(min(spectra_pc_bc(x,:,:,ppm_axis_first:ppm_axis_last)))));
        h1 = figure(1);
        %...........................................................................................
        %         ppm_split_comb = 400;
        %         spec_split_comb = max(max(max(max(real(csi_fft(x,:,:,1100:1499)))))) -min(min(min(min(real(csi_fft(x,:,:,1100:1499))))));
        %         ax_testing = 1:400;
        %         h2 = figure(2);
        %...........................................................................................
        
        %     title('phase and baseline corrected raw spectra');          %write here which SLC is displayed
        title('phase and baseline corrected spectra + fit');          %write here which SLC is displayed
        for z=z_min:z_max
            for y=y_min:y_max
                dat = spectra_pc_bc(x,y,z,ppm_axis_first:ppm_axis_last);
                %plot( -squeeze(ppm_axis(x,y,z,:))+ppm_split*y,squeeze(dat)-(z-1)*spec_split,'b' ); hold on; axis off;
                plot( -squeeze(ppm_axis(x,y,z,ppm_axis_first:ppm_axis_last))+ppm_split*(y_max-y+1)*1.2,squeeze(dat)-(z_max-z)*spec_split,'k', 'LineWidth', 0.3 ); hold on; axis off;
                %                 plot(ax_testing+ppm_split_comb*x*1.2,real(squeeze(csi_fft(x,y,z,1100:1499)))-(y-1)*spec_split_comb,'k', 'LineWidth', 0.3 ); hold on; axis off
                
            end
        end
        
        %     h2 = figure(2);
        
        for z=z_min:z_max
            for y=y_min:y_max
                dat = spectra_f_bc(x,y,z,ppm_axis_first:ppm_axis_last);
                %plot( -squeeze(ppm_axis(x,y,z,:))+ppm_split*y,squeeze(dat)-(z-1)*spec_split,'b' ); hold on; axis off;
                %        plot( -squeeze(ppm_axis(x,y,z,ppm_axis_first:ppm_axis_last))+ppm_split*(size(mask,2)-y+1),squeeze(dat)-(size(mask,3)-z)*spec_split,'r', 'LineWidth', 0.2 ); hold on; axis off;
                plot( -squeeze(ppm_axis(x,y,z,ppm_axis_first:ppm_axis_last))+ppm_split*(y_max-y+1)*1.2,squeeze(dat)-(z_max-z)*spec_split,'r', 'LineWidth', 0.2 ); hold on; axis off;
            end
        end
        
        saveas(h1,sprintf('%s/figures/%s_x%02d_orig+fit.eps', out_dir, Par.CSI.PatName, x), 'epsc');           %save figure
        saveas(h1,sprintf('%s/figures/%s_x%02d_orig+fit.fig', out_dir, Par.CSI.PatName, x),'fig');
        %         saveas(h2,sprintf('%s/figures/%s_z%02d_fromCombined', out_dir, Par.CSI.PatName, x),'fig');
        %     saveas(h2,sprintf('%s/figures/%s_x%02d_fit.eps', out_dir, Par.CSI.PatName, x), 'eps');           %save figure
        close (h1)
    end
    %%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%
    %%%%%%%%%%%%%%%%%%%%%%    CORONAL SLICES - end  %%%%%%%%%%%%%%%%%%%%%%%
end
