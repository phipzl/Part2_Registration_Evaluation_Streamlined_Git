Pathlis = genpath('/media/Daten/Arbeit/rad-d-mrsbrain/home/bstrasser/Sourcecode/Matlab_Functions');
Pathlis = regexp(Pathlis,':','split');
test = ~cellfun('isempty',strfind(Pathlis,'.git'));
Pathlis(test) = [];
Pathlis2 = cell([1 2*numel(Pathlis)]);
Pathlis2(1:2:end) = Pathlis;
Pathlis2(2:2:end) = {':'};
Pathlis = [Pathlis2{:}];
addpath(Pathlis)

clear Pathlis Pathlis2 test;