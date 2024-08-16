% Calculates the B1 correction for some metabolites based on a B1vector.raw in out_dir/maps/Extra.
% Output are CorrectionMaps which ae written to files in subfolders.
% They can later be applied via mincmath (see GH_T1_WREF_weighting_v2.sh).
% Requires tmp_dir, out_dir


%% Retrieving transmitter voltage 

VolResultspath = '/ceph/mri.meduniwien.ac.at/departments/radiology/mrsbrain/lab/Process_Results/3DMRSIMAP_Volunteers/ReprocessingPL_202111';
    
if isfile([tmp_dir '/MeasurementInfos.txt'])        % isfile() requires MATLAB 2017b+
    fprintf('Loading voltage from MeasurementInfos.txt in tmp_dir: %s (created by read_csi_dat_new_v2.m).\n', tmp_dir);
    fid=fopen([tmp_dir '/MeasurementInfos.txt']);
    MsmtInfos = textscan(fid, '%s %s %s %s %s %s %s %s %s');  %, [1 20]
    fclose(fid);
    MsmtInfos = [MsmtInfos{:}];
    voltage=str2num(MsmtInfos{2,8});
elseif isfile([out_dir '/MeasurementInfos.txt'])        % isfile() requires MATLAB 2017b+
    fprintf('Loading voltage from MeasurementInfos.txt in out_dir: %s (created by read_csi_dat_new_v2.m).\n', out_dir);
    fid=fopen([out_dir '/MeasurementInfos.txt']);
    MsmtInfos = textscan(fid, '%s %s %s %s %s %s %s %s %s');  %, [1 20]
    fclose(fid);
    MsmtInfos = [MsmtInfos{:}];
    voltage=str2num(MsmtInfos{2,8});
elseif contains(out_dir, VolResultspath)                                               % Hack for 3DMRSIMAP B1 corr reprocessing
    fprintf('Loading voltage from CSV.\n');
    scaninfos  = sscanf(out_dir, [VolResultspath '/3DMRSIMAP_Vol_%2d_%c_%1d_*']);
    VolID   = scaninfos(1);
    SessID  = scaninfos(2)-64;          % (A, B -> 1, 2) 
    VolAcq  = scaninfos(3);
    % Load CSV with three columns: VolID, VolScan (1 & 2 for A & B), U (voltage)
    CSV = csvread('/ceph/mri.meduniwien.ac.at/departments/radiology/mrsbrain/lab/Sourcecode/MRSI_Processing_ReleaseVersions/Part2_Registration_Evaluation_v1.x14.23_PLfix/Matlab_Functions/SignalPostProcessing/B1correction/TransmitterVoltageLookup.csv',1,0);
    ind1 = find(CSV(:,1)==VolID);       % the rows containing the correct VolID
    ind2 = find(CSV(:,2)==SessID);      % the rows containing the correct SessID 
    % Load voltage
    if isempty((ind2(ind2==ind1(1)))); voltage = CSV(ind2(ind2==ind1(2)),3); end
    if isempty((ind2(ind2==ind1(2)))); voltage = CSV(ind2(ind2==ind1(1)),3); end
else    
    voltage = 270;
    fprintf('NO SOURCE FOUND FOR TRANSMIT VOLTAGE.\nI will use the default value of %i V for B1 correction. This may lead to inaccurate concentration estimates.\n', voltage);
end

fprintf('\n\nCalling B1correction.m with voltage: %i V.\n', voltage);

%%
[CorrectionMaps, CorrectionMaps_T1only] = B1correction(tmp_dir, out_dir, voltage, size(mask)); % added 20220322

% Writing maps
fprintf('\n\nWriting correction maps.\n');
pause(1)
B1corr_dir = sprintf('%s/maps/CE_Stuff/CorrectionMaps',out_dir);
mkdir(B1corr_dir)
WriteB1CorrectionMaps(CorrectionMaps, B1corr_dir, 'B1_');

T1corr_dir = sprintf('%s/maps/CE_Stuff/CorrectionMaps',out_dir);
mkdir(T1corr_dir)
WriteB1CorrectionMaps(CorrectionMaps_T1only, T1corr_dir, 'T1_');




%% If you use this as a standalone, you now have to do raw2mnc
% Simply open a terminal and run:
% export out_dir=/path/to/out/dir
% part2=/ceph/mri.meduniwien.ac.at/departments/radiology/mrsbrain/lab/Sourcecode/MRSI_Processing_ReleaseVersions/Part2_Registration_Evaluation_v1.x14.23_PLfix
% bash $part2/raw2mnc.sh
% bash $part2/GH_T1_WREF_weighting_v2.sh
