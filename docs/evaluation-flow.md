# Evaluation Flow

## Entry point

평가 실행 entry point는 `evaluation/eval.sh`다.

```bash
cd /root/MLCAD26-Contest-Scripts-Benchmarks/evaluation
source eval.sh <design>
```

예:

```bash
source eval.sh ariane
```

`eval.sh`는 design 이름을 받아 결과 폴더 `<design>_evaluation`을 만들고, OpenROAD flow 실행, log parsing, score 계산을 순서대로 수행한다.

## eval.sh가 설정하는 값

| 환경변수 | 예시 | 의미 |
| --- | --- | --- |
| `TOP_PROJ_DIR` | `/root/MLCAD26-Contest-Scripts-Benchmarks` | repo root |
| `PROJ_DIR` | `${TOP_PROJ_DIR}/evaluation` | evaluation script root |
| `DESIGN_NAME` | `ariane` | 평가할 design |
| `FOLDER_NAME` | `ariane_evaluation` | 결과 폴더 |
| `LOG_FILE` | `ariane_evaluation/evaluation.log` | OpenROAD 로그 |
| `METRICS_CSV` | `ariane_evaluation/metrics.csv` | metric CSV |
| `CONGESTION_REPORT` | `ariane_evaluation/congestion_report.rpt` | congestion report |
| `SCORE_LOG` | `ariane_evaluation/score.txt` | score 출력 |

## OpenROAD Tcl flow

`eval.sh`는 다음 binary를 실행한다.

```bash
/root/MLCAD26-Contest-Scripts-Benchmarks/OpenROAD/build/bin/openroad -exit evaluation.tcl
```

`evaluation.tcl`의 큰 단계는 다음과 같다.

1. 환경변수에서 repo path, design name, output path를 읽는다.
2. `evaluation/<design>/lib_setup.tcl`을 source해 LEF/Liberty/RC 정보를 읽는다.
3. `evaluation/<design>/design_setup.tcl`을 source해 DEF/Verilog/SDC 경로를 읽는다.
4. `validity_check/OpenROAD_utils.tcl`을 source한다.
5. `read_def`, `read_verilog`, `read_sdc`를 수행한다.
6. clock을 ideal network로 설정하고 placement parasitic을 estimate한다.
7. `check_placement -verbose`로 placement legality를 확인한다.
8. `global_route`를 수행한다. 첫 시도가 실패하면 `detailed_placement` 후 재시도한다.
9. global routing 기반 parasitic을 estimate한다.
10. `write_node_and_net_files`로 `node.csv`, `nets.csv`를 출력한다.
11. timing, power, violation, routing overflow, runtime 관련 report를 출력한다.

## 결과 파일 생성자

| 결과 | 생성자 |
| --- | --- |
| `evaluation.log` | OpenROAD stdout을 `tee`로 저장 |
| `node.csv`, `nets.csv` | `evaluation.tcl`에서 `write_node_and_net_files` 호출 |
| `metrics.csv` | `parse_log.py` |
| `score.txt` | `compute_score.py` |
| `congestion_report.rpt` | OpenROAD `global_route`; 상황에 따라 생성되지 않을 수 있음 |

## parse_log.py

`parse_log.py`는 OpenROAD log를 읽고 다음 metric을 CSV로 append한다.

| Metric | 의미 |
| --- | --- |
| `design` | design 이름 |
| `placement_legal` | placement legality flag |
| `total_insts` | instance 수 |
| `wns`, `tns` | timing slack metric |
| `slew_over_sum`, `slew_over_count` | max slew violation 초과량/개수 |
| `cap_over_sum`, `cap_over_count` | max capacitance violation 초과량/개수 |
| `fanout_over_sum`, `fanout_over_count` | max fanout violation 초과량/개수 |
| `leakage_power`, `total_power` | power metric |
| `max_gr_overflow`, `total_gr_overflow` | global routing overflow |
| `legal_fail_summary` | placement legality failure 요약 |
| `tool_runtime`, `flow_runtime` | runtime |

## compute_score.py

`compute_score.py`는 contestant result와 baseline을 비교한다.

```bash
python3 evaluation/compute_score.py \
  --design_name <design_name> \
  --contest_post_dir <path/to/post/result>
```

`eval.sh`에서는 다음처럼 호출된다.

```bash
python3 ${PROJ_DIR}/compute_score.py \
  --design_name ${DESIGN_NAME} \
  --contest_post_dir ${FOLDER_NAME} \
  --metrics ${METRICS_CSV}
```

baseline metric은 `benchmarks/<design>/metrics.csv`에서 읽고, baseline node는 `benchmarks/<design>/node.csv`에서 읽는다.
