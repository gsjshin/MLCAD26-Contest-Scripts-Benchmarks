# Evaluation Performance Comparison

Generated from `evaluation/*_evaluation/metrics.csv` and `evaluation/*_evaluation/evaluation.log`.

Date: 2026-04-13

## Scope

Included complete evaluation results:

| Design | Metrics Source | Log Source |
|---|---|---|
| `aes_cipher_top` | `aes_cipher_top_evaluation/metrics.csv` | `aes_cipher_top_evaluation/evaluation.log` |
| `jpeg_encoder` | `jpeg_encoder_evaluation/metrics.csv` | `jpeg_encoder_evaluation/evaluation.log` |
| `nvdla_p` | `nvdla_p_evaluation/metrics.csv` | `nvdla_p_evaluation/evaluation.log` |
| `ariane` | `ariane_evaluation/metrics.csv` | `ariane_evaluation/evaluation.log` |
| `nvdla_c` | `nvdla_c_evaluation/metrics.csv` | `nvdla_c_evaluation/evaluation.log` |

Incomplete result:

| Folder | Status | Note |
|---|---|---|
| `_evaluation` | Excluded from comparison | `metrics.csv` has no design name and most major metrics are empty. |

## Metric Notes

- Timing: `wns` and `tns` are in `ns`; values closer to `0` are better.
- Power: raw CSV power values are in `pW`; this report also shows converted `W`.
- Dynamic power is derived as `total_power - leakage_power`.
- Runtime: `flow_runtime` is in seconds.
- Placement legality is taken from `evaluation.log`; all included designs report `placement_legal: 1`.
- `Sfinal` from `compute_score.py` is not reported here because the current evaluation output folders do not contain contestant `node.csv`, which is required for displacement scoring.

## Overall Summary

| Design | Placement Legal | Instances | WNS (ns) | TNS (ns) | Slew Over Sum | Slew Over Count | Cap Over Sum | Fanout Over Sum | Max GR Overflow | Total GR Overflow | Total Power (W) | Leakage Power (W) | Dynamic Power (W) | Flow Runtime (s) |
|---|---:|---:|---:|---:|---:|---:|---:|---:|---:|---:|---:|---:|---:|---:|
| `aes_cipher_top` | 1 | 20,029 | -0.0868 | -12.80 | 0.00 | 0 | 0.00 | 0.00 | 0.00 | 0.00 | 0.426000 | 0.000089 | 0.425911 | 7.0 |
| `jpeg_encoder` | 1 | 64,417 | -0.1055 | -60.58 | 0.00 | 0 | 0.00 | 0.00 | 0.00 | 0.00 | 0.288000 | 0.000155 | 0.287845 | 12.0 |
| `nvdla_p` | 1 | 106,906 | -0.3001 | -224.94 | 0.00 | 0 | 0.00 | 0.00 | 0.00 | 0.00 | 0.040000 | 0.000296 | 0.039704 | 21.0 |
| `ariane` | 1 | 210,295 | -1.0535 | -11,736.12 | 98.76 | 1,724 | 0.00 | 0.00 | 0.00 | 0.00 | 0.656000 | 0.017900 | 0.638100 | 63.0 |
| `nvdla_c` | 1 | 312,651 | -0.2168 | -76.81 | 14.80 | 438 | 0.00 | 0.00 | 0.00 | 0.00 | 0.601000 | 0.017300 | 0.583700 | 101.0 |

## Timing Comparison

| Rank by WNS | Design | WNS (ns) |
|---:|---|---:|
| 1 | `aes_cipher_top` | -0.0868 |
| 2 | `jpeg_encoder` | -0.1055 |
| 3 | `nvdla_c` | -0.2168 |
| 4 | `nvdla_p` | -0.3001 |
| 5 | `ariane` | -1.0535 |

| Rank by TNS | Design | TNS (ns) |
|---:|---|---:|
| 1 | `aes_cipher_top` | -12.80 |
| 2 | `jpeg_encoder` | -60.58 |
| 3 | `nvdla_c` | -76.81 |
| 4 | `nvdla_p` | -224.94 |
| 5 | `ariane` | -11,736.12 |

Timing takeaways:

- `aes_cipher_top` has the best timing in both WNS and TNS.
- `jpeg_encoder` is second-best by both WNS and TNS.
- `ariane` has the largest timing degradation, especially in TNS.
- `nvdla_c` has better timing than `nvdla_p` by WNS and TNS, but has more runtime and more slew violations.

## Power Comparison

| Rank by Total Power | Design | Total Power (W) | Leakage Power (W) | Dynamic Power (W) |
|---:|---|---:|---:|---:|
| 1 | `nvdla_p` | 0.040000 | 0.000296 | 0.039704 |
| 2 | `jpeg_encoder` | 0.288000 | 0.000155 | 0.287845 |
| 3 | `aes_cipher_top` | 0.426000 | 0.000089 | 0.425911 |
| 4 | `nvdla_c` | 0.601000 | 0.017300 | 0.583700 |
| 5 | `ariane` | 0.656000 | 0.017900 | 0.638100 |

Power takeaways:

- `nvdla_p` has the lowest total and dynamic power.
- `ariane` has the highest total and dynamic power.
- `nvdla_c` and `ariane` have much higher leakage power than the other three designs.

## Runtime Comparison

| Rank by Flow Runtime | Design | Flow Runtime (s) | Instances |
|---:|---|---:|---:|
| 1 | `aes_cipher_top` | 7.0 | 20,029 |
| 2 | `jpeg_encoder` | 12.0 | 64,417 |
| 3 | `nvdla_p` | 21.0 | 106,906 |
| 4 | `ariane` | 63.0 | 210,295 |
| 5 | `nvdla_c` | 101.0 | 312,651 |

Runtime takeaways:

- Runtime mostly follows design size by instance count.
- `nvdla_c` is the largest design and has the longest runtime.
- `aes_cipher_top` is the smallest and fastest evaluation.

## Constraint And Routing Cleanliness

| Design | Slew Over Sum | Slew Over Count | Cap Over Sum | Cap Over Count | Fanout Over Sum | Fanout Over Count | Max GR Overflow | Total GR Overflow |
|---|---:|---:|---:|---:|---:|---:|---:|---:|
| `aes_cipher_top` | 0.00 | 0 | 0.00 | 0 | 0.00 | 0 | 0.00 | 0.00 |
| `jpeg_encoder` | 0.00 | 0 | 0.00 | 0 | 0.00 | 0 | 0.00 | 0.00 |
| `nvdla_p` | 0.00 | 0 | 0.00 | 0 | 0.00 | 0 | 0.00 | 0.00 |
| `ariane` | 98.76 | 1,724 | 0.00 | 0 | 0.00 | 0 | 0.00 | 0.00 |
| `nvdla_c` | 14.80 | 438 | 0.00 | 0 | 0.00 | 0 | 0.00 | 0.00 |

Cleanliness takeaways:

- All included designs have zero capacitance violations, zero fanout violations, and zero global routing overflow.
- `aes_cipher_top`, `jpeg_encoder`, and `nvdla_p` also have zero slew violations.
- `ariane` has the largest slew violation sum and count.

## Raw Metrics

```csv
design,placement_legal,total_insts,wns,tns,time_unit,slew_over_sum,slew_over_count,cap_over_sum,cap_over_count,cap_unit,fanout_over_sum,fanout_over_count,leakage_power,total_power,power_unit,max_gr_overflow,total_gr_overflow,legal_fail_summary,tool_runtime,flow_runtime
aes_cipher_top,,20029,-0.0868,-12.8,ns,0.0,0,0.0,0,pF,0.0,0,89400000.0,426000000000.0,pw,0.0,0.0,,,7.0
ariane,,210295,-1.0535,-11736.12,ns,98.76000000000188,1724,0.0,0,pF,0.0,0,17900000000.0,656000000000.0,pw,0.0,0.0,,,63.0
jpeg_encoder,,64417,-0.1055,-60.58,ns,0.0,0,0.0,0,pF,0.0,0,155000000.0,288000000000.0,pw,0.0,0.0,,,12.0
nvdla_c,,312651,-0.2168,-76.81,ns,14.799999999999859,438,0.0,0,pF,0.0,0,17300000000.0,601000000000.0,pw,0.0,0.0,,,101.0
nvdla_p,,106906,-0.3001,-224.94,ns,0.0,0,0.0,0,pF,0.0,0,296000000.0,40000000000.0,pw,0.0,0.0,,,21.0
```
