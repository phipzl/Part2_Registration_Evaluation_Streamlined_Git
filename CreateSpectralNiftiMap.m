%% Description: % Create Nifti file containing LCModel spectra and fits, as saved in .coord files


%% 0. DEFINITIONS, PREPARATIONS
function CreateSpectralNiftiMap(tmp_dir)
eval(fileread([tmp_dir '/Parameter2.m']))
load([out_dir '/Parameters.mat']);
load([out_dir '/CombinedCSI.mat']);


%% Read Coord-Files

% CoordFiles = dir([out_dir '/spectra/CoordFiles']);
% CoordFiles = {CoordFiles.name};
% CoordFiles(1:2) = [];
% CoordFiles_Full = strcat([out_dir '/spectra/CoordFiles/'],CoordFiles);

% FirstCoordFile = struct();
% CurFileNo = 0;
% while(~isfield(FirstCoordFile,'NumberOfPoints'))
%     CurFileNo = CurFileNo + 1;
%     FirstCoordFile = read_coord_file(CoordFiles_Full{CurFileNo});
% end
SpectrumMap = zeros([Par.CSI.nFreqEnc Par.CSI.nPhasEnc Par.CSI.nPartEnc*Par.CSI.nSLC size(csi,4)],'single');
FitMap = SpectrumMap;
BaselineMap = SpectrumMap;

for xx = 1:size(FitMap,1)
    for yy = 1:size(FitMap,2)
        for zz = 1:size(FitMap,3)

                xx_Nii = xx;
                yy_Nii = yy;
                
%                 
%                 FileName = sprintf('%s/spectra/CoordFiles/%s_x%02d_y%02d_z%02d.coord',out_dir,Par.CSI.PatName, xx, yy, zz);
%                 if(~exist(FileName,'file'))
%                     continue
%                 end
% 
%                 % Read Coord File
%                 CurCoord = read_coord_file(FileName);
%                 if(numel(CurCoord.ppm_points) == 1 && CurCoord.ppm_points == 0)
%                     continue
%                 end
                
                % Assign Data to correct position
                SpectrumMap(xx_Nii,yy_Nii,zz,:) = abs(fftshift(fft(csi(xx_Nii,yy_Nii,zz,:))));
%                 FitMap(xx_Nii,yy_Nii,zz,:) = CurCoord.Fit;
%                 BaselineMap(xx_Nii,yy_Nii,zz,:) = CurCoord.Baseline;
                PPMExample = compute_chemshift_vector_1_2(ReadInInfo.Par.LarmorFreq, ReadInInfo.Par.Dwelltime*1/10^9,size(csi,4));
                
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
Header_4d.ImageSize = size(SpectrumMap);
Header_4d.PixelDimensions = [Header_4d.PixelDimensions PPMExample(2)-PPMExample(1)];
Header_4d.TimeOffset = PPMExample(1);
% Header_4d.Filesize = Header_4d.Filesize * 300;
Header_4d.DisplayIntensityRange = [0 0.01];
% Header_4d.TimeUnits = 'PartsPerMillion';
% Header_4d.raw.xyzt_units = 42;
%Header_4d.Transform.Dimensionality =4;



%% Write 4D data with modified Header 
niftiwrite(SpectrumMap,[out_dir '/maps/SpectrumMap.nii'],Header_4d,'compressed',true)
% niftiwrite(FitMap,[out_dir '/maps/FitMap.nii'],Header_4d,'compressed',true)
% niftiwrite(BaselineMap,[out_dir '/maps/BaselineMap.nii'],Header_4d,'compressed',true)



end