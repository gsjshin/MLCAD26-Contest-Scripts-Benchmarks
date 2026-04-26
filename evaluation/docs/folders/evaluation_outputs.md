# Evaluation Output Folders

`*_evaluation/` 폴더는 `eval.sh <design>` 실행으로 생성되는 결과 디렉터리다. 폴더명은 `${DESIGN_NAME}_evaluation` 규칙을 따른다.

## 공통 산출물

| 파일 | 생성자 | 설명 |
| --- | --- | --- |
| `evaluation.log` | OpenROAD `evaluation.tcl` | 모든 report와 flow log |
| `metrics.csv` | `parse_log.py` | score 입력 metric |
| `node.csv` | `OpenROAD_utils.tcl` | instance/IO 위치 |
| `nets.csv` | `OpenROAD_utils.tcl` | signal net connectivity |
| `score.txt` | `compute_score.py` | score breakdown |
| `congestion_report.rpt` | OpenROAD global route | congestion report. 문제가 없으면 없을 수 있음 |

## 현재 폴더 상태

| 폴더 | 현재 확인된 파일 | 비고 |
| --- | --- | --- |
| `aes_cipher_top_evaluation/` | `evaluation.log`, `metrics.csv`, `node.csv`, `nets.csv`, `score.txt` | score 계산 완료 |
| `ariane_evaluation/` | `evaluation.log`, `metrics.csv`, `node.csv`, `nets.csv`, `score.txt` | score 계산 완료 |
| `jpeg_encoder_evaluation/` | `evaluation.log`, `metrics.csv` | `node.csv`/`nets.csv`/`score.txt` 없음 |
| `nvdla_c_evaluation/` | `evaluation.log`, `metrics.csv` | `node.csv`/`nets.csv`/`score.txt` 없음 |
| `nvdla_p_evaluation/` | `evaluation.log`, `metrics.csv` | `node.csv`/`nets.csv`/`score.txt` 없음 |

## metrics.csv 누적 방식

`parse_log.py`는 CSV를 overwrite하지 않고 append한다. 같은 design을 여러 번 평가하면 같은 파일에 여러 row가 쌓인다.

`compute_score.py`는 `design` 컬럼이 `--design_name`과 일치하는 row 중 마지막 row를 사용한다. 일치하는 row가 없으면 마지막 row를 사용하고 경고를 출력한다.

## score.txt 읽는 법

`score.txt`는 크게 두 부분이다.

| 섹션 | 설명 |
| --- | --- |
| `INPUT PATHS` | contestant metrics, baseline metrics, post_opt 경로 |
| `SCORE BREAKDOWN` | normalized term과 최종 `Sfinal` |

`Sfinal`이 양수면 baseline 대비 개선, 0이면 break-even, 음수면 penalty가 개선보다 크다는 의미다.

## 현재 score 요약

현재 확인된 `score.txt` 기준:

| Design | `Sfinal` | 해석 |
| --- | ---: | --- |
| `aes_cipher_top` | `1.0565881934507988` | baseline 대비 score 양수 |
| `ariane` | `-0.5144346005982794` | penalty가 개선보다 큼 |

다른 세 design은 현재 결과 폴더에 `score.txt`가 없어 score 요약을 확인할 수 없다.
