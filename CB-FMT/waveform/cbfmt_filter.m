% Copyright (c) 2026 Kun Chen-Hu
% Licensed under the EUPL-1.2-or-later.
% Reference: K. Chen-Hu et al., IEEE Transactions on Wireless Communications,
% vol. 20, no. 6, pp. 3366-3380, June 2021, doi: 10.1109/TWC.2021.3049530.

function [h, H] = cbfmt_filter(M, span, beta)
%CBFMT_FILTER Generate a unit-energy root-raised-cosine prototype filter.
%   [H, HF] = CBFMT_FILTER(M, SPAN, BETA) returns an M-sample RRC
%   prototype and its M-point FFT. M/SPAN must be an integer.
%
%   Inputs
%     M     Number of samples in one CB-FMT block (even integer).
%     span  Filter span in symbol intervals (positive integer).
%     beta  RRC roll-off factor in [0,1].
%
%   The implementation is self-contained and does not require rcosdesign.

    validateattributes(M, {'numeric'}, {'scalar','integer','even','positive'});
    validateattributes(span, {'numeric'}, {'scalar','integer','positive'});
    validateattributes(beta, {'numeric'}, {'scalar','>=',0,'<=',1});
    if mod(M, span) ~= 0
        error('cbfmt_filter:InvalidSampling', ...
            'M must be divisible by span so that samples per symbol is integer.');
    end

    sps = M / span;
    t = (-M/2:M/2-1).' / sps;
    h = zeros(size(t));

    for n = 1:numel(t)
        tn = t(n);
        if abs(tn) < 1e-12
            h(n) = 1 + beta * (4/pi - 1);
        elseif beta > 0 && abs(abs(4*beta*tn) - 1) < 1e-10
            h(n) = (beta/sqrt(2)) * ...
                ((1 + 2/pi)*sin(pi/(4*beta)) + ...
                 (1 - 2/pi)*cos(pi/(4*beta)));
        else
            numerator = sin(pi*tn*(1-beta)) + ...
                4*beta*tn*cos(pi*tn*(1+beta));
            denominator = pi*tn*(1-(4*beta*tn)^2);
            h(n) = numerator / denominator;
        end
    end

    % Normalize the prototype to unit energy.
    h = h / sqrt(sum(abs(h).^2));
    H = fft(h, M);
end
