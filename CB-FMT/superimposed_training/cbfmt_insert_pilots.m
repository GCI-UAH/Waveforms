% Copyright (c) 2026 Kun Chen-Hu
% Licensed under the EUPL-1.2-or-later.
% Reference: K. Chen-Hu et al., IEEE Transactions on Wireless Communications,
% vol. 20, no. 6, pp. 3366-3380, June 2021, doi: 10.1109/TWC.2021.3049530.

function [txGrid, pilotGrid] = cbfmt_insert_pilots(dataGrid, pilotSymbols, positions, amplitudes)
%CBFMT_INSERT_PILOTS Superimpose pilot symbols on a data resource grid.
%   TX = CBFMT_INSERT_PILOTS(DATA, PILOTS, POSITIONS, AMPLITUDES)
%   adds pilot symbols to DATA at the selected row indices POSITIONS.
%   DATA is arranged as subcarriers-by-time. PILOTS may be scalar or have
%   size numel(POSITIONS)-by-numberOfTimeSlots. AMPLITUDES may be scalar
%   or a vector with one value per selected position.
%
%   The function only performs pilot placement and superposition. It does
%   not apply a channel, noise, or channel estimator.

    validateattributes(dataGrid, {'numeric'}, {'2d','nonempty'});
    K = size(dataGrid,1);
    T = size(dataGrid,2);
    positions = positions(:);
    if isempty(positions) || any(positions < 1) || any(positions > K) || ...
            any(positions ~= round(positions)) || numel(unique(positions)) ~= numel(positions)
        error('cbfmt_insert_pilots:InvalidPositions', ...
            'positions must contain unique valid row indices of dataGrid.');
    end

    nPos = numel(positions);
    if isscalar(amplitudes)
        amplitudes = repmat(amplitudes,nPos,1);
    else
        amplitudes = amplitudes(:);
    end
    if numel(amplitudes) ~= nPos
        error('cbfmt_insert_pilots:AmplitudeSize', ...
            'amplitudes must be scalar or have one value per position.');
    end

    if isscalar(pilotSymbols)
        pilotSymbols = repmat(pilotSymbols,nPos,T);
    elseif isvector(pilotSymbols) && numel(pilotSymbols) == nPos
        pilotSymbols = repmat(pilotSymbols(:),1,T);
    elseif ~isequal(size(pilotSymbols),[nPos,T])
        error('cbfmt_insert_pilots:PilotSize', ...
            'pilotSymbols must be scalar, a vector per position, or nPos-by-T.');
    end

    pilotGrid = complex(zeros(size(dataGrid)));
    pilotGrid(positions,:) = pilotSymbols .* amplitudes;
    txGrid = dataGrid + pilotGrid;
end
