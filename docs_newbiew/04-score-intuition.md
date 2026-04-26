# 04. 점수를 직관적으로 이해하기

## 점수는 균형 게임이다

이 contest의 score는 한 가지만 잘한다고 좋아지지 않는다.

예를 들어 timing은 좋아졌지만 power가 크게 늘거나, cell을 너무 많이 움직이거나, 배선이 막히면 penalty를 받을 수 있다.

최종 공식은 다음과 같다.

```text
Sfinal = SPPA - PERC - R - Davg - Poverflow
```

어렵게 보이지만 의미는 간단하다.

```text
최종 점수 = 좋아진 부분 - 나빠진 부분들
```

## SPPA: 좋아진 부분

`SPPA`는 좋은 방향의 점수다.

| 항목 | 쉬운 의미 |
| --- | --- |
| TNS 개선 | 늦는 신호들이 전체적으로 덜 늦어짐 |
| dynamic power 감소 | 동작할 때 쓰는 전기가 줄어듦 |
| leakage power 감소 | 가만히 있어도 새는 전기가 줄어듦 |

## PERC: 규칙 위반 penalty

`PERC`는 전기적 규칙 위반 penalty다.

| Violation | 쉬운 설명 |
| --- | --- |
| slew violation | 신호 변화가 너무 느림 |
| capacitance violation | 한 선이 감당해야 하는 전기적 부담이 너무 큼 |
| fanout violation | 한 출력이 너무 많은 곳을 동시에 밀어야 함 |

## R: 오래 걸린 penalty

`R`은 runtime penalty다.

좋은 알고리즘이라도 너무 오래 걸리면 실용성이 떨어진다. 그래서 baseline보다 실행 시간이 많이 늘면 penalty가 붙을 수 있다.

## Davg: 너무 많이 움직인 penalty

`Davg`는 cell이 평균적으로 얼마나 움직였는지 보는 값이다.

도시 비유로 보면 건물 위치를 많이 바꾸는 재개발은 비용이 크다. 회로에서도 배치를 많이 흔들면 좋은 결과처럼 보여도 penalty가 생긴다.

## Poverflow: 배선 막힘 penalty

`Poverflow`는 routing overflow penalty다.

도시의 도로가 너무 좁은데 차량이 몰리면 교통 체증이 생긴다. 칩에서도 배선 자원이 부족한 구간에 연결이 몰리면 overflow가 생긴다.

## 좋은 결과란

좋은 결과는 다음과 같다.

1. timing이 좋아진다.
2. power가 줄거나 크게 늘지 않는다.
3. violation이 늘지 않는다.
4. runtime이 과도하게 늘지 않는다.
5. cell movement가 크지 않다.
6. routing overflow가 없다.

즉 "한쪽만 극단적으로 개선"이 아니라 "전체 균형을 잘 맞춘 개선"이 좋은 결과다.
