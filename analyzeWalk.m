function row = analyzeWalk(trial)
% Calculate speed, smooth it over five seconds, and compare stop times.
gps = readtable(sprintf('trial-%d.csv', trial), 'VariableNamingRule', 'preserve');
t = gps{:, 'Time (s)'};
% Each trial starts at (0,0). Offsets preserve the GPS step distances.
north = diff(gps{:, 'North (m)'});
east = diff(gps{:, 'East (m)'});
distance = hypot(east, north);
rawSpeed = distance ./ diff(t);

% Distance covered in the preceding five seconds, divided by five.
% Interpolate cumulative distance at the left edge of each window.
pathLength = [0; cumsum(distance)];
window = 5;
filteredSpeed = (pathLength - interp1(t, pathLength, t-window)) / window;
for k = find(diff(t) > window).'
    filteredSpeed(t > t(k) & t-window < t(k+1)) = NaN;
end

figure;
plot(t(2:end), rawSpeed, '.-');
hold on;
plot(t, filteredSpeed, 'LineWidth', 2);
grid on;
xlabel('Elapsed time (s)');
ylabel('Speed (m/s)');
title(sprintf('GPS walking speed - Trial %d', trial));
legend('Raw GPS speed', 'Trailing 5-second average');

%% Measure speed fluctuations over the final 15 seconds
% Two GPS positions give one speed, so rawSpeed starts at time t(2).
speedTime = t(2:end);
inFinal15 = speedTime >= t(end) - 15;

% Compare both curves at exactly the same timestamps.
filteredAtSpeedTime = filteredSpeed(2:end);
rawSD = std(rawSpeed(inFinal15));
filteredSD = std(filteredAtSpeedTime(inFinal15));
reduction = 100 * (1 - filteredSD / rawSD);

fprintf('Trial %d: raw SD = %.3f m/s, filtered SD = %.3f m/s, reduction = %.1f%%\n', ...
    trial, rawSD, filteredSD, reduction);


%% Compare when raw and filtered GPS speed indicate a stop
threshold = 0.5;      % Speed below which we consider a stop possible (m/s)
holdTime = 3;         % Require at least 3 seconds below the threshold
searchStart = 60;     % Both trials were already in the walking phase (s)

speeds = [rawSpeed, filteredAtSpeedTime];
stopTime = [NaN, NaN];  % Columns: raw, filtered

for signal = 1:2
    for k = find(speedTime >= searchStart).'
        % Use elapsed seconds because GPS readings are unevenly spaced.
        j = find(speedTime >= speedTime(k) + holdTime, 1);
        if isempty(j)
            break   % Too little recording left to confirm a stop
        end

        if all(speeds(k:j, signal) < threshold)
            stopTime(signal) = speedTime(k);  % Beginning of confirmed interval
            break
        end
    end
end

fprintf('Trial %d: raw stop %.1f s, filtered stop %.1f s, extra delay %.1f s\n', ...
    trial, stopTime(1), stopTime(2), stopTime(2) - stopTime(1));
% Export the walk and stop detail at consistent scales across trials.
ax = gca;
xlim([0 110]); ylim([0 3]);
subtitle('Walking-speed range; startup peaks extend above the axis');
exportgraphics(ax,sprintf('Trial%d_walk.png',trial),'Resolution',300);
xlim([70 85]); ylim([0 2]);
title(sprintf('Stop detection - Trial %d',trial));
subtitle(sprintf('Raw %.1f s, filtered %.1f s',stopTime(1),stopTime(2)));
yline(threshold,':','0.5 m/s','HandleVisibility','off');
xline(stopTime(1),'--','Color',[0.2 0.5 0.9],'HandleVisibility','off');
xline(stopTime(2),':','Color',[0.9 0.45 0.1],'HandleVisibility','off');
legend('Location','southoutside','Orientation','horizontal');
exportgraphics(ax,sprintf('Trial%d_stop.png',trial),'Resolution',300);
row = [trial,rawSD,filteredSD,reduction,stopTime,diff(stopTime)];
end
