# MLCAD26 Contest Repository Manual

이 문서는 `MLCAD26-Contest-Scripts-Benchmarks` repo 전체를 빠르게 파악하기 위한 한국어 매뉴얼이다. contest 참가자가 benchmark를 이해하고, OpenROAD 기반 평가 flow를 실행하고, 결과 점수를 해석하는 데 필요한 내용을 폴더별로 나누어 정리한다.

## 문서 맵

| 문서 | 내용 |
| --- | --- |
| [repository-overview.md](repository-overview.md) | repo 전체 목적, 구성, 데이터 흐름 |
| [benchmarks.md](benchmarks.md) | benchmark 설계와 제공 파일 설명 |
| [evaluation-flow.md](evaluation-flow.md) | `eval.sh`, `evaluation.tcl`, parser, scorer 실행 흐름 |
| [design-setup.md](design-setup.md) | design별 setup Tcl 파일을 수정하는 방법 |
| [validity-check.md](validity-check.md) | DEF/netlist 유효성 검사 |
| [scoring.md](scoring.md) | metric과 최종 score 계산 방식 |
| [asap7.md](asap7.md) | ASAP7 technology/library 파일 역할 |
| [openroad.md](openroad.md) | 제공 OpenROAD 사용 관점 정리 |
| [algorithm-discovery.md](algorithm-discovery.md) | LLM agent 기반 algorithm discovery workflow |
| [troubleshooting.md](troubleshooting.md) | 자주 겪는 문제와 확인 지점 |

비전공자용 쉬운 설명은 [../docs_newbiew/README.md](../docs_newbiew/README.md)에 별도로 정리되어 있다.

## 빠른 시작

평가 flow는 `evaluation/` 디렉터리에서 실행한다.

```bash
cd /root/MLCAD26-Contest-Scripts-Benchmarks/evaluation
source eval.sh ariane
```

실행 후 결과는 `evaluation/ariane_evaluation/`에 생성된다.

| 결과 파일 | 의미 |
| --- | --- |
| `evaluation.log` | OpenROAD 실행 로그와 원천 report |
| `metrics.csv` | 로그에서 추출한 timing, power, violation, runtime metric |
| `node.csv` | 평가 후 instance/IO 위치 정보 |
| `nets.csv` | 평가 후 net connectivity 정보 |
| `score.txt` | baseline 대비 score breakdown |
| `congestion_report.rpt` | global routing 관련 report. 상황에 따라 없을 수 있음 |

## 일반 작업 순서

1. `benchmarks/<design>/`에서 baseline 입력 파일과 metric을 확인한다.
2. 자신의 최적화 결과 DEF/Verilog를 준비한다.
3. `evaluation/<design>/design_setup.tcl`의 `def_file`, `verilog_netlist`를 자신의 결과 경로로 바꾼다.
4. `evaluation/`에서 `source eval.sh <design>`을 실행한다.
5. `<design>_evaluation/metrics.csv`와 `score.txt`를 확인한다.
6. 필요하면 `evaluation/validity_check/def_validity_check.py`로 post-opt 결과가 contest 제약을 지키는지 따로 확인한다.

## 기존 문서와의 관계

이 repo에는 이미 `evaluation/docs/` 아래 평가 폴더 중심의 분석 문서가 있다. 루트 `docs/`는 repo 전체 관점의 매뉴얼이고, `evaluation/docs/`는 evaluation 내부를 더 깊게 볼 때 참고하는 보조 문서로 둔다.
