# Benchmarks

## 역할

`benchmarks/`는 contest에서 제공하는 public design input과 baseline reference 데이터를 담는다. 평가와 scoring은 contestant 결과를 이 baseline과 비교한다.

## 폴더 구조

```text
benchmarks/
  aes_cipher_top/
  ariane/
  jpeg_encoder/
  nvdla_c/
  nvdla_p/
```

각 design 폴더는 공통적으로 다음 파일을 가진다.

| 파일 | 의미 |
| --- | --- |
| `<design>.v` | Verilog netlist. cell instance와 연결 관계를 담은 논리 구조 |
| `<design>.def` | DEF layout. cell 배치, die/core, routing 관련 물리 정보 |
| `<design>.sdc` | timing constraint. clock period와 timing 조건 |
| `metrics.csv` | baseline timing/power/violation/runtime metric |
| `node.csv` | baseline instance/IO 위치 정보 |
| `nets.csv` | baseline net connectivity 정보 |

## Benchmark statistics

루트 README 기준 public benchmark의 baseline 특성은 다음과 같다.

| Design | Clock(ps) | Instances | WNS(ns) | TNS(ns) | Leakage power(uW) | Total power(uW) | Slew viol. | Cap viol. | Fanout viol. |
| --- | ---: | ---: | ---: | ---: | ---: | ---: | ---: | ---: | ---: |
| `aes_cipher_top` | 200 | 20,097 | -0.0853 | -12.44 | 96.30 | 432,000.0 | 0 | 0 | 0 |
| `jpeg_encoder` | 350 | 64,602 | -0.0908 | -48.77 | 174 | 294,000.0 | 0 | 0 | 0 |
| `ariane` | 900 | 210,455 | -0.9413 | -7568.43 | 17,900 | 658,000 | 1508 | 0 | 0 |
| `nvdla_p` | 400 | 106,994 | -0.2973 | -198.18 | 306 | 40,000 | 0 | 0 | 0 |
| `nvdla_c` | 650 | 312,696 | -0.202 | -55.58 | 17,300 | 601,000 | 437 | 0 | 0 |

## CSV 파일이 쓰이는 곳

`metrics.csv`는 baseline 대비 score 계산에 쓰인다. `compute_score.py`는 `benchmarks/<design>/metrics.csv`를 baseline metric으로 읽고 contestant 결과의 `metrics.csv`와 비교한다.

`node.csv`는 cell 이동량 penalty 계산에 쓰인다. `compute_score.py`는 baseline node와 contestant result node를 비교해 평균 logic cell displacement인 `Davg`를 계산한다.

`nets.csv`는 validity check에서 connectivity 관련 검증을 하기 위한 post-opt data format의 일부다.

## 주의할 점

`benchmarks/`의 파일은 baseline reference다. 참가자 결과를 평가하려고 이 파일을 직접 덮어쓰면 baseline과 contestant 결과의 경계가 흐려진다. contestant output은 별도 폴더에 두고 `evaluation/<design>/design_setup.tcl`에서 경로만 바꾸는 방식이 안전하다.
