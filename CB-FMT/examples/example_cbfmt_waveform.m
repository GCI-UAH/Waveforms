% Copyright (c) 2026 Kun Chen-Hu
% Licensed under the EUPL-1.2-or-later.
% Reference: K. Chen-Hu et al., IEEE Transactions on Wireless Communications,
% vol. 20, no. 6, pp. 3366-3380, June 2021, doi: 10.1109/TWC.2021.3049530.

%% Example 1: Generate a clean CB-FMT waveform
% This example generates a waveform without a channel or noise model.

clear; clc; close all;

% Define CB-FMT parameters.
cfg.M = 256;       % Samples per CB-FMT block
cfg.L = 32;        % Symbols per subcarrier
cfg.K = 8;         % Number of subcarriers
cfg.span = 8;      % RRC filter span in symbol intervals
cfg.beta = 0.1;    % RRC roll-off factor
cfg.cp = 0;        % Cyclic-prefix length; set to a positive value if needed

% Generate a QPSK symbol grid with unit average energy.
constellation = [1+1i, 1-1i, -1+1i, -1-1i] / sqrt(2);
symbolIndices = randi(numel(constellation),cfg.L,cfg.K);
dataSymbols = constellation(symbolIndices);

% Generate the CB-FMT waveform.
[txSignal, prototypeFilter, filterSpectrum] = cbfmt_modulate(dataSymbols,cfg);

% Display the prototype-filter frequency response and transmitted signal.
figure;
plot(0:cfg.M-1,20*log10(abs(fftshift(filterSpectrum))+eps));
grid on;
xlabel('Frequency-bin index');
ylabel('Magnitude (dB)');
title('CB-FMT prototype-filter frequency response');

figure;
plot(real(txSignal)); hold on;
plot(imag(txSignal));
grid on;
xlabel('Sample index');
ylabel('Amplitude');
legend('In-phase','Quadrature');
title('Generated CB-FMT waveform');

fprintf('Generated %d complex samples.\n',numel(txSignal));
