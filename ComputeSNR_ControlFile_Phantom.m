% See "Compute_SNR_matrix_1_6.m" (or later) for the definitions of the variables.



IdealMetabo_CS = 2.01;
IdealRef_CS = 4.7;
NoiseRegion_CS = {[5.7 7.3],[7.9 8.4]};
SeekMetabo.SNRthreshold = 3.5;
SeekMetabo.SimilarBasisSignals_Ratio = 9/5;
SeekMetabo.PeakRegionWidth_IfWaterFound = 0.5;
SeekMetabo.PeakRegionWidth_IfWaterNotFound = 0.5;
SeekMetabo.LinewidthToBasisDistanceFactor = 9/3;
SeekMetabo.ClipBasisRegionPeakdistance = 0.16;

