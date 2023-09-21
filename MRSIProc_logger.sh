#!/bin/bash
# MRSIProc_logger.sh
# Created in May 2022 by Philipp Lazen
# Writes a small overview of completed processing together with the total processing time into a log file.  
# Requires exporting volindex, dataset, MRSI for volunteers in the run file.
# Requires exporting protocol, ptindex for patients in the run file.

#MRSIProcLog=/ceph/mri.meduniwien.ac.at/departments/radiology/mrsbrain/home/plazen/WIP/MRSI_PROCESSING.log
MRSIProcLog=/ceph/mri.meduniwien.ac.at/departments/radiology/mrsbrain/lab/Sourcecode/MRSI_Processing_ReleaseVersions/plazen/PROCESSINGLOG.log

while getopts 'l:m:t:?' OPTION
do
	case $OPTION in 
		t) 	time="$OPTARG"
			;;
		m) 	mode="$OPTARG"
			;;
		l)	MRSIProcLog="$OPTARG"			
			;;
		?)	printf "\nMRSIProc_logger.sh
Flags: 
-t	Time passed, needs \$SECONDS as argument. Required!
-m	Mode, can be \"volunteer\" or \"patient\". Technically optional but strongly encouraged.
-l	/PATH/TO/LOGFILE (optional).
-?	Displays this help.

Example usage: ./MRSIProc_logger.sh -t $SECONDS -m \"volunteer\"\n"
			exit 0
			;;
	esac
done

# if [[ $mode == "" ]]; then echo "Error: No mode set. Did you forget setting the flag?"; exit 1; fi


let "hours=time/3600"
let "minutes=(time%3600)/60"
let "seconds=(time%3600)%60"
touch $MRSIProcLog

if [[ $mode == "volunteer" ]]; then
	echo -e "$volindex$dataset$MRSI: " >> $MRSIProcLog
elif [[ $mode == "patient" ]]; then
	echo -e "$protocol $ptindex: " >> $MRSIProcLog
fi

echo -e "Completed in $hours hour(s), $minutes minute(s) and $seconds second(s) on:" >> $MRSIProcLog
date >> $MRSIProcLog

WAI=$(whoami)
HN=$(hostname)
echo -e "Processed by $WAI on $HN.\n" >> $MRSIProcLog

