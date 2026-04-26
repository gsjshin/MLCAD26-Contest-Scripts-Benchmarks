# aes_cipher_top_evaluation Folder

`aes_cipher_top_evaluation/`는 `eval.sh aes_cipher_top` 실행 결과가 저장되는 폴더다.

## 역할

이 폴더는 `aes_cipher_top` 평가의 raw log, parsed metrics, connectivity/location export, score breakdown을 담는다. 생성 규칙은 `${DESIGN_NAME}_evaluation`이다.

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

현재 `metrics.csv`에는 같은 `aes_cipher_top` row가 2개 누적되어 있다.

`Sfinal = 1.0565881934507988`로 확인된다.

displacement 계산에 필요한 `node.csv`가 존재하므로 score 계산까지 완료된 상태다.

## 연결 관계

```text
aes_cipher_top/design_setup.tcl + aes_cipher_top/lib_setup.tcl
  -> evaluation.tcl
  -> aes_cipher_top_evaluation/evaluation.log
  -> parse_log.py
  -> aes_cipher_top_evaluation/metrics.csv
  -> compute_score.py
  -> aes_cipher_top_evaluation/score.txt
```
