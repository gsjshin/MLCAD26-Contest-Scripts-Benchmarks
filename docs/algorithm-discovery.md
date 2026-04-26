# Algorithm Discovery

## 목적

`sample_algorithm_discovery_flow_and_resources/`는 LLM agent를 이용해 timing optimization algorithm을 반복적으로 개선하는 예시와 참고 자료를 담는다.

contest의 핵심은 단일 고정 heuristic을 쓰는 것이 아니라, design별로 더 좋은 optimization 전략을 탐색하는 것이다. LLM agent는 code를 수정하고, build하고, 평가 결과를 읽고, 다음 후보를 만드는 loop에 사용할 수 있다.

## 기본 loop

```text
현재 상태와 목표 정리
        |
        v
LLM agent가 새 후보 algorithm 또는 parameter change 생성
        |
        v
OpenROAD build
        |
        v
evaluation flow 실행
        |
        v
metrics/score/result log를 다음 iteration 입력으로 제공
```

## sample template

`sample_algorithm_discovery_flow_and_resources/mlcad2026-codex-template.md`는 다음 구조를 제안한다.

| 파일 | 역할 |
| --- | --- |
| `AGENTS.md` | agent가 매 iteration 읽는 instruction/state 문서 |
| `run_agent.sh` | 여러 iteration을 반복 실행하는 master loop |
| `run_single_iteration.sh` | LLM CLI를 한 번 호출하는 wrapper |
| `buildOpenROAD.sh` | OpenROAD rebuild script |
| `evaluate_new_solution.sh` | 새 후보를 평가하고 metric을 저장하는 script |
| `results/` | 후보별 log, score, history 저장 |

## 좋은 feedback 파일

Agent에게 긴 log 전체를 매번 읽히는 것보다, 짧고 구조화된 feedback을 주는 편이 안정적이다.

| 파일 | 내용 예 |
| --- | --- |
| `results/best.txt` | 현재 best candidate 이름과 score |
| `results/history.csv` | iteration, candidate, WNS, TNS, power, score |
| `results/<candidate>/summary.txt` | 해당 후보의 변경점과 주요 실패/성공 원인 |

## AGENTS.md에 넣을 내용

`AGENTS.md`는 최소한 다음을 명시하는 것이 좋다.

1. optimization 목표와 우선순위.
2. 수정 가능한 코드 위치.
3. build 명령.
4. evaluation 명령.
5. 결과를 읽는 파일 위치.
6. 실패 시 처리 규칙.
7. stop condition.

## 관련 자료

`sample_algorithm_discovery_flow_and_resources/resources.md`에는 gate sizing, buffering, physical-aware synthesis, ML/RL 기반 sizing 등 관련 연구 paper link가 정리되어 있다.
