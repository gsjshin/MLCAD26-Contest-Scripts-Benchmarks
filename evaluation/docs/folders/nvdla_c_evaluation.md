# nvdla_c_evaluation Folder

`nvdla_c_evaluation/`는 `eval.sh nvdla_c` 실행 결과가 저장되는 폴더다.

## 역할

이 폴더는 `nvdla_c` 평가의 raw log, parsed metrics, connectivity/location export, score breakdown을 담는다. 생성 규칙은 `${DESIGN_NAME}_evaluation`이다.

## 현재 파일 상태

현재 확인된 파일은 `evaluation.log`, `metrics.csv`이다.

| 파일 | 의미 |
| --- | --- |
| `evaluation.log` | OpenROAD `evaluation.tcl` 실행 로그 |
| `metrics.csv` | `parse_log.py`가 추출한 metric row |
| `node.csv` | instance/IO 위치 export. 존재할 때 score displacement 계산에 사용 |
| `nets.csv` | signal connectivity export. 존재할 때 validity path 분석에 사용 |
| `score.txt` | `compute_score.py` score breakdown |

## 현재 metric/score 상태

현재 `metrics.csv`에는 `nvdla_c` row가 1개 있다.

`score.txt`가 없다.

`node.csv`가 없어 `compute_score.py`의 displacement 계산을 진행할 수 없는 상태다.

## 연결 관계

```text
nvdla_c/design_setup.tcl + nvdla_c/lib_setup.tcl
  -> evaluation.tcl
  -> nvdla_c_evaluation/evaluation.log
  -> parse_log.py
  -> nvdla_c_evaluation/metrics.csv
  -> compute_score.py
  -> nvdla_c_evaluation/score.txt
```
