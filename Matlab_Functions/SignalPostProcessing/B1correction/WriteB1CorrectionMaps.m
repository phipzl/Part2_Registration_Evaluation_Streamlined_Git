function WriteB1CorrectionMaps(CorrectionMaps, save_dir, attribute)

% Hardcoded here... Not ideal. 
MetMATLAB= ["tCho" 	"tCr" 		"GABA" 	"Glu" 	"Gln" 	"Gly" 	"GSH" 	"mIns" 	"NAA" 	"NAAG" 	"Ser" 	"Tau" 	"water"];
MetFiles = ["GPC+PCh" 	"Cr+PCr"	"GABA" 	"Glu" 	"Gln" 	"Gly" 	"GSH" 	"Ins" 	"NAA" 	"NAAG" 	"Ser" 	"Tau" 	"water"];
% MetMATLAB= ['tCho' 	'tCr' 		'GABA' 	'Glu' 	'Gln' 	'Gly' 	'GSH' 	'mIns' 	'NAA' 	'NAAG' 	'Ser' 	'Tau' 	'HHO'];
% MetFiles = ['GPC+PCh' 'Cr+PCr'	'GABA' 	'Glu' 	'Gln' 	'Gly' 	'GSH' 	'Ins' 	'NAA' 	'NAAG' 	'Ser' 	'Tau' 	'water'];
 
if length(MetMATLAB) ~= length(MetFiles)
	fprintf('ERROR: Discrepancy detected in WriteB1CorrectionMaps.m. Aborting.');
	length(MetMATLAB)
	length(MetFiles)
	return
end



% Standard File Write Procedure (like in extract_met_maps.m)
for i = 1:length(MetMATLAB)
	
	tmp_map = CorrectionMaps.GM.(MetMATLAB(i));
	path = sprintf('%s/%s_GM_%scorr_map.raw',save_dir,MetFiles(i),attribute);
	fid = fopen(path,'w+');
	fwrite(fid,tmp_map,'float');
	fclose(fid);    
	
	tmp_map = CorrectionMaps.WM.(MetMATLAB(i));
	path = sprintf('%s/%s_WM_%scorr_map.raw',save_dir,MetFiles(i),attribute);
	fid = fopen(path,'w+');
	fwrite(fid,tmp_map,'float');
	fclose(fid);    
	
	tmp_map = CorrectionMaps.Combined.(MetMATLAB(i));
	path = sprintf('%s/%s_Comb_%scorr_map.raw',save_dir,MetFiles(i),attribute);
	fid = fopen(path,'w+');
	fwrite(fid,tmp_map,'float');
	fclose(fid);    
	
end

fprintf('Correction maps written to %s.\n',save_dir)


end
