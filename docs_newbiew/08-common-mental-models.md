# 08. 이해를 돕는 Mental Model

## 1. 문제지와 채점기

가장 단순한 모델은 이것이다.

```text
benchmarks = 문제지
contestant result = 답안
evaluation = 채점기
score.txt = 채점 결과
```

## 2. 도시 교통 모델

칩은 작은 도시처럼 볼 수 있다.

| 칩 | 도시 |
| --- | --- |
| cell | 건물 |
| net/wire | 도로 |
| signal | 차량 |
| timing delay | 이동 시간 |
| routing overflow | 교통 체증 |

좋은 optimization은 신호가 빨리 도착하게 하면서 도로 체증과 에너지 사용을 줄인다.

## 3. 공장 라인 모델

회로는 공장 생산 라인처럼 볼 수 있다.

작업대가 너무 멀리 있으면 이동 시간이 길다. 느린 기계가 있으면 전체 생산이 늦어진다. 빠른 기계로 바꾸면 좋아질 수 있지만 전기를 더 쓸 수 있다.

## 4. 성적표 모델

`metrics.csv`는 과목별 점수표다.

| 과목 | 예 |
| --- | --- |
| timing | WNS, TNS |
| power | leakage power, total power |
| rule violation | slew/cap/fanout |
| runtime | tool_runtime, flow_runtime |
| routing | overflow |

`score.txt`는 이 과목들을 종합한 최종 성적표다.

## 5. 지도와 시간표 모델

`.def`는 지도에 가깝고, `.sdc`는 시간표에 가깝다.

지도만 좋아도 시간표를 못 맞추면 실패다. 시간표만 맞추려고 지도 구조를 너무 망가뜨려도 penalty가 생긴다.

## 6. 안전 규칙 모델

validity check는 안전 규칙 검사다.

"좋은 점수를 얻었는가" 이전에 "규칙을 지켰는가"를 확인한다. 규칙을 어긴 답안은 contest 관점에서 의미가 없다.
