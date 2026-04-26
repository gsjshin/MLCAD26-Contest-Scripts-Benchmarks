# 09. 쉬운 용어 사전

| 용어 | 쉬운 설명 |
| --- | --- |
| Benchmark | contest에서 제공하는 연습 문제 회로 |
| Baseline | 비교 기준이 되는 원래 성적 |
| Design | 하나의 회로 문제 |
| Cell | 회로를 이루는 작은 부품 |
| Instance | 실제 회로 안에 놓인 cell 하나 |
| Macro | SRAM처럼 크고 고정성이 강한 큰 블록 |
| Net | cell들을 연결하는 전선 |
| Pin | cell에 붙은 입력/출력 접점 |
| Verilog `.v` | 회로 연결 설계도 |
| DEF `.def` | 칩 위 부품 배치도 |
| SDC `.sdc` | clock과 timing 제한 조건 |
| LEF | cell의 물리적 모양과 layer 정보를 담은 파일 |
| Liberty `.lib` | cell의 timing/power 특성을 담은 파일 |
| OpenROAD | 회로를 읽고 분석/최적화하는 EDA tool |
| ASAP7 | contest에서 쓰는 technology/library data |
| Timing | 신호가 제한 시간 안에 도착하는지 보는 것 |
| WNS | 가장 나쁜 slack. 가장 늦은 한 지점의 지각 정도 |
| TNS | 모든 timing violation의 총합 |
| Slack | 제한 시간 대비 여유 시간. 음수면 늦음 |
| Power | 전력 사용량 |
| Leakage power | 가만히 있어도 새는 전력 |
| Dynamic power | 동작하면서 쓰는 전력 |
| Slew | 신호가 변하는 속도 |
| Capacitance | 전선이나 pin이 갖는 전기적 부담 |
| Fanout | 한 출력이 몇 개의 입력을 밀어야 하는지 |
| Violation | 정해진 규칙을 어긴 상태 |
| Placement | cell을 칩 위에 배치하는 것 |
| Routing | cell 사이 전선을 실제 layer에 배선하는 것 |
| Overflow | 배선 자원보다 사용량이 많아 막힌 상태 |
| Parasitic | wire에서 생기는 추가 저항/용량 효과 |
| Evaluation | 결과를 분석하고 점수를 계산하는 과정 |
| `eval.sh` | 평가 전체를 실행하는 script |
| `evaluation.tcl` | OpenROAD에게 평가 작업을 지시하는 Tcl script |
| `parse_log.py` | 긴 log에서 필요한 숫자를 뽑는 script |
| `compute_score.py` | baseline과 비교해 최종 score를 계산하는 script |
| `metrics.csv` | 평가 숫자를 표로 정리한 파일 |
| `score.txt` | 최종 score breakdown |
| `node.csv` | cell과 IO 위치 목록 |
| `nets.csv` | net 연결 목록 |
| Validity check | contest 규칙을 지켰는지 검사하는 과정 |
| Algorithm discovery | 더 좋은 최적화 방법을 반복적으로 찾아가는 과정 |
