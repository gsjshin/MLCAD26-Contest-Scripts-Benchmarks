# 07. 결과 파일 읽는 순서

## 어디에 결과가 생기나

예를 들어 다음 명령을 실행했다고 하자.

```bash
cd /root/MLCAD26-Contest-Scripts-Benchmarks/evaluation
source eval.sh ariane
```

그러면 결과는 보통 여기에 생긴다.

```text
evaluation/ariane_evaluation/
```

## 먼저 볼 파일: `score.txt`

처음에는 `score.txt`부터 보는 것이 좋다.

여기에는 최종 score와 breakdown이 있다. 다음 질문에 답해 준다.

1. baseline보다 좋아졌는가.
2. 어떤 항목에서 점수를 얻었는가.
3. 어떤 penalty가 큰가.

## 두 번째 파일: `metrics.csv`

`metrics.csv`는 숫자 성적표다.

여기서 timing, power, violation, runtime 같은 값을 볼 수 있다. 여러 번 평가하면 row가 append될 수 있으므로 마지막 row가 최신 실행 결과인지 확인한다.

## 세 번째 파일: `evaluation.log`

`evaluation.log`는 가장 자세한 원본 일지다.

문제가 생겼을 때 본다. 예를 들어 OpenROAD가 어떤 파일을 못 읽었는지, placement가 illegal인지, global route가 실패했는지 같은 단서를 찾을 수 있다.

## `node.csv`, `nets.csv`

이 두 파일은 사람이 매번 직접 읽는 파일이라기보다 checker와 scorer가 읽는 파일이다.

| 파일 | 사용처 |
| --- | --- |
| `node.csv` | cell movement와 validity 확인 |
| `nets.csv` | connectivity 확인 |

## 결과를 읽는 추천 순서

```text
score.txt
  -> metrics.csv
  -> evaluation.log
  -> node.csv/nets.csv는 필요할 때만
```

## 흔한 판단법

`Sfinal`이 나쁘면 바로 실패라고 단정하지 말고 breakdown을 본다.

| 큰 값 | 의심할 것 |
| --- | --- |
| `PERC` | violation이 늘었는가 |
| `R` | 실행 시간이 너무 길어졌는가 |
| `Davg` | cell을 너무 많이 움직였는가 |
| `Poverflow` | 배선 overflow가 생겼는가 |
