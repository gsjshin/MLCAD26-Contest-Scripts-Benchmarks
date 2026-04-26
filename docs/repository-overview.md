# Repository Overview

## 목적

이 repo는 MLCAD 2026 Contest의 public benchmark와 평가 script를 담고 있다. contest의 핵심 목표는 고정된 timing optimization heuristic을 그대로 쓰는 것이 아니라, design별 특성에 맞게 더 좋은 optimization 알고리즘을 찾는 것이다.

참가자는 OpenROAD 기반 flow 또는 OpenROAD 내부 resizer 개선 등을 통해 timing, power, placement/routing quality를 개선하고, 제공된 evaluation script로 baseline 대비 점수를 계산한다.

## 최상위 구성

| 경로 | 역할 |
| --- | --- |
| `README.md` | 공식 repo 안내, 설치/빌드, benchmark statistics, scoring 개요 |
| `MLCAD2026-Contest-Algorithm-Discovery.pdf` | contest 설명 문서 |
| `benchmarks/` | public benchmark 입력과 baseline metric |
| `evaluation/` | contestant 결과 평가, metric 추출, score 계산, validity check |
| `asap7/` | ASAP7 LEF, Liberty, RC 설정 등 technology/library 자료 |
| `OpenROAD/` | contest 평가에 사용할 OpenROAD fork/submodule |
| `sample_algorithm_discovery_flow_and_resources/` | LLM agent 기반 algorithm discovery 예시와 관련 자료 |
| `docs/` | 이 실무 매뉴얼 |
| `docs_newbiew/` | 비전공자용 쉬운 설명 문서 |

## 전체 데이터 흐름

```text
benchmarks/<design>/
  .def, .v, .sdc, baseline metrics/node/nets
        |
        v
evaluation/<design>/design_setup.tcl
  contestant DEF/Verilog 경로 지정
        |
        v
evaluation/eval.sh <design>
        |
        v
OpenROAD -exit evaluation/evaluation.tcl
        |
        v
<design>_evaluation/
  evaluation.log, node.csv, nets.csv
        |
        v
parse_log.py -> metrics.csv
        |
        v
compute_score.py -> score.txt
```

## 주요 설계

Public benchmark는 5개다.

| Design | 성격 |
| --- | --- |
| `aes_cipher_top` | 작은 편의 암호화 회로 |
| `jpeg_encoder` | 중간 규모 image encoding 회로 |
| `ariane` | 큰 processor 계열 회로, SRAM 포함 |
| `nvdla_p` | NVDLA partition benchmark, SRAM 포함 |
| `nvdla_c` | NVDLA core 계열 benchmark, 가장 큰 축에 속함 |

## 사용자가 주로 바꾸는 곳

일반 참가자는 다음 위치를 주로 만진다.

| 위치 | 바꾸는 이유 |
| --- | --- |
| `evaluation/<design>/design_setup.tcl` | 평가할 DEF/Verilog 결과 경로 지정 |
| `OpenROAD/src/rsz` | OpenROAD resizer algorithm을 직접 개선하는 경우 |
| 참가자 별도 script 폴더 | build/evaluate/agent loop 자동화 |

`benchmarks/`, `asap7/`는 reference 입력과 technology data이므로 보통 직접 수정하지 않는다.
