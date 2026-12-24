% Copyright (c) 2026 Kun Chen-Hu
% Licensed under the EUPL-1.2-or-later.
% Reference: K. Chen-Hu et al., IEEE Transactions on Wireless Communications,
% vol. 20, no. 6, pp. 3366-3380, June 2021, doi: 10.1109/TWC.2021.3049530.

function [pilotAmplitude, pilotPower, order] = cbfmt_pilot_pouring(filterGain, totalPilotPower)
%CBFMT_PILOT_POURING Compute pilot amplitudes from filter spectral gaps.
%   [A,P,ORDER] = CBFMT_PILOT_POURING(GAIN, PTOT) implements the
%   frequency-dependent pilot-power profile used by the FIW strategy.
%   GAIN contains nonnegative channel-independent filter gains, one per
%   candidate subcarrier/resource. PTOT is the desired total pilot power.
%
%   The power profile is proportional to max(GAIN)-GAIN, assigning more
%   pilot power to resources with lower filter gain. The returned ORDER
%   sorts resources from lowest to highest filter gain.
%
%   This function does not estimate a channel or model data interference.

    validateattributes(filterGain, {'numeric'}, {'vector','real','finite','nonnegative'});
    validateattributes(totalPilotPower, {'numeric'}, {'scalar','real','finite','nonnegative'});
    gain = filterGain(:);
    gapPower = max(gain) - gain;
    if sum(gapPower) <= eps
        error('cbfmt_pilot_pouring:NoSpectralGaps', ...
            'The supplied filter gains do not contain usable spectral gaps.');
    end
    pilotPower = totalPilotPower * gapPower / sum(gapPower);
    pilotAmplitude = sqrt(pilotPower);
    [~, order] = sort(gain, 'ascend');
end
