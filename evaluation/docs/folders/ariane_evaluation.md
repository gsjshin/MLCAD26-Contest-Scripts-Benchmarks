# ariane_evaluation Folder

`ariane_evaluation/`는 `eval.sh ariane` 실행 결과가 저장되는 폴더다.

## 역할

이 폴더는 `ariane` 평가의 raw log, parsed metrics, connectivity/location export, score breakdown을 담는다. 생성 규칙은 `${DESIGN_NAME}_evaluation`이다.

## 현재 파일 상태

현재 확인된 파일은 `evaluation.log`, `metrics.csv`, `node.csv`, `nets.csv`, `score.txt`이다.

| 파일 | 의미 |
| --- | --- |
| `evaluation.log` | OpenROAD `evaluation.tcl` 실행 로그 |
| `metrics.csv` | `parse_log.py`가 추출한 metric row |
| `node.csv` | instance/IO 위치 export. 존재할 때 score displacement 계산에 사용 |
| `nets.csv` | signal connectivity export. 존재할 때 validity path 분석에 사용 |
| `score.txt` | `compute_score.py` score breakdown |

## 현재 metric/score 상태

현재 `metrics.csv`에는 같은 `ariane` row가 2개 누적되어 있다.

`Sfinal = -0.5144346005982794`로 확인된다.

score는 음수이며, 현재 breakdown 기준 slew penalty와 TNS 악화가 주요 부담이다.

## 연결 관계

```text
ariane/design_setup.tcl + ariane/lib_setup.tcl
  -> evaluation.tcl
  -> ariane_evaluation/evaluation.log
  -> parse_log.py
  -> ariane_evaluation/metrics.csv
  -> compute_score.py
  -> ariane_evaluation/score.txt
```
