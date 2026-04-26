# Metrics And Score

이 문서는 `parse_log.py`와 `compute_score.py`가 metric과 score를 처리하는 방식을 정리한다.

## metrics.csv 스키마

`parse_log.py`가 생성하는 header:

```text
design,placement_legal,total_insts,wns,tns,time_unit,
slew_over_sum,slew_over_count,
cap_over_sum,cap_over_count,cap_unit,
fanout_over_sum,fanout_over_count,
leakage_power,total_power,power_unit,
max_gr_overflow,total_gr_overflow,
legal_fail_summary,tool_runtime,flow_runtime
```

## 주요 metric 추출 방식

| Metric | 추출 방식 |
| --- | --- |
| `wns`, `tns` | `report_wns`, `report_tns` 출력 line regex |
| `slew_over_sum` | max slew violator table에서 `value - limit` 양수분 합 |
| `cap_over_sum` | max capacitance violator table에서 `value - limit` 양수분 합 |
| `fanout_over_sum` | max fanout violator table에서 `value - limit` 양수분 합 |
| `leakage_power`, `total_power` | `report_power`의 `Total` row |
| `max_gr_overflow` | GCell별 `usage - capacity` overflow의 최대값 |
| `total_gr_overflow` | GCell별 positive overflow 합 |
| `flow_runtime` | `Flow running time` log line |
| `tool_runtime` | `OR RSZ runtime` 또는 `OpenROAD RSZ running time` log line |

power table이 Watts로 출력되고 `report_units`에서 preferred power unit이 잡히면 parser가 `mW/uW/nW/pW` 등으로 변환한다.

## Score 입력

`compute_score.py`는 두 metric row를 비교한다.

| 대상 | 기본 경로 |
| --- | --- |
| contestant metrics | `--metrics` 또는 `<contest_post_dir>/metrics.csv` |
| baseline metrics | `--baseline_metrics` 또는 `/root/MLCAD26-Contest-Scripts-Benchmarks/benchmarks/<design>/metrics.csv` |
| contestant node | `<contest_post_dir>/node.csv` |
| baseline node | `/root/MLCAD26-Contest-Scripts-Benchmarks/benchmarks/<design>/node.csv` |
| equivalent cells | `evaluation/validity_check/asap7_equivalent_cell_list.csv` |

## 정규화 함수

`safe_norm_delta(current, baseline, denom_abs=False)`:

```text
baseline이 0이 아니면 (current - baseline) / baseline
denom_abs=True이면 denominator는 abs(baseline)
baseline이 0이면 current - baseline
```

`norm_improve_lower(current, baseline)`:

```text
baseline이 0이 아니면 (baseline - current) / baseline
baseline이 0이면 baseline - current
```

낮을수록 좋은 power류 metric에 사용된다.

## Score 계산식

```text
base_dyn = base_total_power - base_leakage_power
cur_dyn  = cur_total_power  - cur_leakage_power

tns_norm    = safe_norm_delta(cur_tns, base_tns, denom_abs=True)
dpower_norm = norm_improve_lower(cur_dyn, base_dyn)
lpower_norm = norm_improve_lower(cur_leakage_power, base_leakage_power)
SPPA        = tns_norm + dpower_norm + lpower_norm

slew_norm   = safe_norm_delta(cur_slew_over_sum, base_slew_over_sum)
cap_norm    = safe_norm_delta(cur_cap_over_sum, base_cap_over_sum)
fanout_norm = safe_norm_delta(cur_fanout_over_sum, base_fanout_over_sum)
PERC        = slew_norm + cap_norm + fanout_norm

Rtool = safe_norm_delta(cur_tool_runtime, base_tool_runtime)
Rflow = safe_norm_delta(cur_flow_runtime, base_flow_runtime)
R     = Rtool + Rflow

Davg = average Manhattan movement of matched movable logic cells

Pmax      = max(0, cur_max_gr_overflow)
Ptotal    = max(0, cur_total_gr_overflow)
Poverflow = Pmax + Ptotal

Sfinal = SPPA - PERC - R - Davg - Poverflow
```

## Davg 계산

`Davg`는 baseline `node.csv`와 contestant `node.csv`를 비교한다.

대상 cell 조건:

| 조건 | 설명 |
| --- | --- |
| `Type == "Inst"` | Macro와 IO 제외 |
| master가 equivalent group에 포함 | fixed/physical cell 제외 |
| pre/post 양쪽에 같은 instance 이름 존재 | unmatched cell 제외 |

movement는 `abs(post_x - pre_x) + abs(post_y - pre_y)`다.

## 해석상 주의점

`R`은 `Sfinal = ... - R ...` 구조에 들어간다. current runtime이 baseline보다 작으면 `R`이 음수가 되고, `- R` 때문에 score가 증가한다.

baseline violation sum이 0인데 current violation이 생기면 `safe_norm_delta`는 ratio가 아니라 절대 증가량을 penalty로 쓴다.

global routing overflow threshold는 현재 0이다. overflow가 조금이라도 있으면 그 값이 그대로 penalty에 들어간다.
