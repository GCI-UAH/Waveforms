% Copyright (c) 2026 Kun Chen-Hu
% Licensed under the EUPL-1.2-or-later.
% Reference: K. Chen-Hu et al., IEEE Transactions on Wireless Communications,
% vol. 20, no. 6, pp. 3366-3380, June 2021, doi: 10.1109/TWC.2021.3049530.

%% Example 2: Pilot placement and averaging for superimposed training
% This example demonstrates pilot insertion and observation averaging.
% It deliberately does not include a channel, noise, or channel estimator.

clear; clc; close all;

% Define a simple resource grid: rows are subcarriers and columns are time.
K = 12;
T = 16;
constellation = [1+1i, 1-1i, -1+1i, -1-1i] / sqrt(2);
dataIndices = randi(numel(constellation),K,T);
dataGrid = constellation(dataIndices);

% Example filter gains. Replace these values with the gains obtained from
% the CB-FMT filter and the resource-to-filter-bin mapping of your system.
filterGain = [0.08 0.12 0.18 0.25 0.42 0.60 0.78 0.91 0.96 0.99 0.94 0.85].';

% Compute a pilot-power profile and select resources with the weakest gain.
totalPilotPower = 1;
[pilotAmplitude, pilotPower, order] = ...
    cbfmt_pilot_pouring(filterGain,totalPilotPower);
numberOfPilotResources = 4;
pilotPositions = order(1:numberOfPilotResources);

% Use a known pilot symbol on the selected resources.
pilotSymbols = ones(numberOfPilotResources,T);
selectedAmplitudes = pilotAmplitude(pilotPositions);
[txGrid,pilotGrid] = cbfmt_insert_pilots( ...
    dataGrid,pilotSymbols,pilotPositions,selectedAmplitudes);

% For demonstration, average consecutive observations along time.
% Users can replace this with the averaging arrangement required by
% their receiver and channel model.
receivedGrid = txGrid;
averagedObservations = cbfmt_average(receivedGrid,2,4);

% Plot the pilot-power allocation and an example resource grid.
figure;
stem(1:K,pilotPower,'filled');
grid on;
xlabel('Subcarrier index');
ylabel('Pilot power');
title('Illustrative pilot-power allocation');

figure;
imagesc(abs(pilotGrid)); colorbar;
xlabel('Time index');
ylabel('Subcarrier index');
title('Magnitude of the superimposed pilot grid');

fprintf('Pilot resources: %s\n',mat2str(pilotPositions.'));
fprintf('Averaged observation grid size: %s\n',mat2str(size(averagedObservations)));
