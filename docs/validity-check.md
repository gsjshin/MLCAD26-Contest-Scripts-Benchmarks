# Validity Check

## 목적

`evaluation/validity_check/`는 contestant가 만든 post-optimization 결과가 contest 제약을 지키는지 확인하는 도구다. timing이나 power가 좋아져도 허용되지 않은 cell이나 IO를 움직였으면 valid한 결과가 아니다.

## 주요 파일

| 파일 | 역할 |
| --- | --- |
| `def_validity_check.py` | pre/post `node.csv`, `nets.csv`를 비교하는 Python checker |
| `OpenROAD_utils.tcl` | OpenROAD DB에서 `node.csv`, `nets.csv`를 export하는 Tcl helper |
| `asap7_equivalent_cell_list.csv` | 서로 대체 가능한 ASAP7 logic cell group 목록 |
| `README.md` | 공식 사용 설명 |

## 검사 항목

Checker는 크게 세 가지를 확인한다.

| 검사 | 의미 |
| --- | --- |
| Physical cell location immutability | equivalent cell list에 없는 physical/hard cell은 움직이면 안 됨 |
| Macro location immutability | macro instance 위치는 유지되어야 함 |
| I/O port location check | IO port 위치는 유지되어야 함 |

Logic cell은 equivalent cell group 안에서 sizing 또는 대체가 가능할 수 있지만, hard macro나 IO 같은 물리 기준점은 함부로 바꾸면 안 된다.

## node.csv와 nets.csv

`node.csv`는 instance와 IO의 이름, master, type, 좌표를 담는다.

```text
Name,Master,Type,llx,lly
```

`nets.csv`는 net 이름과 driver/sink 연결 정보를 담는다.

```text
net_name,driver_inst pin_name,sink1_inst pin_name,...
```

`evaluation.tcl`은 평가 중 `write_node_and_net_files`를 호출해 결과 폴더에 이 두 파일을 만든다.

## 수동 실행 예

```bash
cd /root/MLCAD26-Contest-Scripts-Benchmarks/evaluation/validity_check
python3 def_validity_check.py \
  --pre_opt ../../benchmarks/ariane \
  --post_opt ../ariane_evaluation
```

Return code는 다음 의미를 가진다.

| Code | 의미 |
| ---: | --- |
| `0` | 모든 검사를 통과한 valid result |
| `1` | 하나 이상의 검사를 실패한 invalid result |

## scoring과의 연결

`compute_score.py`는 `def_validity_check.py`의 helper 함수 일부를 재사용한다. 특히 baseline `node.csv`와 contestant result `node.csv`를 비교해 평균 logic cell movement인 `Davg`를 계산한다.

즉 validity check는 단순한 별도 검사 도구일 뿐 아니라, score의 displacement penalty와도 연결되어 있다.
