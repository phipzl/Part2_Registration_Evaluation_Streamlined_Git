function [NoPeakFound,Results] = seek_peak(Signal,Settings)
%
% seek_peak, find peaks within a spectrum with different criteria.
%
% This function was written by Bernhard Strasser, 2011 - 2012.
%
%
% The function searches for a peak and decides with different criteria if it is a peak or not. It then gives you where the peak and where the basis of the peak was found, and other stuff.
% The criteria are:
% - 'SNR_Criterion': checks if the assumed peak (max of region) is SNR_Criterion_value times higher than the border of the region; this value must be given to the function
% - No other working criteria yet, only ideas.
%
% [SNR_mat,Shift_mat] = compute_SNR_matrix_x_y(InData,OutInfo,LarmorFreq,dwelltime,zerofilling,NoiseRegion_CS,SeekMetabo,Settings.Phantom_flag)
%
%
% Input:
% Signal:               The signal in frequency domain.  
%
% Settings.SeekPeakRegion:       The region in points where the peak should be searched for in the signal, e.g. Settings.SeekPeakRegion = [30, 60]
% Settings.Use_RealAbs:          If the peak should be searched in real or absolute spectrum.
% Settings.PolyfitOrder:         The order of the polynom. This polynom defines the "Baseline" of the spectrum and gets subtracted. If Settings.PolyfitOrder = 0, nothing is done. 
%                       This definition of the Baseline lead to big troubles, avoid using it.
% Settings.Phantom_flag:         If the signal comes from a phantom data set. The "Basis Points" are computed differently in that case.
% Settings.seek_criteria:        Cell array of character arrays determining which peak-criteria should be used. Several criteria can be used independently for checking for the peak.
%                       Possible entries: 'SNR_Criterion', 'Mean_Criterion' (not working!), 'findpeaks' (not working!), 'SubBas' (not working!).
% Settings.seek_criteria_values: Cell array of cell arrays. For each criterion you want to use you have to pass over a cell array of values, bundled together in a cell array. These values are
%                       used to control the peak-finding process.
%                       In case of the only working criterion, the 'SNR_Criterion', these values are:
%                           * Settings.seek_criteria_values{1}: Noise:  2*standard deviation of the noise.
%                           * Settings.seek_criteria_values{2}: SNR_threshold: SNR-threshold for considering some maximum as peak or not
%                           * Settings.seek_criteria_values{3}: SimilarBasisSignals_Ratio: Used for the SimilarBasisSignals-SubCriterion. See Below.
%                           * Settings.seek_criteria_values{4}: BasisRegion_Width: This value gives the extent of the regions where to search for the Basis points
%                           * Settings.seek_criteria_values{5}: Results.LeftBasisRegion_PeakDistance: Distance of the left basis region to the found (or assumed) peak
%                           * Settings.seek_criteria_values{6}: Results.RightBasisRegion_PeakDistance: Same for right Basis-point
%
%
% Output
% NoPeakFound:          If true, within the Settings.SeekPeakRegion nothing was found that fulfils the criteria for countin as a peak.
% Results.Peak_Point:           The spectral point where the peak was found (or searched if no peak was found).
% Results.Basis_Point:          The points defined as the basis of the peak to its left and right. The difference of the peak minus these points is the peak height.
% Results.Basis_Signal:         The Signal of the spectrum at the Results.Basis_Points
% Results.Basis_Signal_Mean:    The mean of the right and left Results.Basis_Signals
% Results.LeftBasisRegion:      The region where the left Results.Basis_Point was searched
% Results.RightBasisRegion:     Like Left.
% Results.Polyfit_Signal:       The polynom-spectrum.
% Results.Signal_SubBas:        Signal - Results.Polyfit_Signal
%
% Feel free to change/reuse/copy the function. 
% If you want to create new versions, don't degrade the options of the function, unless you think the kicked out option is totally useless.
% Easier ways to achieve the same result & improvement of the program or the programming style are always welcome!
% File dependancy: None

% Further remarks:




% Seeks peak within a given region with criteria:
%  - 'SNR_Criterion': checks if the assumed peak (max of region) is SNR_Criterion_value times higher than the border of the region; this value must be given to the function
%  - 



%% 0. Declarations, Preparations, Definitions

% Declarations

% Definitions
NoPeakFound = true;
if(~exist('Settings','var'))
	fprintf('\nProblem: No Settings.')
	Results = 0;
	return;
end
if(~isfield(Settings,'Use_RealAbs'));
	Settings.Use_RealAbs = 'real';
end



% Preparations



% 0.1 Search which criteria should be checked and in which cell-array-index of seek-criteria this can be found. Easier would be to use a structure.
% Several criteria can be checked for the same criteria, thus this is so complicated.

SNR_crit_index = strcmpi(Settings.seek_criteria,'SNR_Criterion');
SNR_crit_flag = logical(sum(SNR_crit_index));

mean_crit_index = strcmpi(Settings.seek_criteria,'Mean_Criterion');
mean_crit_flag = logical(sum(mean_crit_index));

findpeaks_crit_index = strcmpi(Settings.seek_criteria,'findpeaks');
findpeaks_crit_flag = logical(sum(findpeaks_crit_index));

SubBas_crit_index = strcmpi(Settings.seek_criteria,'SubBas');
SubBas_crit_flag = logical(sum(SubBas_crit_index));




% 0.3
Signal_RealAbs = eval([ Settings.Use_RealAbs '(Signal);' ]);


% 0.4 Subtract baseline of real and imaginary spectra

% 0.4.1 Fit Signal
if(isfield(Settings,'PolyfitOrder') && Settings.PolyfitOrder > 0)
    Results.Polyfit_Signal = polyfit(Settings.PolyfitRegion(1):Settings.PolyfitRegion(2), Signal_RealAbs(Settings.PolyfitRegion(1):Settings.PolyfitRegion(2)),Settings.PolyfitOrder);                       % Fit baseline
    Results.Signal_SubBas = Signal_RealAbs - polyval(Results.Polyfit_Signal,1:size(Signal,2));   
elseif(isfield(Settings,'PolyfitOrder') && Settings.PolyfitOrder == 0)
	Results.Signal_SubBas = Signal_RealAbs - mean(Signal_RealAbs(Settings.PolyfitRegion(1):Settings.PolyfitRegion(2)));
else
    Results.Signal_SubBas = Signal_RealAbs;
    Results.Polyfit_Signal = 0;
end

% Instead of PolyFit, use apodized signal as Baseline
% Signal_Time = ifft(ifftshift(Signal));
% Signal_Time_Apod = Signal_Time .* exp(-ApodValue*((1:numel(Signal_Time))-1)/numel(Signal_Time));
% Signal_Baseline = fftshift(fft(Signal_Time_Apod));
% Results.Signal_SubBas = eval([ Settings.Use_RealAbs '(Signal - Signal_Baseline);' ]);



%% 1. SNR Criterion

if(SNR_crit_flag)

    
    % 1.0 Get the Criterion Values
    % If input variables were omitted.
    if(numel(Settings.seek_criteria_values{SNR_crit_index}) < 4)
        BasisRegion_Width = 0;
        Results.LeftBasisRegion_PeakDistance = 0;
        Results.RightBasisRegion_PeakDistance = 0;
    else
        BasisRegion_Width = Settings.seek_criteria_values{SNR_crit_index}{4};                % Look in certain region for minimum (considered as Basis-point): This value gives the extent of the region
        Results.LeftBasisRegion_PeakDistance = Settings.seek_criteria_values{SNR_crit_index}{5};     % Look for Left Basis-point Results.LeftBasisRegion_PeakDistance away from the found peak 
        Results.RightBasisRegion_PeakDistance = Settings.seek_criteria_values{SNR_crit_index}{6};    % Same for right Basis-point
    end

    
    Noise = Settings.seek_criteria_values{SNR_crit_index}{1};                                % 2*standard deviation of the noise.
    SNR_threshold = Settings.seek_criteria_values{SNR_crit_index}{2};                        % SNR-threshold for considering some maximum as peak or not
    SimilarBasisSignals_Ratio = Settings.seek_criteria_values{SNR_crit_index}{3};            % Used for the SimilarBasisSignals-SubCriterion. See Below.
    
    
    % 1.1 Find Maximum of Signal
    Results.Peak_Point = find(Results.Signal_SubBas(Settings.SeekPeakRegion(1):Settings.SeekPeakRegion(2)) == max(Results.Signal_SubBas(Settings.SeekPeakRegion(1):Settings.SeekPeakRegion(2))));
    Results.Peak_Point = Results.Peak_Point + Settings.SeekPeakRegion(1) - 1;

    
    % 1.2 Define BasisRegion, i.e. the region where to "search" for the "Basis", and the points "Left/RightResults.Basis_Point" which define where th 
    Results.LeftBasisRegion = [Results.Peak_Point - Results.LeftBasisRegion_PeakDistance - round(BasisRegion_Width/2), Results.Peak_Point - Results.LeftBasisRegion_PeakDistance + round(BasisRegion_Width/2)];
    Results.RightBasisRegion = [Results.Peak_Point + Results.RightBasisRegion_PeakDistance - round(BasisRegion_Width/2), Results.Peak_Point + Results.RightBasisRegion_PeakDistance + round(BasisRegion_Width/2)];
    LeftResults.Basis_Point = round(mean([Results.LeftBasisRegion(1),Results.LeftBasisRegion(2)]));         % The LeftResults.Basis_Signal is most probably nowhere in the spectrum, so just take the middle of the Region where to plot the LeftResults.Basis_Signal
    RightResults.Basis_Point = round(mean([Results.RightBasisRegion(1),Results.RightBasisRegion(2)]));
 
    
    % 1.3 Compute Signals
    Results.Peak_Signal = Results.Signal_SubBas(Results.Peak_Point);
    
    
    % 1.4 Compute the Basis Signal
    if(Results.LeftBasisRegion_PeakDistance == 0 || Results.RightBasisRegion_PeakDistance == 0)
        LeftResults.Basis_Signal = 0;
        RightResults.Basis_Signal = 0;
        Results.Basis_Signal_Mean = 0;
        
    else
        LeftResults.Basis_Signal = mean(Results.Signal_SubBas(Results.LeftBasisRegion(1):Results.LeftBasisRegion(2)));
        RightResults.Basis_Signal = mean(Results.Signal_SubBas(Results.RightBasisRegion(1):Results.RightBasisRegion(2)));
        if(Settings.Phantom_flag)
            Results.Basis_Signal_Mean = min(Results.Signal_SubBas(Results.LeftBasisRegion(1):Results.RightBasisRegion(2)));
        else
            Results.Basis_Signal_Mean = mean([LeftResults.Basis_Signal,RightResults.Basis_Signal]);
        end 
        
    end
    
    
    % 1.5 Compute PeakHeight, Compute SNR    
    Peak_Height = Results.Peak_Signal - Results.Basis_Signal_Mean;
    SNR = Peak_Height / (2*Noise);   
    
    
    % 1.6 Bais-Below-Peak Criterion: Both Basis Signals must be below the Peak.
    if(LeftResults.Basis_Signal < Results.Peak_Signal && RightResults.Basis_Signal < Results.Peak_Signal)
        BasisBelowPeak_crit = true;
    else
        BasisBelowPeak_crit = false;
    end

    
    % 1.7 SimilarBasisSignals Criterion: The Basis signals should be similar in height.
    if(abs(LeftResults.Basis_Signal - RightResults.Basis_Signal) < abs(Results.Peak_Signal - max(LeftResults.Basis_Signal,RightResults.Basis_Signal))*SimilarBasisSignals_Ratio)     % 4/5; The higher the value the more tolerant this criterion is. 
        SimilarBasisSignals_crit = true;                                                                                                     % If e.g. this value is 1, the criterion means that the Results.Basis_Signals must be  
    else                                                                                                                                     % closer than the Peak-signal and the higher Basis signal.
        SimilarBasisSignals_crit = false;
    end
    
    
    % 1.8 SNR_criterion
    SNR_crit = logical(SNR > SNR_threshold);
    
    
    % 1.9 Combine All Criteria
    NoPeakFound = ~(SNR_crit * BasisBelowPeak_crit * SimilarBasisSignals_crit);    


    % 1.10 Output Assignments
    Results.Basis_Point = [LeftResults.Basis_Point,RightResults.Basis_Point];
    Results.Basis_Signal = [LeftResults.Basis_Signal,RightResults.Basis_Signal];
   
  

    
end



%% 2. NOT WORKING: Mean Criterion

if(mean_crit_flag)

    % 2.0 Get the criterion values
    PointsPerSubregion = Settings.seek_criteria_values{mean_crit_index}{1};
    
    
    % 2.1 Preparations
    
    TotalPeakregionPoints = Settings.SeekPeakRegion(2) - Settings.SeekPeakRegion(1) + 1;
    TotalSubregions = round(TotalPeakregionPoints/PointsPerSubregion);
    
    
    % 2.2 Compute a polyfit for real and imaginary part and subtract that from the signal
    
    Results.Polyfit_Signal_Real = polyfit(Settings.SeekPeakRegion(1):Settings.SeekPeakRegion(2),real(Signal(Settings.SeekPeakRegion(1):Settings.SeekPeakRegion(2))),1);
    Results.Polyfit_Signal_Imag = polyfit(Settings.SeekPeakRegion(1):Settings.SeekPeakRegion(2),imag(Signal(Settings.SeekPeakRegion(1):Settings.SeekPeakRegion(2))),1);
    
    Results.Signal_SubBas = Signal - Polyval(Results.Polyfit_Signal_Real,Settings.SeekPeakRegion(1):Settings.SeekPeakRegion(2)) - 1i*Polyval(Results.Polyfit_Signal_Imag,Settings.SeekPeakRegion(1):Settings.SeekPeakRegion(2));
    
    
    % 2.3 - 2.8 while loop: search for peaks as long as peaks are found
    search_on = true;
    while(search_on)
       
        % 2.3 Find maximum in spectrum
        Results.Peak_Point = eval(['find(' Settings.Use_RealAbs '(Results.Signal_SubBas(min(Settings.SeekPeakRegion):max(Settings.SeekPeakRegion))) == max(' Settings.Use_RealAbs '(Results.Signal_SubBas(min(Settings.SeekPeakRegion):max(Settings.SeekPeakRegion)))));']);
        Results.Peak_Point = Results.Peak_Point + min(Settings.SeekPeakRegion) - 1;
        
        % 2.4 Divide the Settings.SeekPeakRegion in Subregions with PointsPerSubregion points
        Subregions 
        
    end


else
    mean_crit = true;
end


%% 3. NOT WORKING: findpeaks Function

if(findpeaks_crit_flag)
    
    % 3.0 Get the Criterion Values
    SlopeThreshold = Settings.seek_criteria_values{1};                            % Threshold for first derivative: If 
    AmpThreshold = Settings.seek_criteria_values{2};                    % SNR-threshold for considering some maximum as peak or not
    smoothwidth = Settings.seek_criteria_values{3};                % Look in certain region for minimum (considered as Basis-point): This value gives the extent of the region
    peakgroup = Settings.seek_criteria_values{4};     % Look for Left Basis-point this value points away from the found peak 
    smoothtype = Settings.seek_criteria_values{5};    % Same for right Basis-point


    Peaks = findpeaksG(Settings.SeekPeakRegion(1):Settings.SeekPeakRegion(2),real(Results.Signal_SubBas(Settings.SeekPeakRegion(1):Settings.SeekPeakRegion(2))), ...
		SlopeThreshold,AmpThreshold,smoothwidth,peakgroup,smoothtype);
    
	
	Peaks
	close all; 
	figure; plot(Results.Signal_SubBas);
	figure; plot(Results.Signal_SubBas(Settings.SeekPeakRegion(1):Settings.SeekPeakRegion(2))); 
	if(Peaks(1,1) ~= 0)
		hold on
		for i = 1:size(Peaks,1)
			plot([Peaks(i,2)-Settings.SeekPeakRegion(1)+1 Peaks(i,2)-Settings.SeekPeakRegion(1)+1], ...
			[min(Results.Signal_SubBas(Settings.SeekPeakRegion(1):Settings.SeekPeakRegion(2))) max(Results.Signal_SubBas(Settings.SeekPeakRegion(1):Settings.SeekPeakRegion(2)))],'r')
		end
		hold off
	end
	pause

	if(Peaks(1,1) ~= 0)
		NoPeakFound = false;
		Results.Peak_Point = Peaks(1,2);
	else
		Results.Peak_Point = NaN;
	end

end


%% 4. NOT WORKING: SubBas Criterion

if(SubBas_crit_flag)
    
    % 4.1 Find Maximum of Signal
    Results.Peak_Point = find(Results.Signal_SubBas(Settings.SeekPeakRegion(1):Settings.SeekPeakRegion(2)) == max(Results.Signal_SubBas(Settings.SeekPeakRegion(1):Settings.SeekPeakRegion(2))));
    Results.Peak_Point = Results.Peak_Point + Settings.SeekPeakRegion(1) - 1;
    
    % 4.2 Basis
    
    Results.LeftBasisRegion = [Results.Peak_Point - 15, Results.Peak_Point - 5];
    Results.RightBasisRegion = [Results.Peak_Point + 5, Results.Peak_Point + 15];
    LeftResults.Basis_Point = Results.Peak_Point - 10;
    RightResults.Basis_Point = Results.Peak_Point + 10;

    % 1.4 Compute Signals
    Results.Peak_Signal = Results.Signal_SubBas(Results.Peak_Point);
    LeftResults.Basis_Signal = 0;
    RightResults.Basis_Signal = 0;
    Results.Basis_Signal_Mean = 0;
    
    
    Results.Peak_Point = {Results.Peak_Point};
    Results.Peak_Signal = {Results.Peak_Signal};
    Results.Basis_Point = {[LeftResults.Basis_Point,RightResults.Basis_Point]};
    Results.Basis_Signal = {[LeftResults.Basis_Signal,RightResults.Basis_Signal]};
    Results.Basis_Signal_Mean = {Results.Basis_Signal_Mean};
    Results.LeftBasisRegion = {Results.LeftBasisRegion};
    Results.RightBasisRegion = {Results.RightBasisRegion}; 
      
    NoPeakFound = false;
    
end


