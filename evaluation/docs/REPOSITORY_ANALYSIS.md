# Evaluation Repository Analysis

이 문서는 `evaluation/` 디렉터리의 실행 구조, 폴더별 역할, 파일 간 연결 관계를 정리한 메인 분석 문서다. 각 폴더 상세 문서는 `docs/folders/` 아래에 분리되어 있다.

## 문서 맵

| 문서 | 내용 |
| --- | --- |
| [root-scripts.md](folders/root-scripts.md) | 최상위 실행 스크립트와 Python/Tcl 평가 로직 |
| [aes_cipher_top.md](folders/aes_cipher_top.md) | `aes_cipher_top/` 입력 설정 폴더 |
| [ariane.md](folders/ariane.md) | `ariane/` 입력 설정 폴더 |
| [jpeg_encoder.md](folders/jpeg_encoder.md) | `jpeg_encoder/` 입력 설정 폴더 |
| [nvdla_c.md](folders/nvdla_c.md) | `nvdla_c/` 입력 설정 폴더 |
| [nvdla_p.md](folders/nvdla_p.md) | `nvdla_p/` 입력 설정 폴더 |
| [validity_check.md](folders/validity_check.md) | DEF/netlist 유효성 검증 도구 |
| [evaluation_outputs.md](folders/evaluation_outputs.md) | `*_evaluation/` 결과 폴더 공통 구조와 요약 |
| [aes_cipher_top_evaluation.md](folders/aes_cipher_top_evaluation.md) | `aes_cipher_top_evaluation/` 결과 폴더 |
| [ariane_evaluation.md](folders/ariane_evaluation.md) | `ariane_evaluation/` 결과 폴더 |
| [jpeg_encoder_evaluation.md](folders/jpeg_encoder_evaluation.md) | `jpeg_encoder_evaluation/` 결과 폴더 |
| [nvdla_c_evaluation.md](folders/nvdla_c_evaluation.md) | `nvdla_c_evaluation/` 결과 폴더 |
| [nvdla_p_evaluation.md](folders/nvdla_p_evaluation.md) | `nvdla_p_evaluation/` 결과 폴더 |
| [metrics-and-score.md](folders/metrics-and-score.md) | metric 추출 및 score 계산 방식 |

## 전체 역할

이 디렉터리는 MLCAD 2026 contest용 post-optimization design 평가 흐름을 담고 있다. 참가자가 설계별 `design_setup.tcl`에서 DEF와 Verilog netlist 경로를 자신의 최적화 결과로 바꾼 뒤 `eval.sh <design>`을 실행하면 OpenROAD 기반 평가, 로그 파싱, score 계산이 순서대로 수행된다.

평가 대상 design은 다음 5개다.

| Design | 설정 폴더 | 결과 폴더 |
| --- | --- | --- |
| `aes_cipher_top` | `aes_cipher_top/` | `aes_cipher_top_evaluation/` |
| `ariane` | `ariane/` | `ariane_evaluation/` |
| `jpeg_encoder` | `jpeg_encoder/` | `jpeg_encoder_evaluation/` |
| `nvdla_c` | `nvdla_c/` | `nvdla_c_evaluation/` |
| `nvdla_p` | `nvdla_p/` | `nvdla_p_evaluation/` |

## 핵심 실행 흐름

```text
사용자
  |
  | source eval.sh <design>
  v
eval.sh
  |
  | 환경변수 설정:
  | TOP_PROJ_DIR, PROJ_DIR, DESIGN_NAME, FOLDER_NAME,
  | LOG_FILE, METRICS_CSV, CONGESTION_REPORT, SCORE_LOG
  v
OpenROAD -exit evaluation.tcl
  |
  | source <design>/lib_setup.tcl
  | source <design>/design_setup.tcl
  | source validity_check/OpenROAD_utils.tcl
  | read_def / read_verilog / read_sdc
  | placement check, global route, parasitic estimation
  | report_tns, report_wns, report_power, violation reports
  | write_node_and_net_files
  v
<design>_evaluation/evaluation.log
<design>_evaluation/node.csv
<design>_evaluation/nets.csv
  |
  | python3 parse_log.py evaluation.log --csv metrics.csv
  v
<design>_evaluation/metrics.csv
  |
  | python3 compute_score.py --design_name <design>
  |                          --contest_post_dir <design>_evaluation
  |                          --metrics <design>_evaluation/metrics.csv
  v
<design>_evaluation/score.txt
```

## 연결 관계 요약

`eval.sh`가 전체 orchestration을 담당한다. design 이름 하나를 인자로 받아 결과 폴더명을 `<design>_evaluation`으로 만들고, OpenROAD 로그와 CSV, score 파일 경로를 환경변수로 넘긴다.

`evaluation.tcl`은 실제 OpenROAD flow다. 설계별 `lib_setup.tcl`에서 ASAP7 LEF/Liberty/RC 설정을 읽고, `design_setup.tcl`에서 DEF/Verilog/SDC 입력 파일을 읽는다. 이후 배치 legality 확인, global routing, parasitic estimation, timing/power/congestion/violation report를 생성한다. 마지막에 `validity_check/OpenROAD_utils.tcl`의 `write_node_and_net_files`를 호출해 `node.csv`와 `nets.csv`를 결과 폴더에 저장한다.

`parse_log.py`는 `evaluation.log`의 텍스트 report를 구조화해 `metrics.csv`에 append한다. WNS/TNS, violation overage, power, global routing overflow, runtime 등을 추출한다.

`compute_score.py`는 참가자 metric과 baseline metric을 비교한다. baseline은 `../benchmarks/<design>/metrics.csv`와 `../benchmarks/<design>/node.csv`를 사용한다. displacement penalty는 baseline node와 결과 폴더 node를 비교해 계산한다.

`validity_check/def_validity_check.py`는 별도 유효성 검사 도구다. pre/post의 `node.csv`, `nets.csv`를 비교해 physical cell, macro, IO 위치 제약을 확인하고 logic cell movement 통계도 출력한다. `compute_score.py`는 여기서 `load_nodes`, `load_equiv_cells`, `calculate_logic_cell_movement` 함수를 재사용한다.

## 최상위 파일 역할

| 파일 | 역할 |
| --- | --- |
| `README.md` | 공식 사용법과 scoring 개요 |
| `eval.sh` | 평가 실행 entry point |
| `evaluation.tcl` | contestant 결과 평가용 OpenROAD Tcl flow |
| `evaluation_baseline.tcl` | OpenROAD `repair_design`, `repair_timing` 기반 baseline 재현 flow |
| `parse_log.py` | OpenROAD log에서 metric 추출 |
| `compute_score.py` | baseline 대비 final score 계산 |
| `EVALUATION_COMPARISON.md` | 현재 작업트리에 있는 비교 문서. 신규 분석 문서는 이 파일을 변경하지 않았다. |

## 입력과 출력

입력은 설계별 `design_setup.tcl`이 지정하는 DEF, Verilog netlist, SDC와 `lib_setup.tcl`이 지정하는 ASAP7 technology/library 파일이다. 기본 경로는 `../benchmarks/<design>/` 아래 원본 benchmark를 가리키며, 참가자 결과를 평가하려면 `def_file`과 `verilog_netlist`를 최적화 산출물 경로로 수정해야 한다.

출력은 `<design>_evaluation/`에 생성된다.

| 산출물 | 생성자 | 용도 |
| --- | --- | --- |
| `evaluation.log` | `evaluation.tcl` 실행 stdout | metric 원천 로그 |
| `metrics.csv` | `parse_log.py` | score 계산 입력 |
| `node.csv` | `OpenROAD_utils.tcl` | validity/displacement 계산 |
| `nets.csv` | `OpenROAD_utils.tcl` | validity path 검증용 connectivity |
| `score.txt` | `compute_score.py` | score breakdown |
| `congestion_report.rpt` | OpenROAD global route | global route error/congestion 상황에서 생성 가능 |

## 평가 metric과 score

최종 score는 다음 구조다.

```text
Sfinal = SPPA - PERC - R - Davg - Poverflow
```

| 항목 | 의미 |
| --- | --- |
| `SPPA` | TNS, dynamic power, leakage power 개선 보상 |
| `PERC` | max slew, max capacitance, max fanout 위반 penalty |
| `R` | tool/runtime penalty |
| `Davg` | baseline 대비 logic cell 평균 이동량 penalty |
| `Poverflow` | global routing overflow penalty |

자세한 계산식은 [metrics-and-score.md](folders/metrics-and-score.md)에 정리되어 있다.

## 주의할 점

현재 `parse_log.py`는 `placement_legal` 값을 `Placement is legal` 문구만으로는 1로 확정하지 않는다. `evaluation.tcl`은 placement가 합법이면 `Placement is legal`을 출력하지만, parser는 `Placement legalized.` 또는 `Placement is legal; skip legalization.`을 주로 인식한다. 그래서 현재 결과 CSV의 `placement_legal` 열이 비어 있을 수 있다.

`compute_score.py`의 `contest_post_dir`는 상대 경로로 들어오면 존재 여부 확인은 현재 working directory 기준, 내부 `contest_input_dir` resolve는 `REPO_ROOT` 기준으로 처리된다. `eval.sh`처럼 `evaluation/`에서 실행하는 사용법에서는 `<design>_evaluation`이 정상 동작한다.

`evaluation.tcl`은 global route 첫 시도 실패 시 `detailed_placement` 후 재시도한다. 그러나 첫 placement legality check가 실패하면 즉시 `exit 1`이므로, 불법 배치를 자동으로 고쳐 평가하는 baseline flow와 contestant flow의 동작이 다르다.

## 빠른 사용 예

```bash
cd /root/MLCAD26-Contest-Scripts-Benchmarks/evaluation
source eval.sh ariane
```

결과 확인:

```bash
cat ariane_evaluation/metrics.csv
cat ariane_evaluation/score.txt
```

유효성 검사:

```bash
cd /root/MLCAD26-Contest-Scripts-Benchmarks/evaluation/validity_check
python3 def_validity_check.py \
  --pre_opt ../../benchmarks/ariane \
  --post_opt ../ariane_evaluation \
  --equiv_cells asap7_equivalent_cell_list.csv
```
