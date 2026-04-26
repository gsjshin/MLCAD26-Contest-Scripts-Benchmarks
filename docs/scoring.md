# Scoring

## 최종 공식

최종 score는 다음 구조다.

```text
Sfinal = SPPA - PERC - R - Davg - Poverflow
```

score가 높을수록 좋다.

| 결과 | 해석 |
| --- | --- |
| `Sfinal > 0` | baseline보다 전체적으로 개선 |
| `Sfinal = 0` | reward와 penalty가 대략 상쇄 |
| `Sfinal < 0` | penalty가 개선 효과보다 큼 |

## 항목별 의미

| 항목 | 의미 |
| --- | --- |
| `SPPA` | timing, dynamic power, leakage power 개선 보상 |
| `PERC` | slew/cap/fanout violation penalty |
| `R` | runtime penalty |
| `Davg` | baseline 대비 평균 logic cell 이동량 penalty |
| `Poverflow` | global routing overflow penalty |

## SPPA

`SPPA`는 세 항목의 합이다.

```text
SPPA = TNS_norm + DPOWER_norm + LPOWER_norm
```

Dynamic power는 별도 컬럼으로 직접 저장하지 않고 다음처럼 계산한다.

```text
dynamic_power = total_power - leakage_power
```

TNS는 baseline의 절댓값을 denominator로 사용해 normalized delta를 계산한다. power는 낮을수록 좋기 때문에 baseline보다 작아지면 개선으로 본다.

## PERC

`PERC`는 electrical rule check penalty다.

```text
PERC = SLEW_norm + CAP_norm + FANOUT_norm
```

`parse_log.py`는 OpenROAD의 `report_check_types` 출력에서 violation table을 읽고, limit 대비 초과한 양을 합산한다.

## Runtime penalty

`R`은 tool runtime과 flow runtime의 normalized delta 합이다.

```text
R = Rtool + Rflow
```

baseline보다 오래 걸리면 penalty가 커질 수 있다.

## Displacement penalty

`Davg`는 baseline placement와 contestant result placement 사이의 평균 logic cell 이동량이다. `compute_score.py`는 다음 파일을 비교한다.

| 기준 | 파일 |
| --- | --- |
| baseline | `benchmarks/<design>/node.csv` |
| contestant | `<contest_post_dir>/node.csv` |

cell을 많이 움직이는 최적화는 timing에 도움을 줄 수 있지만, score에서는 평균 이동량 penalty를 받는다.

## Overflow penalty

`Poverflow`는 global routing overflow penalty다.

```text
Poverflow = Pmax + Ptotal
```

현재 threshold는 0으로 쓰이므로 overflow가 있으면 그대로 penalty가 된다.

## score.txt 읽는 법

`score.txt`에는 입력 경로와 breakdown이 함께 나온다. 먼저 다음 항목을 확인한다.

1. `contest_metrics`, `baseline_metrics`가 의도한 파일인지 확인한다.
2. `SPPA`가 양수인지 확인한다.
3. `PERC`, `R`, `Davg`, `Poverflow` 중 어떤 penalty가 큰지 확인한다.
4. 마지막 `Sfinal`이 baseline 대비 최종 성능이다.
