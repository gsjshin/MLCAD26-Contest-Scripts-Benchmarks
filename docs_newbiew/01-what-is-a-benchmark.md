# 01. Benchmark란 무엇인가

## Benchmark는 연습 문제 세트다

`benchmarks/`는 contest에서 제공하는 문제 세트다. 각 문제는 하나의 칩 설계라고 보면 된다.

수학 시험에 여러 문제가 있듯이, 이 contest에도 여러 회로 문제가 있다.

```text
benchmarks/
  aes_cipher_top/
  jpeg_encoder/
  ariane/
  nvdla_p/
  nvdla_c/
```

## 각 benchmark에는 무엇이 들어 있나

각 폴더에는 "회로가 어떻게 생겼고, 어디에 놓여 있고, 어떤 시간 제한을 만족해야 하는지"가 들어 있다.

| 파일 | 쉬운 설명 |
| --- | --- |
| `.v` | 회로의 연결 설계도 |
| `.def` | 회로 부품이 칩 위 어디에 놓였는지 적은 배치도 |
| `.sdc` | 제한 시간표. 얼마나 빨라야 하는지 적은 조건 |
| `metrics.csv` | 원래 상태의 성적표 |
| `node.csv` | 부품들의 좌표 목록 |
| `nets.csv` | 부품들이 어떻게 연결되어 있는지 적은 목록 |

## baseline은 기준 점수다

`benchmarks/<design>/metrics.csv`는 원래 제공된 설계의 성적표다. 이것을 baseline이라고 부른다.

참가자가 만든 결과는 baseline과 비교된다.

예를 들어 baseline보다 timing이 좋아지고 power도 줄었다면 좋은 방향이다. 하지만 cell을 너무 많이 움직였거나 routing 문제가 생기면 penalty가 생길 수 있다.

## 다섯 benchmark의 느낌

| Design | 쉬운 느낌 |
| --- | --- |
| `aes_cipher_top` | 비교적 작은 암호화 회로 문제 |
| `jpeg_encoder` | 이미지 압축/인코딩과 관련된 중간 규모 문제 |
| `ariane` | processor 계열의 큰 문제 |
| `nvdla_p` | AI 가속기 계열 NVDLA의 한 부분 |
| `nvdla_c` | NVDLA 계열의 더 큰 회로 문제 |

처음 공부할 때는 작은 `aes_cipher_top`부터 보는 것이 이해하기 쉽다. 큰 design은 파일도 크고 OpenROAD 실행도 오래 걸릴 수 있다.
