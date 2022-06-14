% See "Compute_SNR_matrix_1_6.m" (or later) for the definitions of the variables.



IdealMetabo_CS = 2.01;
IdealRef_CS = 4.7;
NoiseRegion_CS = {[9.5 11.0 ],[-1.5 -4.0],[11.0 13.0]};
SeekMetabo.SNRthreshold = 3.5;
SeekMetabo.SimilarBasisSignals_Ratio = 7/5;
SeekMetabo.PeakRegionWidth_IfWaterFound = 0.2;
SeekMetabo.PeakRegionWidth_IfWaterNotFound = 0.2;
SeekMetabo.LinewidthToBasisDistanceFactor = 3.2;
SeekMetabo.ClipBasisRegionPeakdistance = 0.18;
SeekRef_PeakRegion_DistToIdeal_CS = [0.17 0.17];
