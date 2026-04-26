# 05. Validity Check를 쉽게 이해하기

## 채점 전에 규칙 위반부터 본다

validity check는 "답안이 규칙을 지키면서 만들어졌는지" 확인하는 단계다.

시험으로 비유하면, 정답을 맞혔더라도 금지된 방법을 쓰면 인정되지 않는 것과 비슷하다.

## 왜 필요한가

참가자가 timing을 좋게 만들기 위해 아무 cell이나 움직이거나, macro 위치를 바꾸거나, IO port를 옮기면 실제 contest 조건과 맞지 않을 수 있다.

그래서 checker는 "움직이면 안 되는 것은 그대로 있는가"를 본다.

## 세 가지 핵심 검사

| 검사 | 쉬운 설명 |
| --- | --- |
| physical cell 위치 검사 | 함부로 움직이면 안 되는 부품이 그대로 있는지 |
| macro 위치 검사 | 큰 고정 블록이 이동하지 않았는지 |
| IO 위치 검사 | 칩 바깥과 연결되는 입출구가 그대로 있는지 |

## `node.csv`가 중요한 이유

`node.csv`에는 cell과 IO의 위치가 들어 있다.

checker는 baseline의 `node.csv`와 contestant 결과의 `node.csv`를 비교한다. 그래서 누가 얼마나 움직였는지 알 수 있다.

## `asap7_equivalent_cell_list.csv`는 무엇인가

어떤 logic cell들은 같은 기능을 하면서 크기나 속도가 다른 버전으로 바뀔 수 있다.

`asap7_equivalent_cell_list.csv`는 "서로 바꿔도 되는 cell 그룹"을 알려주는 목록이라고 보면 된다.

## 실행 예

```bash
cd /root/MLCAD26-Contest-Scripts-Benchmarks/evaluation/validity_check
python3 def_validity_check.py \
  --pre_opt ../../benchmarks/ariane \
  --post_opt ../ariane_evaluation
```

결과가 `VALID`이면 규칙을 통과한 것이다. `NOT VALID`이면 어떤 검사에서 실패했는지 output을 보고 원인을 찾아야 한다.
