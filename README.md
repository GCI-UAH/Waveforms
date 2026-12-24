# Waveforms — CB-FMT

MATLAB reference implementation for generating clean Cyclic Block Filtered Multitone (CB-FMT) waveforms and for experimenting with superimposed-training operations.

## Contents

- `CB-FMT/waveform/` contains the prototype-filter generator and a basic CB-FMT modulator.
- `CB-FMT/superimposed_training/` contains generic functions for pilot-power allocation, pilot superposition, and observation averaging.
- `CB-FMT/examples/` contains standalone examples for both blocks.

The two blocks are intentionally separated. The waveform generator can be used independently. The superimposed-training utilities do not impose a channel model, noise model, channel estimator, interpolation method, or equalizer. Users can connect these functions to their own simulation framework.

## Requirements

- MATLAB (R2016b or later recommended).
- No Communications Toolbox is required by the functions in this repository.

## Quick start

Add the relevant folders to the MATLAB path and run the examples from the repository root:

```matlab
addpath(genpath('CB-FMT'));
run('CB-FMT/examples/example_cbfmt_waveform.m');
run('CB-FMT/examples/example_superimposed_training.m');
```

## 1. CB-FMT waveform generation

The first block generates a single CB-FMT block from an `L`-by-`K` matrix of complex data symbols. The filter is a unit-energy root-raised-cosine (RRC) prototype. The modulator applies cyclic shifts of the prototype and frequency shifts for the subcarriers.

```matlab
cfg.M = 256;
cfg.L = 32;
cfg.K = 8;
cfg.span = 8;
cfg.beta = 0.1;
cfg.cp = 0;

[txSignal, h, H] = cbfmt_modulate(dataSymbols, cfg);
```

`dataSymbols` must have dimensions `cfg.L`-by-`cfg.K`. The optional `cfg.cp` field specifies the cyclic-prefix length. This implementation is a basic waveform-generation building block; it does not claim to reproduce every configuration or receiver option from the published study.

## 2. Superimposed-training utilities

The second block provides three independent operations:

1. `cbfmt_pilot_pouring` computes a pilot-power profile from supplied filter gains. More power is assigned to resources with lower gain, following the frequency-dependent allocation principle used in the paper.
2. `cbfmt_insert_pilots` adds known pilot symbols to selected rows of a data resource grid.
3. `cbfmt_average` performs arithmetic or weighted averaging of observations along a selected dimension.

These functions do not estimate the channel. In particular, `cbfmt_average` returns averaged observations and does not divide by pilot symbols or apply a channel model. The user is responsible for mapping the filter response to the resource grid, selecting the averaging arrangement, and implementing any channel estimation, interpolation, equalization, or performance evaluation.

The gain vector in `example_superimposed_training.m` is illustrative. Replace it with the filter gains and resource mapping appropriate to the chosen CB-FMT configuration.

## Reference

If you use this code in academic work, please cite the following publication:

K. Chen-Hu, M. J. F. G. García, A. M. Tonello, and A. G. Armada, “Pilot Pouring in Superimposed Training for Channel Estimation in CB-FMT,” *IEEE Transactions on Wireless Communications*, vol. 20, no. 6, pp. 3366–3380, June 2021, doi: [10.1109/TWC.2021.3049530](https://doi.org/10.1109/TWC.2021.3049530).

BibTeX:

```bibtex
@article{ChenHu2021PilotPouring,
  author  = {Chen-Hu, Kun and Garc{\'{i}}a, M. J. F. G. and Tonello, A. M. and Garc{\'{i}}a Armada, A.},
  title   = {Pilot Pouring in Superimposed Training for Channel Estimation in {CB-FMT}},
  journal = {IEEE Transactions on Wireless Communications},
  volume  = {20},
  number  = {6},
  pages   = {3366--3380},
  month   = jun,
  year    = {2021},
  doi     = {10.1109/TWC.2021.3049530}
}
```

## License

This project is distributed under the European Union Public Licence, version 1.2 (`EUPL-1.2`). See [LICENSE](LICENSE) and the [official EUPL text](https://interoperable-europe.ec.europa.eu/collection/eupl/eupl-text-eupl-12).
