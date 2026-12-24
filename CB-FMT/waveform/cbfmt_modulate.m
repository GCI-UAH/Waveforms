% Copyright (c) 2026 Kun Chen-Hu
% Licensed under the EUPL-1.2-or-later.
% Reference: K. Chen-Hu et al., IEEE Transactions on Wireless Communications,
% vol. 20, no. 6, pp. 3366-3380, June 2021, doi: 10.1109/TWC.2021.3049530.

function [x, h, H] = cbfmt_modulate(symbols, cfg)
%CBFMT_MODULATE Generate one cyclic-block FMT waveform block.
%   X = CBFMT_MODULATE(SYMBOLS, CFG) maps an L-by-K matrix of complex
%   symbols to an M-sample CB-FMT block using a cyclically shifted RRC
%   prototype and frequency-shifted subcarrier waveforms.
%
%   Required CFG fields
%     M       Number of output samples per block.
%     L       Number of symbols per subcarrier.
%     K       Number of subcarriers.
%     span    RRC filter span in symbol intervals.
%     beta    RRC roll-off factor.
%
%   Optional CFG field
%     cp      Cyclic-prefix length (default 0).
%
%   SYMBOLS must have size L-by-K. The function intentionally does not
%   implement a channel, noise model, or receiver.

    required = {'M','L','K','span','beta'};
    for k = 1:numel(required)
        if ~isfield(cfg, required{k})
            error('cbfmt_modulate:MissingField', ...
                'Missing cfg.%s.', required{k});
        end
    end

    M = cfg.M;
    L = cfg.L;
    K = cfg.K;
    validateattributes(M, {'numeric'}, {'scalar','integer','even','positive'});
    validateattributes(L, {'numeric'}, {'scalar','integer','positive'});
    validateattributes(K, {'numeric'}, {'scalar','integer','positive'});
    if size(symbols,1) ~= L || size(symbols,2) ~= K
        error('cbfmt_modulate:SymbolSize', ...
            'symbols must be an L-by-K matrix.');
    end
    if mod(M,L) ~= 0
        error('cbfmt_modulate:InvalidBlockSize', ...
            'M must be divisible by L.');
    end

    [h, H] = cbfmt_filter(M, cfg.span, cfg.beta);
    samplesPerSymbol = M / L;
    n = (0:M-1).';
    x = complex(zeros(M,1));

    % Synthesize each subcarrier using cyclic shifts of the prototype.
    for k = 1:K
        carrier = exp(1i*2*pi*(k-1)*n/K);
        subcarrierSignal = complex(zeros(M,1));
        for ell = 1:L
            shift = (ell-1)*samplesPerSymbol;
            pulse = circshift(h, shift);
            subcarrierSignal = subcarrierSignal + pulse*symbols(ell,k);
        end
        x = x + subcarrierSignal .* carrier;
    end

    % Add an optional cyclic prefix.
    cp = 0;
    if isfield(cfg,'cp')
        cp = cfg.cp;
    end
    validateattributes(cp, {'numeric'}, {'scalar','integer','nonnegative','<=',M});
    if cp > 0
        x = [x(end-cp+1:end); x];
    end
end
