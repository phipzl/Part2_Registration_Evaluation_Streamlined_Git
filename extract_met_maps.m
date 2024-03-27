%% -1.
%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%
%%%%%%%%%%%%%%                           PROGRAM TO HELL AND BACK                         %%%%%%%%%%%%%%
%%%%%%%%%%%%%% ENTSTANDEN DURCH DIE KUNST DES PROGRAMMIERENS DURCH KONSEQUENTES ANSTARREN %%%%%%%%%%%%%%
%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%



%% 0. DEFINITIONS, PREPARATIONS

function extract_met_maps(tmp_dir)

fprintf('\nWe are at the start of extract_met_maps.m now...\ntmp_dir is: \n%s\n', tmp_dir);



%% 1. Run Parameter2.m

eval(fileread([tmp_dir '/Parameter2.m']))
load([out_dir '/Parameters.mat']);

% Convert Par to new version
if(isfield(Par,'Preprocessing') && ~isfield(Par,'Settings'))
	Par.Settings = Par.Preprocessing;
	Par = rmfield(Par,'Preprocessing');
	save([out_dir '/Parameters.mat'],'Par');
end

spectraloop=1;

if exist([out_dir '/spectra_ECHO'], 'dir')
    spectraloop=2;
    mkdir ([out_dir '/maps_ECHO/Extra'])
    mkdir ([out_dir '/maps_ECHO/Orig'])
    mkdir ([out_dir '/maps_ECHO/Outlier_Clip'])
    mkdir ([out_dir '/maps_ECHO/QualityAndOutlier_Clip'])
    mkdir ([out_dir '/maps_ECHO/Ratio'])
    mkdir ([out_dir '/maps_ECHO/SyntheticMaps'])
end


for iiii=1:spectraloop


    %% Define WaterReferenceState

    % This leads to the following scheme:
    %
    % 0		...		Not existant
    % 1		...		W1 and AllMaps_Water.mat ~exists
    % 2		...		W1 and AllMaps_Water.mat exists
    % 3		...		W2 and AllMaps_Water.mat ~exists
    % 4		...		W2 and AllMaps_Water.mat exists

    WaterRefState = 0;
    if(isfield(Par.Settings,'WaterReference_method'))
        if(strcmp(Par.Settings.WaterReference_method, 'W1'))
            WaterRefState = 1;
        elseif(strcmp(Par.Settings.WaterReference_method, 'W2'))
            WaterRefState = 3;
        end		
        if(exist(sprintf('%s/maps/AllMaps_Water.mat',out_dir),'file'))
            WaterRefState = WaterRefState + 1;
        end		
    end

    fprintf('\n');
    switch WaterRefState
        case 0
            fprintf('\nWaterRefState=0: No WREF!\n');
        case 1
            fprintf('\nWaterRefState=1: W1 is set, AllMaps_Water.mat does not exist.\nCAREFUL: AS OF OCT 21 WE ARE NOT SURE IF W1 WORKS.\n');	
        case 2
            fprintf('\nWaterRefState=2: W1 is set, AllMaps_Water.mat already exists.\nCAREFUL: AS OF OCT 21 WE ARE NOT SURE IF W1 WORKS.\n');	
        case 3
            fprintf('\nWaterRefState=3: W2 is set, AllMaps_Water.mat does not exist.\n');	
        case 4
            fprintf('\nWaterRefState=4: W2 is set, AllMaps_Water.mat already exists.\n');	
        otherwise
            fprintf('\nUnexpected value for WaterRefState.\n');
    end



    %% 2. Read Mask, Resample Mask, Compute Interpolation Grids
    if (iiii==1)
        mask = read_RawFiles(sprintf('%s/maps/mask.raw',out_dir),Par.CSI.nFreqEnc, Par.CSI.nPhasEnc, Par.CSI.nPartEnc*Par.CSI.nSLC,'float');

        if(isfield(Par.Settings,'ZeroFillMetMaps'))
            zff = Par.Settings.ZeroFillMetMaps;
        else
            zff = 4;
        end

        if(~exist([out_dir '/maps/mask_zf.raw'],'file'))
        mask_res = imresize(mask, zff,'nearest');				% This does only interpolate in first two dims
        if(size(mask,3) > 1 && Par.CSI.ThreeD_flag)				% Interpolate in the third dimension. Doing the interpolation separately only works, because of the nearest-neighbour interpolation.
            %mask_dummy = zeros([zff*size(mask,1) zff*size(mask,2) zff*size(mask,3)]);	% DOES IT REALLY WORK ALSO FOR MORE COMPLICATED MASKS THAN JUST CUBES (VOIs)?!?!?!?!
            for i = 1:size(mask_res,1)
                mask_dummy(i,:,:) = imresize(squeeze(mask_res(i,:,:)),[size(mask,2)*zff size(mask,3)*zff],'nearest');
            end
            mask_res = mask_dummy; clear mask_dummy
        end
        else
            if(size(mask,3) > 1 && Par.CSI.ThreeD_flag)
                ResSize = size_MultiDims(mask,1:3)*zff;
            else
                ResSize = [size(mask,1)*zff size(mask,2)*zff size(mask,3)];    
            end
            mask_res = read_RawFiles(sprintf('%s/maps/mask_zf.raw',out_dir),ResSize(1),ResSize(2),ResSize(3),'float');    
        end
        %mask_res = MaskShrinkOrGrow(mask_res,4,0,1); 	% TEMPHACK
    end
    if(iiii==2)
        zff = Par.Settings.ZeroFillMetMaps;
        try
            load([out_dir '/CombinedCSI.mat'], 'mask_FIDESI');
        catch
            mask_FIDESI=round(imresize(mask,[ceil(size(mask,1)/2) ceil(size(mask,2)/2)]));    
        end
        mask=mask_FIDESI;
        mask_res = imresize(mask, zff,'nearest');
    end


    %% 3. CREATE A LIST WITH ALL TALBE-FILES
    % Decide if water spectra or normal spectra are being processed
    if (WaterRefState == 3)
        Path_To_Spectra = 'water_spectra';
    else
        if iiii==1
            Path_To_Spectra = 'spectra';
            Path_To_Maps = 'maps';
            fprintf('\n\n extract FID maps')
        end
        if iiii==2
            Path_To_Spectra = 'spectra_ECHO';
            Path_To_Maps = 'maps_ECHO';
            fprintf('\n\n extract ECHO maps')
        end
    end

    cur_dir = cd(sprintf('%s/%s',out_dir,Path_To_Spectra));                                    % save current directory and then go to directory out_dir_spectra
    table_list = struct2cell(dir(sprintf('%s/%s/*.table',out_dir,Path_To_Spectra)));           % dir(folder) creates a struct of all matching files; the structure fields are: name, date, bytes, isdir, datenum; create a cell out of struct
    table_list = table_list(1,:);                                                   % only the first entry (the former .name, that is now the first row) is of interest.
    cd(sprintf('%s',cur_dir));                                                      % go back to cur_dir directory
    patient_name = regexp(table_list{1},'^(?<patient_name>\w+)_\w+_\w+_\w+\.table', 'names').patient_name;



    %% 4. FIND OUT SUBBAS, NUMBER OF METABOLITES, READ METABOLITE NAMES



    % SUBBAS

    voxel_raw_in = sprintf('%s/%s/%s', out_dir, Path_To_Spectra, table_list{1});
    SubBas_fid = fopen(voxel_raw_in);
    SubBas_flag = fscanf(SubBas_fid,'%s',10000);
    SubBas_flag = findstr('SUBBAS=T',SubBas_flag);    % Blank characters get removed when reading in with fscanf and %s
    SubBas_flag = logical(numel(SubBas_flag));
    fclose(SubBas_fid);


    no_met = 0; % number of metabolites
    MetData_amp_title = {};
    table_list_index = 0;
    while(no_met == 0 && table_list_index < length(table_list))          % if metabolites are found --> stop, otherwise open next table file


        table_list_index = table_list_index + 1;
        voxel_raw_in = sprintf('%s/%s/%s', out_dir, Path_To_Spectra, table_list{table_list_index});     % pick an element of the list
        fid_vox = fopen(voxel_raw_in,'r');                                          % open this table-file


        % Read the number of metabolites
        tline = fgetl(fid_vox);
        while(~feof(fid_vox)) 


            if(strfind(tline, '$$CONC'))
                met_str = regexp(tline,' ','split');
                met_str(cellfun(@isempty,met_str)) = [];
                maxmet = 999;   % Allow max 999 metabolites. The real no of metabos (no_met) will be counted by the number of lines-1 starting with $$CONC to newline.

                % read name of each metabolite line by line
                %%%%%%%%% fixed bug: if LCM gives output like "0.1+Scyllo" then the met_name could not be read out %%%%%%%%%%%%%%%
                % Find no_met:
                fgetl(fid_vox);
                for n = 1:maxmet
                    tline = fgetl(fid_vox);
                    if(isempty(tline))
                        no_met = n-1;
                        break
                    end


                    met_line = regexp(tline,'\s+','split');                 % necessary because there can be a very small or large number in met_line{4} displayed as E-10;
                    met_line(4)=strrep(met_line(4),'E-','yyx');             % in next step met_line(4) gets split by + or - deliminator but it should not be split when E- or E+;      
                    met_line(4)=strrep(met_line(4),'E+','yyy');             % so E- and E+ gets replaced by xx and xy; after splitting, xx and xy get converted back to E- and E+ resp.

                    if (regexp(met_line{4}, '+')>=0)                        % if met_line{4} contains a +, eg "0.328+Scyllo" (which should be met_line{4}=0.328 and met_line{5}=Scyllo) 
                        met_line(4:5) = regexp(met_line{4}, '+', 'split');  % split the string met_line{4} by + and write them into met_line(4) and (5)
                        met_line=[met_line, {''}];                          % add a sixth cell array element containing nothing, just to get the same cell array as in the case when the if doesn't match.
                    elseif (regexp(met_line{4}, '-')>=0)                    % same if met_line{4} contains -; both (met_line{4} containts + and -) can never happen.
                        met_line(4:5) = regexp(met_line{4}, '-', 'split');  
                        met_line=[met_line, {''}];
                    end

                    met_line(4)=strrep(met_line(4),'yyx','E-');
                    met_line(4)=strrep(met_line(4),'yyy','E+');

                    MetData_amp_title = [MetData_amp_title; met_line{5}];
                end %for n      
            end % if strfind 


            tline = fgetl(fid_vox);
        end
        fclose(fid_vox);         % close the table file

    end


    if(no_met == 0)      % if no table with some metabolites was found, quit
        display([char(10) 'No table with any metabolite inside was found. The PC will explode now. Leave work and drink a tea.' char(10)])   %char(10) = new line
        quit force
    end



    MetData_sd_title = MetData_amp_title;
    MetData_extra_title = [ {'FWHM'}; {'SNR'}; {'shift'}; {'0_pha'}; {'1_pha'}];


    %% 5. READ METABOLITE DATA OF ALL TABLES
    fprintf('\nRead met data from tables\n');
    %preallocate memory for data
    MetData_amp = NaN(size(mask,1),size(mask,2),size(mask,3),numel(MetData_amp_title));
    MetData_sd = NaN(size(mask,1),size(mask,2),size(mask,3),numel(MetData_sd_title));
    MetData_sd_clipped = NaN(size(mask,1),size(mask,2),size(mask,3),numel(MetData_sd_title));
    MetData_extra = NaN(size(mask,1),size(mask,2),size(mask,3),numel(MetData_extra_title));

    %read table files
    voxel_no = 0;
    for z=1:size(mask,3)
        for y=1:size(mask,2)
            for x=1:size(mask,1) 
                voxel_raw_in = sprintf('%s/%s/%s_x%02d_y%02d_z%02d.table', out_dir, Path_To_Spectra, patient_name, x, y, z);

                voxel_no = voxel_no+1;

                fid_vox = fopen(voxel_raw_in,'r');

                if (fid_vox == -1)

                    MetData_amp(x,y,z,:) = 0;
                    MetData_sd(x,y,z,:) = 0;				
                    MetData_extra(x,y,z,:) = 0;
                    continue;

                else

                    tline = fgetl(fid_vox);
                    while ischar(tline)
                        % find out number of metabolites
                        if(strfind(tline, '$$CONC'))
                            met_str = regexp(tline,' ','split');
                            met_str(cellfun(@isempty,met_str)) = [];

                            tline = fgetl(fid_vox);                    

                            % read data for each metabolite line by line
                            for n = 1:no_met
                                tline = fgetl(fid_vox);
                                met_line = regexp(tline,'\s+','split');
                                MetData_amp(x,y,z,n) = str2double(met_line{2});
                                MetData_sd(x,y,z,n)  = str2double(regexprep(met_line{3},'%',''));
                            end
                        end

                        % find out number of lines with extra info
                        if(strfind(tline, '$$MISC'))
                            misc_str = regexp(tline,' ','split');
                            misc_str(cellfun(@isempty,misc_str)) = [];
                            no_misc = str2num(misc_str{2}) - 1;

                            % read data for extra info line by line
                            tline = fgetl(fid_vox);
                            misc_line = regexp(tline,'\s+','split');

                            MetData_extra(x,y,z,1) = str2double(misc_line{4});    %FWHM
                            MetData_extra(x,y,z,2) = str2double(misc_line{8});    %SNR

                            tline = fgetl(fid_vox);
                            misc_line = regexp(tline,'=','split');
                            misc_line = regexp(misc_line{2},'ppm','split');

                            MetData_extra(x,y,z,3) = str2double(misc_line{1});    %shift

                            tline = fgetl(fid_vox);
                            misc_line = regexp(tline,':','split');
                            misc_line = regexp(misc_line{2},'\s+','split');

                            if isnan(str2double(misc_line{1}))
                                MetData_extra(x,y,z,4) = str2double(misc_line{2});    %zero-order phase
                                MetData_extra(x,y,z,5) = str2double(misc_line{4});    %first-order phase
                            else
                                MetData_extra(x,y,z,4) = str2double(misc_line{1});    %zero-order phase
                                MetData_extra(x,y,z,5) = str2double(misc_line{3});    %first-order phase
                            end
                        end

                        tline = fgetl(fid_vox);
                    end

                    fclose(fid_vox);
                end
            end
        end
    end


    %solves problem with NaN in cases where
    % 1.no fitting possible
    % 2.too large number !!!
    % MetData_amp(isnan(MetData_amp))=0;
    % MetData_sd(isnan(MetData_sd))=0;

    % clearvars -except MetData_amp MetData_amp_title MetData_sd MetData_sd_title MetData_extra MetData_extra_title out_dir ...
    % no_met mask mask_res CRLB_treshold_value LogMat_FWHM LogMat_SNR LogMat_combined MetData_amp_test vecSize print_individual_spectra_flag ...
    % LarmorFreq dwelltime

    %% 6. Write Extra maps (original) into RAW , prerequisity for ComputeSNR part
    % for met = 1:size(MetData_amp,4)
    %     if(met <= size(MetData_extra,4))
    %         % Extra maps (*_map.raw)        
    %         extra_raw = sprintf('%s/maps/Extra/%s_map.raw',out_dir,MetData_extra_title{met,1});
    %         fid = fopen(extra_raw,'w+');
    %         fwrite(fid,MetData_extra(:,:,:,met),'float');
    %         fclose(fid);        
    %     end
    % end





    %% 7. Compute SNR
    if (iiii==1)
        try
            load([out_dir '/CombinedCSI.mat'], 'InData');        
            ComputeSNR(out_dir, local_folder, compute_SNR_flag, SubBas_flag, MetData_amp, MetData_amp_title)
        catch
        end
    end


    %% 13. Create logical matrix with pixels that have sufficient value of FWHM and SNR according to input of the user

    if(SNR_treshold_flag && FWHM_treshold_flag)
        LogMat_FWHM = MetData_extra(:,:,:,1) < FWHM_treshold_value;
        LogMat_SNR = MetData_extra(:,:,:,2) > SNR_treshold_value;
        LogMat_combined = LogMat_FWHM .* LogMat_SNR;
        extra_raw = sprintf('%s/maps/Extra/%s_map.raw',out_dir,'LogMat_FWHM');
        fid = fopen(extra_raw,'w+');
        fwrite(fid,LogMat_FWHM,'float');
        fclose(fid);     

        extra_raw = sprintf('%s/maps/Extra/%s_map.raw',out_dir,'LogMat_SNR');
        fid = fopen(extra_raw,'w+');
        fwrite(fid,LogMat_SNR,'float');
        fclose(fid);   

        extra_raw = sprintf('%s/maps/Extra/%s_map.raw',out_dir,'LogMat_combined');
        fid = fopen(extra_raw,'w+');
        fwrite(fid,LogMat_combined,'float');
        fclose(fid);   
        if(compute_SNR_flag)
            LogMat_matlab_SNR = SNR_mat > SNR_treshold_value;
            LogMat_matlab_combined = LogMat_FWHM .* LogMat_matlab_SNR;
            extra_raw = sprintf('%s/maps/Extra/%s_map.raw',out_dir,'LogMat_matlab_SNR');
            fid = fopen(extra_raw,'w+');
            fwrite(fid,LogMat_matlab_SNR,'float');
            fclose(fid);

            extra_raw = sprintf('%s/maps/Extra/%s_map.raw',out_dir,'LogMat_matlab_combined');
            fid = fopen(extra_raw,'w+');
            fwrite(fid,LogMat_matlab_combined,'float');
            fclose(fid);
        end
    %     for n = 1:no_met
    %         MetData_amp(:,:,:,n) = MetData_amp(:,:,:,n) .* LogMat_combined;
    %     end
    elseif(SNR_treshold_flag)
        LogMat_SNR = MetData_extra(:,:,:,2) > SNR_treshold_value;
        extra_raw = sprintf('%s/maps/Extra/%s_map.raw',out_dir,'LogMat_SNR');
        fid = fopen(extra_raw,'w+');
        fwrite(fid,LogMat_SNR,'float');
        fclose(fid);   

        if(compute_SNR_flag)
            LogMat_matlab_SNR = SNR_mat > SNR_treshold_value;
            extra_raw = sprintf('%s/maps/Extra/%s_map.raw',out_dir,'LogMat_matlab_SNR');
            fid = fopen(extra_raw,'w+');
            fwrite(fid,LogMat_matlab_SNR,'float');
            fclose(fid);
        end


    %     for n = 1:no_met
    %         MetData_amp(:,:,:,n) = MetData_amp(:,:,:,n) .* LogMat_SNR;
    %     end
    elseif(FWHM_treshold_flag)
        LogMat_FWHM = MetData_extra(:,:,:,1) < FWHM_treshold_value;
        extra_raw = sprintf('%s/maps/Extra/%s_map.raw',out_dir,'LogMat_FWHM');
        fid = fopen(extra_raw,'w+');
        fwrite(fid,LogMat_FWHM,'float');
        fclose(fid); 
    %      for n = 1:no_met
    %         MetData_amp(:,:,:,n) = MetData_amp(:,:,:,n) .* LogMat_FWHM;
    %     end
    else

    end







    %% 15. Clip values that are too high 

    % Outlier detection		Ideas to improve: Use all metabolites (or tNAA, tCr, tCho) to detect bad voxels
    MetData_amp_Reshape = MetData_amp; MetData_amp_Reshape(MetData_amp_Reshape == 0) = NaN;
    MetData_amp_Reshape = reshape(MetData_amp_Reshape, [numel(MetData_amp_Reshape(:,:,:,1)) no_met]);            % Create out of 64x64x1x20 a 64^2x20 Array to compute the med and mad along the first dimension
    MetData_MedMad = transpose(nanmedian_own(MetData_amp_Reshape) + 8*mad_own(MetData_amp_Reshape,1));                  % This is now a 1x20 array. clipped values that are 13 median-absolute-deviations away from the median.
    MetData_amp_OutlierClipped = MetData_amp;
    MetData_amp_OutlierClipped(MetData_amp_OutlierClipped > myrepmat(MetData_MedMad,size(MetData_amp_OutlierClipped),[0 0 0 1])) = 0;     % Clip Data.


    % CRLB based clipping
    % 29 Jan 2013 - added adjustable sd treshold value - CRLB_treshold_value, which is stored in parameter2.m
    % Clipped data - set values higher than CRLB treshold to 0
    MetData_sd_dummy = MetData_sd;
    MetData_sd_dummy( MetData_sd_dummy > CRLB_treshold_value ) = 0;
    % Do not Clip values with SD=0 if water spectrum is fitted - the SD
    % calculation doesn`t work in this case
    if (WaterRefState < 3 || mod(WaterRefState,2) == 0)
        MetData_amp_QualityAndOutlierClipped = MetData_amp_OutlierClipped;
        MetData_amp_QualityAndOutlierClipped( MetData_sd_dummy == 0 ) = 0;
    else
        MetData_amp_QualityAndOutlierClipped = MetData_amp_OutlierClipped;
    end


    MetData_sd_clipped = MetData_sd;
    MetData_sd_clipped( MetData_sd_clipped > 2*CRLB_treshold_value ) = 0;			% 2*: We want to see the bigger picture: There might be still useful information in the interval 
                                                                                    % [CRLB_thresh 2*CRLB_thresh], and we want to see how much worse the fit was in comparison to our threshold


    clear MetData_amp_Reshape MetData_amp_MedMad MetData_sd_dummy




    %% 14. Resample Maps

    % Do not simplify this by just using zff! We need the info if zerofilling should be done in z-direction!
    zf_factor = size(mask_res) ./ size(mask);
    if(numel(zf_factor) < 3)
        zf_factor = [zf_factor 1];
    end


    for CurDataName = {'MetData_amp','MetData_sd','MetData_extra','MetData_amp_OutlierClipped','MetData_amp_QualityAndOutlierClipped','MetData_sd_clipped'}

        % Save to dummy variable
        CurData = eval(CurDataName{1});	
        CurData_res = zeros([zf_factor(1)*size(mask,1) zf_factor(2)*size(mask,2) zf_factor(3)*size(mask,3) size(CurData,4)]);

        for met_no = 1:size(CurData,4)


            if(Par.CSI.ThreeD_flag && size(CurData,3) > 1)
                % Interpolate NaNs, otherwise fft of zerofilling-function doesnt work.
                CurData_dummy = inpaint_nans(squeeze(CurData(:,:,:,met_no)),3);
                CurData_dummy = reshape(CurData_dummy,size(CurData(:,:,:,met_no)));
                % Zerofill
    % 			CurData_res(:,:,:,met_no) = abs(ZerofillOrCutkSpace(CurData_dummy,[size(CurData_res,1) size(CurData_res,2) size(CurData_res,3)],1));
                CurData_res(:,:,:,met_no) = abs(imresize3(CurData_dummy,size_MultiDims(CurData_res,1:3),'cubic'));

            else

                % slice by slice
                for slice_no = 1:size(mask,3)
                    % Interpolate NaNs, otherwise fft of zerofilling-function doesnt work.
                    CurData_dummy = inpaint_nans(squeeze(CurData(:,:,slice_no,met_no)),3);
                    % Zerofill
    % 				CurData_res(:,:,slice_no,met_no) = abs(ZerofillOrCutkSpace(CurData_dummy,[size(CurData_res,1) size(CurData_res,2) 1],1));
                    CurData_res(:,:,slice_no,met_no) = abs(imresize(CurData_dummy,[size(CurData_res,1) size(CurData_res,2)],'cubic'));
                end

            end

            % Mask data
            CurData_res(:,:,:,met_no) = mask_res .* CurData_res(:,:,:,met_no);

            % Get NaNs back
            LinInd = find(isnan(CurData(:,:,:,met_no)));
            [NaN_x, NaN_y, NaN_z] = ind2sub(size(CurData(:,:,:,met_no)),LinInd);
            if(numel(NaN_x) > 0)
                NaN_x_down = NaN_x * zf_factor(1) - (zf_factor(1)-1); 
                NaN_x_up = (NaN_x+1) * zf_factor(1) - zf_factor(1); 
                NaN_y_down = NaN_y * zf_factor(2) - (zf_factor(2)-1); 
                NaN_y_up = (NaN_y+1) * zf_factor(2) - zf_factor(2); 
                NaN_z_down = NaN_z * zf_factor(3) - (zf_factor(3)-1); 
                NaN_z_up = (NaN_z+1) * zf_factor(3) - zf_factor(3); 

                for i = 1:numel(NaN_x_down)
                    CurData_res(NaN_x_down:NaN_x_up,NaN_y_down:NaN_y_up,NaN_z_down:NaN_z_up,met_no) = NaN;			
                end

            end

        end

        % Save back to real name
        eval([CurDataName{1} '_res = CurData_res;']);


    end

    clear slice_no met_no CurData*









    %% 16. Create Ratio Maps
    if (WaterRefState < 3 || mod(WaterRefState,2) == 0) % Do not create Ratio maps if W2 
        % Find Ratio Reference Metabol
        RatioRef_name = [ {'NAA\+NAAG'}; {'Cr\+PCr'} ];
        RatioRef_pos = zeros(2,1);
        RatioRef_found = false(2,1);

        for ref_name = 1:size(RatioRef_name,1)
            MetData_Ratio = NaN(size(mask,1),size(mask,2),size(mask,3),numel(MetData_amp_title));

            if(~isempty(  find(logical(cellfun(@numel,regexpi(MetData_amp_title, RatioRef_name(ref_name,1)))),1)  ))
                RatioRef_pos(ref_name,1) = find(logical(cellfun(@numel,regexpi(MetData_amp_title, RatioRef_name(ref_name,1)))));
                RatioRef_found(ref_name,1) = true;
            end



            if(ref_name == size(RatioRef_name,1) && sum(RatioRef_pos) == 0)
                fprintf('\n%s not found. Try to compute ratio to NAA instead.',RatioRef_name{ref_name})
                RatioRef_name{ref_name} = 'NAA';
                if(~isempty(  find(logical(cellfun(@numel,regexpi(MetData_amp_title, RatioRef_name(ref_name,1)))),1)  ))
                    RatioRef_pos(ref_name,1) = find(logical(cellfun(@numel,regexpi(MetData_amp_title, 'NAA'))));
                    RatioRef_found(ref_name,1) = true;
                end
            end





            if(RatioRef_found(ref_name,1))

                % Compute Ratio for Original Data
                MetData_Ratio = MetData_amp_QualityAndOutlierClipped ./ repmat(MetData_amp_QualityAndOutlierClipped(:,:,:,RatioRef_pos(ref_name,1)), [1 1 1 no_met]); %divide all metabolites with ratiomet
                MetData_Ratio(isinf(MetData_Ratio)) = NaN;
                MetData_Ratio(:,:,:,RatioRef_pos(ref_name,1)) = []; %the ratio met divided by ratio met

                % Clip Ratio
                MetData_Ratio(MetData_Ratio > 40) = NaN;
                MetData_Ratio_Reshape = reshape(MetData_Ratio, [numel(MetData_Ratio(:,:,:,1)) no_met-1]);           % Create out of 64x64x1x20 a 64^2x20 Array to compute the med and mad along the first dimension
                MetData_MedMad = transpose(nanmedian_own(MetData_Ratio_Reshape) + 13*mad_own(MetData_Ratio_Reshape,1));     % This is now a 1x20 array
                MetData_Ratio(MetData_Ratio > myrepmat(MetData_MedMad,size(MetData_Ratio),[0 0 0 1])) = NaN;

                % Compute Ratio for Resampled Data
                MetData_res_Ratio = MetData_amp_QualityAndOutlierClipped_res ./ repmat(MetData_amp_QualityAndOutlierClipped_res(:,:,:,RatioRef_pos(ref_name,1)), [1 1 1 no_met]);
                MetData_res_Ratio(isinf(MetData_res_Ratio)) = NaN;
                MetData_res_Ratio(:,:,:,RatioRef_pos(ref_name,1)) = [];

                % Clip Ratio
                MetData_res_Ratio(MetData_res_Ratio > 40) = NaN;
                MetData_Ratio_Reshape = reshape(MetData_res_Ratio, [numel(MetData_res_Ratio(:,:,:,1)) no_met-1]);
                MetData_MedMad = transpose(nanmedian_own(MetData_Ratio_Reshape) + 13*mad_own(MetData_Ratio_Reshape,1));
                MetData_res_Ratio(MetData_res_Ratio > myrepmat(MetData_MedMad,size(MetData_res_Ratio),[0 0 0 1])) = NaN;
                clear MetData_Ratio_Reshape MetData_MedMad


                %         % Define Ratio titles
                MetData_Ratio_title = MetData_amp_title; MetData_Ratio_title(RatioRef_pos(ref_name,1)) = [];
                MetData_Ratio_title = strcat(MetData_Ratio_title, '_RatTo', MetData_amp_title{RatioRef_pos(ref_name,1),1});



                % %     get the zeros back for the ratios moved
                MetData_amp_Dummy = MetData_amp; MetData_amp_Dummy(:,:,:,RatioRef_pos(ref_name,1)) = [];
                MetData_amp_res_Dummy = MetData_amp_res; MetData_amp_res_Dummy(:,:,:,RatioRef_pos(ref_name,1)) = [];

                MetData_Ratio(MetData_amp_Dummy == 0) = 0;
                MetData_res_Ratio(MetData_amp_res_Dummy == 0) = 0;


                clear MetData_amp_Dummy MetData_amp_res_Dummy

                % % Clip negative values, moved
                MetData_Ratio(MetData_Ratio < 0) = 0;
                MetData_res_Ratio(MetData_res_Ratio < 0) = 0;



                for met = 1:size(MetData_amp,4)
                    if(met <= size(MetData_Ratio,4))
                        % Ratio maps (*_RatToXYZ_map.raw)
                        path = sprintf('%s/maps/Ratio/%s_map.raw',out_dir,MetData_Ratio_title{met,1});
                        fid = fopen(path,'w+');
                        fwrite(fid,MetData_Ratio(:,:,:,met),'float');
                        fclose(fid);

                        % Ratio Maps Resampled (*_RatToXYZ_map_res.raw)
                        path = sprintf('%s/maps/Ratio/%s_map_res.raw',out_dir,MetData_Ratio_title{met,1});
                        fid = fopen(path,'w+');
                        fwrite(fid,MetData_res_Ratio(:,:,:,met),'float');
                        fclose(fid);
                    end
                end


                % Save with proper name
                dummy = regexprep(RatioRef_name{ref_name},'\W','');	% Remove all special signs
                eval(['Ratios.RatioTo' dummy ' = MetData_Ratio;']);
                eval(['Ratios.RatioTo' dummy '_Title = MetData_Ratio_title;']);
                eval(['Ratios_res.RatioTo' dummy ' = MetData_res_Ratio;']);

            end




    %         if(~isempty(regexpi(RatioRef_name{ref_name},'Cr|PCr')))
    %             [SynthMap.Hagberg1,SynthMap.Hagberg2] = CalcHagbergMaligMap(MetData_Ratio,MetData_Ratio_title);
    %         end



        end
        clear MetData_Ratio MetData_res_Ratio dummy MetData_Ratio_title;




        % Synthetic Maps

    % 	% Tumor1: This is a weight strongly weighting myo-Inositol, total Choline, total NAA, and total Creatine. In most low-grade tumors the tumor was visible in this metabolic projection.
    % 	Tum1Weights =   [0.0960, 0.8831, -0.0091,  0.2770,    -0.2527,    0.2384,   -0.1159];
    % 	Tum1MetTitles = {'GSH', 'Ins',   'Lip_c', 'GPC\+PCh', 'NAA\+NAAG', 'Cr\+PCr', 'Glu\+Gln'};
    % 	SynthMap.Tum1 = CalcSynthMap(MetData_amp,MetData_amp_title,Tum1Weights,Tum1MetTitles);
    % 
    % 	% Tumor2: This very strongly weights total Choline, and also to a minor extent myo-Inositol, total Creatine, total NAA and Glutathione. In one patient this projection showed the tumor very well,
    % 	% but in the others not. Is it one specific tumor type?
    % 	Tum2Weights =    [0.1018, -0.1528,   -0.0012, 0.9638,    -0.0129,    -0.1811,  0.0669];
    % 	Tum2MetTitles = {'GSH',    'Ins',   'Lip_c', 'GPC\+PCh', 'NAA\+NAAG', 'Cr\+PCr', 'Glu\+Gln'};
    % 	SynthMap.Tum2 = CalcSynthMap(MetData_amp,MetData_amp_title,Tum2Weights,Tum2MetTitles);
    % 
    % 
    % 	% MS1: Strongly weights Glx, tNAA, Glu. Somehow I could not reduce the number of metabolic maps without losing the contrast.
    % 	% The contrast gave mostly better contrast than the tNAA map.
    % 	MS1Weights = [ 0.0899, -0.1554, 0.0770, -0.0515, -0.0392, 0.0403, -0.0702, 0.3323, 0.1147, -0.0187, 0.1930, 0.0120, 0.1738, 0.5020, -0.0617, -0.0702,  0.4470,   0.0376,   0.5423];
    % 	MS1MetTitles = { 'Asp', '(?<!P)Cr(?!+)',   'GABA',  'GPC(?!+)',   'GSH',   '(?<!+)Gln',   'Ins',  'NAA(?![+G])', '(?<!+)NAAG',  '(?<!+)PCh',  '(?<!+)PCr', 'Scyllo', 'Tau',  'Glu(?!+)', 'Lip_c','GPC\+PCh','NAA\+NAAG','Cr\+PCr','Glu\+Gln'};
    % 	SynthMap.MS1 = CalcSynthMap(MetData_amp,MetData_amp_title,MS1Weights,MS1MetTitles);
    % 
    % 	MS2Weights = [ 0.1265, 0.0294, 0.0411, 0.0713, 0.0466, 0.0567, 0.1848, 0.4175, 0.0698, -0.0149, 0.2159, 0.0166, 0.0438, 0.4200, 0.0642, 0.0564,  0.4873,    0.2453,   0.4767];
    % 	MS2MetTitles = { 'Asp', '(?<!P)Cr(?!+)',   'GABA',  'GPC(?!+)',  'GSH',  '(?<!+)Gln',  'Ins',   'NAA(?![+G])', '(?<!+)NAAG',   '(?<!+)PCh', '(?<!+)PCr','Scyllo',  'Tau', 'Glu(?!+)','Lip_c','GPC\+PCh','NAA\+NAAG','Cr\+PCr','Glu\+Gln'};
    % 	SynthMap.MS2 = CalcSynthMap(MetData_amp,MetData_amp_title,MS2Weights,MS2MetTitles);




    end







    %% 17. Get the Zeros Back


    % MOVED ONE PROCESS UP 
    %MetData_amp_Dummy = MetData_amp; MetData_amp_Dummy(:,:,:,RatioRef_pos) =[];
    % MetData_amp_res_Dummy = MetData_amp_res; MetData_amp_res_Dummy(:,:,:,RatioRef_pos) = [];
    % if(RatioRef_found)
    %     MetData_Ratio(MetData_amp_Dummy == 0) = 0;
    %     MetData_res_Ratio(MetData_amp_res_Dummy == 0) = 0;   
    % end
    % 
    % clear MetData_amp_Dummy MetData_amp_res_Dummy





    %% 18. Clip Negative Values


    MetData_amp(MetData_amp < 0) = 0;
    MetData_amp_res(MetData_amp_res < 0) = 0;

    MetData_sd(MetData_sd < 0) = 0;
    MetData_sd_res(MetData_sd_res < 0) = 0;


    MetData_amp_OutlierClipped(MetData_amp_OutlierClipped < 0) = 0;
    MetData_amp_OutlierClipped_res(MetData_amp_OutlierClipped_res < 0) = 0;

    MetData_amp_QualityAndOutlierClipped(MetData_amp_QualityAndOutlierClipped < 0) = 0;
    MetData_amp_QualityAndOutlierClipped_res(MetData_amp_QualityAndOutlierClipped_res < 0) = 0;

    MetData_sd_clipped(MetData_sd_clipped < 0) = 0;
    MetData_sd_clipped_res(MetData_sd_clipped_res < 0) = 0;


    % MetData_Ratio(MetData_Ratio < 0) = 0;
    % MetData_res_Ratio(MetData_res_Ratio < 0) = 0;


    %MetData_extra(MetData_extra < 0) = 0;
    %MetData_extra_res(MetData_extra_res < 0) = 0;



    %% 19. WRITE METABOLITE DATA TO RAW FILES AND MATLAB FILE



    for met = 1:size(MetData_amp,4)

        % Orig Amplitudes (*_amp_map.raw)
        path = sprintf('%s/maps/Orig/%s_amp_map.raw',out_dir,MetData_amp_title{met,1});
        fid = fopen(path,'w+');
        fwrite(fid,MetData_amp(:,:,:,met),'float');
        fclose(fid);

        % Orig Amplitudes Resampled (*_amp_map_res.raw)
        path = sprintf('%s/maps/Orig/%s_amp_map_res.raw',out_dir,MetData_amp_title{met,1});
        fid = fopen(path,'w+');
        fwrite(fid,MetData_amp_res(:,:,:,met),'float');
        fclose(fid);    


        % Orig SD (*_sd_map.raw)
        path = sprintf('%s/maps/Orig/%s_sd_map.raw',out_dir,MetData_sd_title{met,1});
        fid = fopen(path,'w+');
        fwrite(fid,MetData_sd(:,:,:,met),'float');
        fclose(fid);  

        % Orig SD Resampled (*_sd_map_res.raw)
        path = sprintf('%s/maps/Orig/%s_sd_map_res.raw',out_dir,MetData_sd_title{met,1});
        fid = fopen(path,'w+');
        fwrite(fid,MetData_sd_res(:,:,:,met),'float');
        fclose(fid);      


        % Outlier-Clipped Amplitudes (*_amp_clip_map.raw)
        path = sprintf('%s/maps/Outlier_Clip/%s_amp_map.raw',out_dir,MetData_amp_title{met,1});
        fid = fopen(path,'w+');
        fwrite(fid,MetData_amp_OutlierClipped(:,:,:,met),'float');
        fclose(fid);   

        % Outlier-Clipped Amplitudes (*_amp_clip_map_res.raw)
        path = sprintf('%s/maps/Outlier_Clip/%s_amp_map_res.raw',out_dir,MetData_amp_title{met,1});
        fid = fopen(path,'w+');
        fwrite(fid,MetData_amp_OutlierClipped_res(:,:,:,met),'float');
        fclose(fid); 	


        % OutlierAndCRLB-Clipped Amplitudes (*_amp_clip_map.raw)
        path = sprintf('%s/maps/QualityAndOutlier_Clip/%s_amp_map.raw',out_dir,MetData_amp_title{met,1});
        fid = fopen(path,'w+');
        fwrite(fid,MetData_amp_QualityAndOutlierClipped(:,:,:,met),'float');
        fclose(fid);  

        % Clipped Amplitudes Resampled (*_amp_clip_map_res.raw)
        path = sprintf('%s/maps/QualityAndOutlier_Clip/%s_amp_map_res.raw',out_dir,MetData_amp_title{met,1});
        fid = fopen(path,'w+');
        fwrite(fid,MetData_amp_OutlierClipped_res(:,:,:,met),'float');
        fclose(fid); 


        % Clipped SD (*sd_clip_map.raw)
        path = sprintf('%s/maps/QualityAndOutlier_Clip/%s_sd_clip_map.raw',out_dir,MetData_sd_title{met,1});
        fid = fopen(path,'w+');
        fwrite(fid,MetData_sd_clipped(:,:,:,met),'float');
        fclose(fid);   

        % Clipped SD Resampled (*sd_clip_map_res.raw)
        path = sprintf('%s/maps/QualityAndOutlier_Clip/%s_sd_clip_map_res.raw',out_dir,MetData_sd_title{met,1});
        fid = fopen(path,'w+');
        fwrite(fid,MetData_sd_clipped_res(:,:,:,met),'float');
        fclose(fid);       


    %     if(RatioRef_found) - moved up because of the additional ratio maps,
    %     hardcoded, revision needed
    %         if(met <= size(MetData_Ratio,4))
    %             % Ratio maps (*_RatToXYZ_map.raw)
    %             path = sprintf('%s/maps/Ratio/%s_map.raw',out_dir,Ratios.Title{met,1});
    %             fid = fopen(path,'w+');
    %             fwrite(fid,MetData_Ratio(:,:,:,met),'float');
    %             fclose(fid); 
    %             
    %             % Ratio Maps Resampled (*_RatToXYZ_map_res.raw)
    %             path = sprintf('%s/maps/Ratio/%s_map_res.raw',out_dir,Ratios.Title{met,1});
    %             fid = fopen(path,'w+');
    %             fwrite(fid,MetData_res_Ratio(:,:,:,met),'float');
    %             fclose(fid);             
    %         end
    %     end
    %     



    end


    if(exist('SyntMap','var'))
        mkdir(sprintf('%s/maps/SyntheticMaps',out_dir))
        CurVars = fieldnames(SynthMap);
        for Ind = 1:numel(CurVars)
            if(sum(SynthMap.(CurVars{Ind})(~isnan(SynthMap.(CurVars{Ind})))) ~= 0)
                eval(['write_RawFiles(SynthMap.' CurVars{Ind} ',sprintf(''%s/maps/SyntheticMaps/SynthMap_%s.raw'',out_dir,CurVars{Ind}))'])
            end
        end
    end


    for met = 1:size(MetData_extra,4)
        % Extra maps (*_map.raw)    
        extra_raw = sprintf('%s/maps/Extra/%s_map.raw',out_dir,MetData_extra_title{met,1});
        fid = fopen(extra_raw,'w+');
        fwrite(fid,MetData_extra(:,:,:,met),'float');
        fclose(fid);

        % Extra maps Resampled (*_map_res.raw)        
        extra_raw = sprintf('%s/maps/Extra/%s_map_res.raw',out_dir,MetData_extra_title{met,1});
        fid = fopen(extra_raw,'w+');
        fwrite(fid,MetData_extra_res(:,:,:,met),'float');
        fclose(fid);
    end



    %% 20. PERFORM B1 Correction (added by PL in Oct 2021)
    fprintf('\nB1 correction section\n');
    if B1_correction_flag == 1
        if ~mod(WaterRefState,2) 		% if WaterRefState is 0 or 2 or 4, do: 
            B1_Correction_Script;        
        else 
            fprintf('\nSkipping B1correction.m for WaterRefState %i.\n', WaterRefState);
        end
    else
        fprintf('\nSkipping B1correction.m because the flag is not set (B1_correction_flag = %i).\n', B1_correction_flag);
    end

    %% Clean up

    % Save all in variable: 
    % AllMaps.
    %			 Masks.
    %							Normal.		...
    %							Res.		...
    %			 Ratios.
    %							Normal.		...
    %							Res.		...
    %							Title.		...
    %			 Metabos.
    %							Normal.                     ...
    %							OutlierClipped.             ...
    %                           QualityAndOutlierClipped.   ...
    %							NormalRes.                  ...
    %							OutlierClippedRes.          ...
    %							QualityAndOutlierClippedRes ...
    %							Title.                      ...
    %			CRLBs.
    %							Normal.		...
    %							Res.		...
    %							Clip.		...
    %							Res_Clip.	...
    %							Title.		...
    %			Extras.		
    %							Normal.		...
    %							Res.		...
    %							Title.		...
    %			Synthetics.
    %							Normal.		...

    % Save all variables that have the following pattern:
    SaveData = {'mask','MetData','Ratios','SynthMap'};

    SaveDataGroup1 =		{'mask','Ratio','_amp','_sd','_extra','Synth'}; 
    SaveDataGroup1_Assign = {'Masks','Ratios','Metabos','CRLBs','Extras','Synthetics'};
    SaveDataGroup1_Default = {'Metabos'};


    SaveDataGroup2 =		{'_OutlierClipped','_QualityAndOutlierClipped','_QualityAndOutlierClipped_res', '_OutlierClipped_res','_res_clipped','_res','_clipped','_title'};	% All Others: Normal
    SaveDataGroup2_Assign = {'OutlierClipped','QualityAndOutlierClipped','QualityAndOutlierClipped_res', 'OutlierClipped_res','Res_Clip','Res','Clip','Title'};
    SaveDataGroup2_Default = {'Normal'};


    InWorkspace = who;
    for i = 1:numel(InWorkspace)

        Save_flag = logical(sum(cellfun(@numel,regexpi(InWorkspace{i},SaveData))));

        if(Save_flag)

            Field1 = cellfun(@numel,regexpi(InWorkspace{i},SaveDataGroup1));
            Field1 = SaveDataGroup1_Assign(logical(Field1));
            if(isempty(Field1)); Field1 = SaveDataGroup1_Default; end
            Field2 = cellfun(@numel,regexpi(InWorkspace{i},SaveDataGroup2));

            % Take the longest match
            bla = InWorkspace{i};
            test = SaveDataGroup2_Assign(logical(Field2));
            Field2 = test( (max(cellfun(@numel,test)) == cellfun(@numel,test)) ); 

            if(isempty(Field2)); Field2 = SaveDataGroup2_Default; end

            AllMaps.(Field1{1}).(Field2{1}) = eval([InWorkspace{i}]);

        end


    end

end

clearvars -except AllMaps out_dir tmp_dir Par WaterRefState

% clearvars -except mask mask_res MetData_Ratio MetData_res_Ratio Ratios MetData_amp MetData_amp_OutlierClipped HagbergMalig* SynthMap* ...
% MetData_amp_res MetData_amp_OutlierClipped_res MetData_amp_title MetData_extra MetData_extra_res MetData_extra_title MetData_sd MetData_sd_clipped MetData_sd_clipped_res MetData_sd_title out_dir

if (WaterRefState == 3) % Store water maps in different array
    save(sprintf('%s/maps/AllMaps_Water.mat',out_dir));
else
    save(sprintf('%s/maps/AllMaps.mat',out_dir),'-v7.3');
end
   
end