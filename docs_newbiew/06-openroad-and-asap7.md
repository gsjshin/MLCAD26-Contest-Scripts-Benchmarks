# 06. OpenROAD와 ASAP7

## OpenROAD는 실행 엔진이다

OpenROAD는 이 repo에서 실제로 회로를 읽고 분석하는 프로그램이다.

자동차 비유로 보면 OpenROAD는 엔진이다. `evaluation.tcl`은 운전 지시서이고, benchmark 파일은 연료와 목적지 정보에 가깝다.

## OpenROAD가 하는 일

평가 과정에서 OpenROAD는 대략 다음 일을 한다.

1. 회로 파일을 읽는다.
2. 배치가 합법적인지 확인한다.
3. timing을 분석한다.
4. power를 계산한다.
5. routing overflow를 본다.
6. violation report를 출력한다.

그 결과가 `evaluation.log`에 쌓인다.

## ASAP7은 부품 카탈로그다

`asap7/`은 OpenROAD가 회로를 이해하는 데 필요한 부품과 공정 정보다.

가구 조립으로 비유하면 ASAP7은 다음 정보를 담은 카탈로그다.

| ASAP7 정보 | 쉬운 의미 |
| --- | --- |
| LEF | 부품의 물리적 크기와 모양 |
| Liberty `.lib` | 부품의 속도와 전력 특성 |
| RC 설정 | 선의 저항/용량 같은 전기적 환경 |

## 왜 둘 다 필요한가

`.v` 파일만 있으면 "무엇이 연결되는지"는 알 수 있지만, 그 부품이 얼마나 빠른지, 얼마나 전기를 쓰는지, 실제로 어디에 놓을 수 있는지는 모른다.

OpenROAD는 ASAP7 정보를 함께 읽어야 timing과 power를 계산할 수 있다.

## 보통 수정하지 않는 것

일반 참가자는 `asap7/`을 수정하지 않는다. 이것은 contest의 공통 기준이기 때문이다.

OpenROAD source는 algorithm discovery를 위해 수정할 수 있지만, 수정했다면 다시 build해야 한다.
