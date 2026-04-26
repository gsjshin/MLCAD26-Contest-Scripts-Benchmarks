# Root Scripts

이 문서는 `evaluation/` 최상위 파일들의 역할과 호출 관계를 정리한다.

## 파일 목록

| 파일 | 라인 수 | 역할 |
| --- | ---: | --- |
| `eval.sh` | 22 | 전체 평가 flow 실행 |
| `evaluation.tcl` | 160 | contestant 결과 평가 |
| `evaluation_baseline.tcl` | 196 | baseline metric 재현 |
| `parse_log.py` | 437 | OpenROAD log parsing |
| `compute_score.py` | 271 | final score 계산 |
| `README.md` | - | 공식 사용법 |

## eval.sh

`eval.sh`는 사용자가 직접 호출하는 entry point다.

```bash
source eval.sh <design>
```

설정하는 주요 환경변수:

| 변수 | 값 |
| --- | --- |
| `TOP_PROJ_DIR` | `/root/MLCAD26-Contest-Scripts-Benchmarks` |
| `PROJ_DIR` | `${TOP_PROJ_DIR}/evaluation` |
| `DESIGN_NAME` | 첫 번째 인자 |
| `FOLDER_NAME` | `${DESIGN_NAME}_evaluation` |
| `LOG_FILE` | `${FOLDER_NAME}/evaluation.log` |
| `METRICS_CSV` | `${FOLDER_NAME}/metrics.csv` |
| `CONGESTION_REPORT` | `${FOLDER_NAME}/congestion_report.rpt` |
| `SCORE_LOG` | `${FOLDER_NAME}/score.txt` |

실행 순서:

1. 결과 폴더 생성
2. OpenROAD로 `evaluation.tcl` 실행하고 로그 저장
3. `parse_log.py`로 `evaluation.log`를 `metrics.csv`로 변환
4. `compute_score.py`로 score를 계산하고 `score.txt` 저장

## evaluation.tcl

contestant-optimized design 평가용 OpenROAD Tcl flow다.

주요 단계:

1. 환경변수와 design 이름 로딩
2. `${design_name}/lib_setup.tcl` source
3. `${design_name}/design_setup.tcl` source
4. `validity_check/OpenROAD_utils.tcl` source
5. DEF, Verilog, SDC 로딩
6. placement parasitic estimation
7. placement legality check
8. global route
9. global-route 기반 parasitic estimation
10. `node.csv`, `nets.csv` export
11. timing, power, congestion, violation report 출력

`evaluation.tcl`은 `write_node_and_net_files "${folder}/node.csv" "${folder}/nets.csv"`를 호출한다. 이 때문에 score 계산과 validity check에 필요한 CSV가 평가 실행 중 자동 생성된다.

## evaluation_baseline.tcl

baseline metric 재현용 flow다. contestant flow와 다르게 OpenROAD resizer를 수행한다.

추가 단계:

| 단계 | 설명 |
| --- | --- |
| `repair_design` | design repair |
| `repair_timing -setup -verbose` | setup timing repair |
| `write_def` | baseline DEF 저장 |
| `write_verilog` | baseline Verilog 저장 |

baseline flow는 OpenROAD RSZ runtime과 전체 flow runtime을 모두 출력한다. `parse_log.py`는 이 runtime 문구를 인식해 `tool_runtime`, `flow_runtime`으로 저장한다.

## parse_log.py

`evaluation.log`에서 score 계산에 필요한 값을 추출한다.

주요 추출 대상:

| CSV 필드 | 출처 |
| --- | --- |
| `design` | `design:` log line 또는 `DESIGN_NAME` env |
| `total_insts` | `total_insts:` |
| `wns`, `tns` | `report_wns`, `report_tns` |
| `slew_over_sum/count` | `report_check_types -max_slew -violators` |
| `cap_over_sum/count` | `report_check_types -max_capacitance -violators` |
| `fanout_over_sum/count` | `report_check_types -max_fanout -violators` |
| `leakage_power`, `total_power` | `report_power` |
| `max_gr_overflow`, `total_gr_overflow` | printed GCell capacity/usage scan |
| `tool_runtime`, `flow_runtime` | OpenROAD RSZ/flow runtime log line |

CSV는 append 방식이다. 같은 `metrics.csv`에 여러 번 평가하면 여러 row가 누적되고, `compute_score.py`는 design 이름이 맞는 row 중 마지막 row를 사용한다.

## compute_score.py

baseline과 contestant metric을 비교해 score breakdown을 출력한다.

입력:

| 인자 | 의미 |
| --- | --- |
| `--design_name` | 평가 design 이름 |
| `--contest_post_dir` | contestant 결과 폴더. `node.csv`가 있어야 한다. |
| `--metrics` | contestant `metrics.csv` override |
| `--baseline_metrics` | baseline `metrics.csv` override |
| `--equiv_cells` | equivalent cell list CSV |

baseline 기본 경로는 `REPO_ROOT / benchmarks / <design>`이다. 여기서 `REPO_ROOT`는 `compute_score.py` 기준 parent, 즉 `/root/MLCAD26-Contest-Scripts-Benchmarks`다.

`compute_score.py`는 `validity_check.def_validity_check`의 CSV loader와 movement 계산 함수를 import한다. 따라서 scoring과 validity checker가 `node.csv` 형식을 공유한다.
