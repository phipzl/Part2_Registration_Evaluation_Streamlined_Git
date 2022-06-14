function ReferenceMaps = WaterReference(CorrectionMaps)

MetMATLAB= ["tCho" 	"tCr" 		"GABA" 	"Glu" 	"Gln" 	"Gly" 	"GSH" 	"mIns" 	"NAA" 	"NAAG" 	"Ser" 	"Tau" 	"HHO"];
MetFiles = ["GPC+PCh" 	"Cr+PCr"	"GABA" 	"Glu" 	"Gln" 	"Gly" 	"GSH" 	"Ins" 	"NAA" 	"NAAG" 	"Ser" 	"Tau" 	"water"];
 
if length(MetMATLAB) ~= length(MetFiles)
	fprintf('ERROR: Discrepancy detected in WriteB1CorrectionMaps.m. Aborting.');
	length(MetMATLAB)
	length(MetFiles)
	return
end



% Standard File Write Procedure (like in extract_met_maps.m)
for i = 1:length(MetMATLAB)-1
	
ReferenceMaps.GM.(MetMATLAB(i)) = CorrectionMaps.GM.(MetMATLAB(i)) / CorrectionMaps.GM.HHO; ;	
ReferenceMaps.WM.(MetMATLAB(i)) = CorrectionMaps.WM.(MetMATLAB(i)) / CorrectionMaps.WM.HHO; ;	
ReferenceMaps.Combined.(MetMATLAB(i)) = ...
			    CorrectionMaps.Combined.(MetMATLAB(i)) / ...
			    CorrectionMaps.Combined.HHO; ;	
	
end

fprintf('B1 correction maps written to %s.\n',save_dir)


end
