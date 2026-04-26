# 03. 평가를 파이프라인으로 이해하기

## 평가 flow는 공장 라인이다

`evaluation/` 폴더는 참가자의 결과물을 채점하는 공장 라인처럼 볼 수 있다.

```text
입력 파일 넣기
  -> OpenROAD가 읽고 분석
  -> 로그 생성
  -> 필요한 숫자 추출
  -> baseline과 비교
  -> 최종 점수 출력
```

## 실제 실행 명령

평가는 보통 이렇게 실행한다.

```bash
cd /root/MLCAD26-Contest-Scripts-Benchmarks/evaluation
source eval.sh ariane
```

여기서 `ariane`는 평가할 design 이름이다. 다른 design을 평가하려면 `aes_cipher_top`, `jpeg_encoder`, `nvdla_c`, `nvdla_p`를 넣으면 된다.

## `eval.sh`는 감독관이다

`eval.sh`는 전체 순서를 조율한다.

1. 결과 폴더를 만든다.
2. OpenROAD를 실행한다.
3. OpenROAD log를 저장한다.
4. log에서 metric을 뽑는다.
5. score를 계산한다.

## `evaluation.tcl`은 OpenROAD에게 주는 작업 지시서다

OpenROAD는 그냥 실행한다고 알아서 contest 평가를 하지 않는다. 어떤 파일을 읽고, 어떤 report를 출력해야 하는지 알려줘야 한다.

그 지시서가 `evaluation/evaluation.tcl`이다.

## `parse_log.py`는 채점표 정리 담당이다

OpenROAD log는 길고 복잡하다. `parse_log.py`는 그중 필요한 숫자만 뽑아 `metrics.csv`로 정리한다.

예를 들어 다음 같은 값을 찾는다.

| 값 | 쉬운 의미 |
| --- | --- |
| `wns`, `tns` | 시간 약속을 얼마나 못 지켰는지 |
| `leakage_power`, `total_power` | 전기를 얼마나 쓰는지 |
| `max_gr_overflow` | 배선 도로가 얼마나 막혔는지 |
| `flow_runtime` | 평가가 얼마나 오래 걸렸는지 |

## `compute_score.py`는 최종 채점 담당이다

`compute_score.py`는 contestant 결과와 baseline을 비교해 최종 점수를 만든다.

좋아진 부분은 reward가 되고, 나빠진 부분은 penalty가 된다.

최종 결과는 `<design>_evaluation/score.txt`에 저장된다.
