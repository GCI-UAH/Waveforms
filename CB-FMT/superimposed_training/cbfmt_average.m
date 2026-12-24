% Copyright (c) 2026 Kun Chen-Hu
% Licensed under the EUPL-1.2-or-later.
% Reference: K. Chen-Hu et al., IEEE Transactions on Wireless Communications,
% vol. 20, no. 6, pp. 3366-3380, June 2021, doi: 10.1109/TWC.2021.3049530.

function averaged = cbfmt_average(observations, averagingDimension, windowLength, weights)
%CBFMT_AVERAGE Average pilot/data-superimposed observations.
%   Y = CBFMT_AVERAGE(X,DIM,N) computes non-overlapping arithmetic
%   averages of N consecutive samples along dimension DIM. The selected
%   dimension must be divisible by N.
%
%   Y = CBFMT_AVERAGE(X,DIM,N,W) applies a weighted average, where W is a
%   vector of N finite weights. The weights are normalized internally.
%
%   This is a generic observation-processing utility. It does not divide
%   by pilots and therefore does not return a channel estimate.

    validateattributes(observations, {'numeric'}, {'nonempty'});
    validateattributes(averagingDimension, {'numeric'}, ...
        {'scalar','integer','positive','<=',ndims(observations)});
    validateattributes(windowLength, {'numeric'}, {'scalar','integer','positive'});

    nSamples = size(observations,averagingDimension);
    if mod(nSamples,windowLength) ~= 0
        error('cbfmt_average:InvalidWindow', ...
            'The selected dimension must be divisible by windowLength.');
    end

    if nargin < 4 || isempty(weights)
        weights = ones(windowLength,1);
    else
        validateattributes(weights, {'numeric'}, {'vector','real','finite','numel',windowLength});
        weights = weights(:);
    end
    if abs(sum(weights)) < eps
        error('cbfmt_average:ZeroWeightSum','The sum of weights must be nonzero.');
    end
    weights = weights / sum(weights);

    % Move the averaging dimension to the first dimension. The remaining
    % dimensions retain their original order.
    nDimensions = max(ndims(observations), averagingDimension);
    permutation = [averagingDimension, ...
        1:averagingDimension-1, averagingDimension+1:nDimensions];
    x = permute(observations, permutation);

    % Keep the dimensions explicitly separated before averaging. In
    % particular, avoid ipermute on an array with an extra singleton
    % dimension, which can occur because MATLAB suppresses trailing
    % singleton dimensions when evaluating ndims.
    permutedSize = size(x);
    otherSize = permutedSize(2:end);
    nGroups = nSamples / windowLength;
    x = reshape(x, [windowLength, nGroups, prod(otherSize)]);

    % Compute the weighted average within each non-overlapping group.
    averaged = sum(x .* reshape(weights, [], 1, 1), 1);
    averaged = reshape(averaged, [nGroups, otherSize]);

    % Restore the original dimension order, replacing the averaged
    % dimension by the number of averaging groups.
    averaged = ipermute(averaged, permutation);
end
