# Troubleshooting

## `eval.sh`는 어디서 실행해야 하나

권장 실행 위치는 `evaluation/`이다.

```bash
cd /root/MLCAD26-Contest-Scripts-Benchmarks/evaluation
source eval.sh ariane
```

`eval.sh`는 결과 폴더를 현재 directory 기준으로 만들고, `compute_score.py`에도 상대 경로를 넘긴다. README의 사용법처럼 `evaluation/`에서 실행하는 것이 가장 안전하다.

## baseline만 다시 평가되는 경우

`evaluation/<design>/design_setup.tcl`의 기본값은 `benchmarks/<design>/` 아래 baseline DEF/Verilog를 가리킨다. contestant 결과를 평가하려면 다음 두 값을 자신의 output 경로로 바꿔야 한다.

```tcl
set def_file ...
set verilog_netlist ...
```

`sdc_file`은 보통 benchmark 원본을 유지한다.

## `placement_legal`이 비어 보이는 경우

현재 `evaluation.tcl`은 placement가 legal이면 `Placement is legal`을 출력한다. 반면 `parse_log.py`는 `Placement legalized.` 또는 `Placement is legal; skip legalization.` 같은 문구를 주로 인식한다.

그래서 flow가 정상이어도 `metrics.csv`의 `placement_legal` 열이 비어 있을 수 있다. 이 경우 `evaluation.log`에서 `### Check placement legality ###`와 `Placement is legal` 문구를 직접 확인한다.

## global route 실패

`evaluation.tcl`은 첫 `global_route`가 실패하면 다음 순서로 재시도한다.

```text
global_route 실패
  -> detailed_placement
  -> global_route 재시도
```

하지만 최초 placement legality check 자체가 실패하면 flow는 `exit 1`로 종료한다. contestant DEF가 legal placement인지 먼저 확인해야 한다.

## `congestion_report.rpt`가 없는 경우

`congestion_report.rpt`는 항상 생기는 필수 결과가 아니다. global routing error 또는 congestion report가 필요한 상황에서만 생성될 수 있다. 없다고 해서 무조건 실패는 아니다.

## score가 나쁘게 나오는 경우

`score.txt`에서 다음 순서로 본다.

1. `SPPA`가 개선됐는가.
2. `PERC`가 큰가. slew/cap/fanout violation이 늘었을 수 있다.
3. `R`이 큰가. runtime이 baseline보다 크게 늘었을 수 있다.
4. `Davg`가 큰가. cell movement가 penalty를 키웠을 수 있다.
5. `Poverflow`가 큰가. routing overflow가 생겼을 수 있다.

## 작업트리 주의점

현재 repo에는 기존에 생성된 `evaluation/docs/`, `*_evaluation/` 결과 폴더, 일부 수정된 evaluation script가 있을 수 있다. 문서 작성이나 실험 중에는 기존 파일을 되돌리거나 덮어쓰지 말고, 필요한 출력은 별도 폴더에 둔다.
