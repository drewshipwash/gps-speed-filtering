% Run from the folder containing this script and the two CSV recordings.
results = [analyzeWalk(2); analyzeWalk(3)];
names = {'Trial','RawSD_mps','FilteredSD_mps','Reduction_pct','RawStop_s','FilteredStop_s','ExtraDelay_s'};
summaryTable = array2table(results,'VariableNames',names);
disp(summaryTable);
writetable(summaryTable,'results.csv');
