# 02. 파일을 쉬운 말로 이해하기

## `.v`: 연결 설계도

`.v`는 Verilog netlist다.

쉽게 말하면 "어떤 부품들이 있고, 그 부품들이 어떤 선으로 연결되어 있는지"를 적은 설계도다.

도시 비유로 보면 건물과 도로 연결 목록이다. 공장 비유로 보면 작업대와 컨베이어 벨트 연결 목록이다.

## `.def`: 배치도

`.def`는 Design Exchange Format이다.

이 파일은 cell들이 칩 위 어느 좌표에 놓여 있는지 알려준다.

`.v`가 "무엇이 무엇과 연결되는가"라면, `.def`는 "그것들이 실제 공간에서 어디에 있는가"에 가깝다.

## `.sdc`: 시간 제한표

`.sdc`는 Synopsys Design Constraints다.

이 파일은 clock과 timing 조건을 담는다. 쉬운 말로는 "이 회로는 몇 초 안에 일을 끝내야 한다"는 제한표다.

contest에서 timing optimization이 중요한 이유는 이 제한 시간 안에 신호가 도착해야 하기 때문이다.

## `metrics.csv`: 성적표

`metrics.csv`는 평가 결과를 표 형태로 정리한 파일이다.

여기에는 WNS, TNS, power, violation, runtime 같은 숫자가 들어간다. 점수 계산기는 이 숫자를 읽어 최종 score를 만든다.

## `node.csv`: 부품 위치 목록

`node.csv`는 instance나 IO port의 좌표를 담는다.

쉽게 말하면 "부품 이름과 위치가 적힌 주소록"이다.

점수 계산에서는 baseline의 `node.csv`와 contestant 결과의 `node.csv`를 비교해 cell이 얼마나 움직였는지 본다.

## `nets.csv`: 연결 목록

`nets.csv`는 어떤 net이 어떤 부품 pin들을 연결하는지 담는다.

쉽게 말하면 "전선 연결표"다.

## `evaluation.log`: 긴 작업 일지

OpenROAD가 실행되는 동안 많은 report가 출력된다. 이 전체 작업 일지가 `evaluation.log`다.

사람이 직접 읽기에는 길기 때문에 `parse_log.py`가 필요한 숫자만 뽑아 `metrics.csv`로 정리한다.

## `score.txt`: 최종 채점 결과

`score.txt`는 baseline과 비교한 score breakdown이다.

"어떤 부분에서 점수를 얻었고, 어떤 부분에서 penalty를 받았는지"를 보여준다.
