%% Description: % Create Nifti file containing LCModel spectra and fits, as saved in .coord files




%% 0. DEFINITIONS, PREPARATIONS


function CreateSpectralNiftiMap(tmp_dir)
eval(fileread([tmp_dir '/Parameter2.m']))
load([out_dir '/Parameters.mat']);
WriteMetabos = regexp(SpectralMap_options,',','split');

% Raw Info
RawInd =  ~cellfun(@isempty,regexp(WriteMetabos,'Raw-'));
tmp = WriteMetabos(RawInd);
WriteMetabos(RawInd) = [];
WriteMetabos(cellfun(@isempty,WriteMetabos)) = [];
tmp = regexp(tmp,'-','split');
tmp = cat(1,tmp{:});

WriteRaw.Functions = cell(0);
WriteRaw.DataSet = cell(0);
if(numel(tmp) > 0)
    tmp(:,1) = [];
    WriteRaw.Functions = tmp(:,1);
    WriteRaw.DataSet = tmp(:,2);
    clear tmp RawInd
end


%% Read Coord-Files

CoordFiles = dir([out_dir '/spectra/CoordFiles']);
CoordFiles = {CoordFiles.name};
CoordFiles(1:2) = [];
CoordFiles_Full = strcat([out_dir '/spectra/CoordFiles/'],CoordFiles);

FirstCoordFile = struct();
CurFileNo = 0;
while(~isfield(FirstCoordFile,'NumberOfPoints'))
    CurFileNo = CurFileNo + 1;
    FirstCoordFile = read_coord_file(CoordFiles_Full{CurFileNo});
end
SpectrumMap = zeros([Par.CSI.nFreqEnc Par.CSI.nPhasEnc Par.CSI.nPartEnc*Par.CSI.nSLC FirstCoordFile.NumberOfPoints],'single');
FitMap = SpectrumMap;
BaselineMap = SpectrumMap;
MetaboMaps = cell([1 numel(WriteMetabos)]);
for ii = 1:numel(WriteMetabos)
   MetaboMaps{ii} = SpectrumMap;
end

% Fix for unmatching patient name
Tmp = regexp(CoordFiles{1},'^(?<patient_name>\w+)_\w+_\w+_\w+\.coord', 'names');
Par.CSI.PatName = Tmp.patient_name;

for xx = 1:size(FitMap,1)
    for yy = 1:size(FitMap,2)
        for zz = 1:size(FitMap,3)

                xx_Nii = size(FitMap,1) - xx + 1;
                yy_Nii = size(FitMap,2) - yy + 1;
                
                
                FileName = sprintf('%s/spectra/CoordFiles/%s_x%02d_y%02d_z%02d.coord', out_dir, Par.CSI.PatName, xx, yy, zz);
                if(~exist(FileName,'file'))
                    continue
                end

                % Read Coord File
                try
                    CurCoord = read_coord_file(FileName);
                catch
                    continue
                end
                if(numel(CurCoord.ppm_points) == 1 && CurCoord.ppm_points == 0)
                    continue
                end
                
                % Assign Data to correct position
                SpectrumMap(xx_Nii,yy_Nii,zz,:) = CurCoord.Spec;
                FitMap(xx_Nii,yy_Nii,zz,:) = CurCoord.Fit;
                BaselineMap(xx_Nii,yy_Nii,zz,:) = CurCoord.Baseline;
                for ii = 1:numel(WriteMetabos)
                    if(isfield(CurCoord,'Metabos') && isfield(CurCoord.Metabos,WriteMetabos{ii}))       % If Metabos doesnt exist something is wrong...
                        MetaboMaps{ii}(xx_Nii,yy_Nii,zz,:) = CurCoord.Metabos.(WriteMetabos{ii});
                    end
                end
                PPMExample = CurCoord.ppm_points;
                
        end
    end
end




%% Read & Modify Header of a 3D Nifti-File

NiftiFiles = dir([out_dir '/maps/Orig/']);
NiftiFiles = {NiftiFiles.name};
bla = find(~cellfun(@isempty,regexp(NiftiFiles,'\.nii')));
Header_3d = niftiinfo([out_dir '/maps/Orig/' NiftiFiles{bla(1)}]);
clear NiftiFiles bla

% Modify 3D header --> 4D header
Header_4d = Header_3d;
Header_4d.ImageSize = size(FitMap);
Header_4d.PixelDimensions = [Header_4d.PixelDimensions PPMExample(2)-PPMExample(1)];
Header_4d.TimeOffset = PPMExample(1);
% Header_4d.Filesize = Header_4d.Filesize * 300;
Header_4d.DisplayIntensityRange = [0 0.01];
% Header_4d.TimeUnits = 'PartsPerMillion';
% Header_4d.raw.xyzt_units = 42;
%Header_4d.Transform.Dimensionality =4;



%% Write 4D data with modified Header 
niftiwrite(SpectrumMap,[out_dir '/maps/SpecMap_LCMInput.nii'],Header_4d,'compressed',true)
niftiwrite(FitMap,[out_dir '/maps/SpecMap_LCMFit.nii'],Header_4d,'compressed',true)
niftiwrite(BaselineMap,[out_dir '/maps/SpecMap_LCMBaseline.nii'],Header_4d,'compressed',true)
for ii = 1:numel(WriteMetabos)
    niftiwrite(MetaboMaps{ii},[out_dir '/maps/SpecMap_' WriteMetabos{ii} '.nii'],Header_4d,'compressed',true)
end



%% Raw Data


warning('off'); load([out_dir '/CombinedCSI.mat'],'ReadInInfo','Par'); warning('on'); 
if(exist('ReadInInfo','var'))
   Par = ReadInInfo.Par; 
   Par.Dwelltime = Par.Dwelltime*2;
else
    Par = Par.CSI;
    Par.Dwelltime = Par.Dwelltimes(1);
end

for ii = 1:numel(WriteRaw.DataSet)
    
    CurFun = eval(['@' WriteRaw.Functions{ii}]);
    
    load([out_dir '/CombinedCSI.mat'],WriteRaw.DataSet{ii});
    CurCSI = eval(WriteRaw.DataSet{ii});
    if(isstruct(CurCSI))
        bak = CurCSI; clear CurCSI; CurCSI = bak.Data; clear bak;
    end
    CurCSI=flip(flip(CurCSI,1),2);

    CurCoord.ppm_points_raw=compute_chemshift_vector(Par.LarmorFreq,Par.Dwelltime/10^9,size(CurCSI,4));
    ppm_raw=CurCoord.ppm_points_raw;
    
    SpecMap_raw = single(feval(CurFun,fftshift(fft(CurCSI,[],4),4)));
    

    Header_4d_raw = Header_3d;
    Header_4d_raw.ImageSize = size(SpecMap_raw);
    Header_4d_raw.PixelDimensions = [Header_4d_raw.PixelDimensions ppm_raw(2)-ppm_raw(1)];
    Header_4d_raw.TimeOffset = ppm_raw(1);
    Header_4d_raw.DisplayIntensityRange = [0 0.01];

    niftiwrite(SpecMap_raw,[out_dir '/maps/SpecMap_raw_' WriteRaw.DataSet{ii} '_' WriteRaw.Functions{ii} '.nii'],Header_4d_raw,'compressed',true)

    clear CurCSI;
end

end
