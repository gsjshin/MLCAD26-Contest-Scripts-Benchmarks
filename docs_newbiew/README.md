# 비전공자를 위한 MLCAD26 Repo 입문서

이 폴더는 반도체 설계나 EDA를 전공하지 않은 사람도 이 repo가 무엇을 하는지 이해할 수 있도록 만든 쉬운 설명서다.

전문가용 실무 매뉴얼은 [../docs/README.md](../docs/README.md)에 있다. 이 폴더는 먼저 큰 그림을 잡고, 낯선 파일과 용어가 왜 필요한지 감을 잡는 데 초점을 둔다.

## 한 문장으로 말하면

이 repo는 "반도체 칩 설계 결과를 더 빠르고, 전기를 덜 쓰고, 규칙을 덜 어기게 고치는 방법을 겨루기 위한 문제지와 채점기"다.

## 읽는 순서

| 문서 | 내용 |
| --- | --- |
| [00-big-picture.md](00-big-picture.md) | 전체 그림을 쉬운 비유로 설명 |
| [01-what-is-a-benchmark.md](01-what-is-a-benchmark.md) | benchmark가 무엇인지 |
| [02-files-in-plain-language.md](02-files-in-plain-language.md) | `.v`, `.def`, `.sdc`, CSV 파일을 쉬운 말로 설명 |
| [03-evaluation-as-a-pipeline.md](03-evaluation-as-a-pipeline.md) | 평가 과정을 공장 라인처럼 이해하기 |
| [04-score-intuition.md](04-score-intuition.md) | 점수가 좋아지는 원리 |
| [05-validity-check-intuition.md](05-validity-check-intuition.md) | 규칙 위반 검사의 의미 |
| [06-openroad-and-asap7.md](06-openroad-and-asap7.md) | OpenROAD와 ASAP7이 하는 일 |
| [07-how-to-read-results.md](07-how-to-read-results.md) | 결과 파일 읽는 순서 |
| [08-common-mental-models.md](08-common-mental-models.md) | 이해를 돕는 mental model 모음 |
| [09-glossary.md](09-glossary.md) | 쉬운 용어 사전 |

## 이 문서를 읽을 때의 마음가짐

처음에는 모든 파일 이름을 외우려고 하지 않아도 된다. 이 repo의 기본 구조는 다음 네 덩어리로 보면 충분하다.

| 덩어리 | 쉬운 설명 |
| --- | --- |
| `benchmarks/` | 풀어야 할 문제 세트 |
| `evaluation/` | 답안을 채점하는 기계 |
| `OpenROAD/` | 실제로 칩 설계를 읽고 분석하는 엔진 |
| `asap7/` | 칩 부품과 공정 규칙 카탈로그 |

핵심은 "문제를 고친 결과를 채점기에 넣으면 점수가 나온다"는 구조다.
