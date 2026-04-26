# validity_check Folder

`validity_check/`는 post-optimization 결과가 contest 제약을 지키는지 확인하는 도구와 OpenROAD CSV export 유틸리티를 담는다.

## 파일

| 파일 | 역할 |
| --- | --- |
| `README.md` | 공식 사용법 |
| `def_validity_check.py` | pre/post `node.csv`, `nets.csv` 검증 |
| `OpenROAD_utils.tcl` | OpenROAD DB에서 `node.csv`, `nets.csv` export |
| `asap7_equivalent_cell_list.csv` | equivalent cell group 목록 |

## OpenROAD_utils.tcl

제공하는 주요 proc:

| Proc | 역할 |
| --- | --- |
| `write_net_details <file>` | signal net connectivity를 CSV로 저장 |
| `write_node_and_net_files <node_file> <net_file>` | instance/IO 위치와 net connectivity를 함께 저장 |

`node.csv` format:

```text
Name,Master,Type,llx,lly
```

`Type`은 `Macro`, `Inst`, `IO` 중 하나다. standard cell은 `Inst`, hard macro는 `Macro`, block terminal은 `IO`로 기록된다.

`nets.csv` format:

```text
net_name,driver_inst pin_name,sink1_inst pin_name,sink2_inst pin_name,...
```

POWER/GROUND net은 제외하고 signal net만 기록한다. IO pin은 `port_name _IO_` 형식으로 기록한다.

## def_validity_check.py

CLI:

```bash
python3 def_validity_check.py \
  --pre_opt <benchmark_dir> \
  --post_opt <contest_result_dir> \
  --equiv_cells asap7_equivalent_cell_list.csv
```

필요 파일:

| 위치 | 파일 |
| --- | --- |
| `--pre_opt` | `node.csv`, `nets.csv` |
| `--post_opt` | `node.csv`, `nets.csv` |
| `--equiv_cells` | ASAP7 equivalent cell list |

현재 main flow에서 실제로 수행하는 check:

| Check | 설명 |
| --- | --- |
| Check 1: Physical Cells | equivalent cell list에 없는 `Inst`는 위치가 바뀌면 안 됨 |
| Logic Cell Movement Statistics | equivalent group에 속한 movable logic cell의 평균/최대 이동량 |
| Check 2: Macros | `Macro` 위치가 바뀌면 안 됨 |
| Check 3: I/O | `IO` 위치가 바뀌면 안 됨 |

코드에는 instance presence, buffer/inverter path 검증용 helper도 존재하지만, 현재 `main()`에서는 호출하지 않는다. 즉 현재 CLI 결과의 pass/fail은 위치 제약 중심이다.

## compute_score.py와의 관계

`compute_score.py`는 다음 함수를 import해 displacement penalty 계산에 사용한다.

| 함수 | 사용 목적 |
| --- | --- |
| `load_nodes` | baseline/result `node.csv` 로딩 |
| `load_equiv_cells` | movable logic cell group 로딩 |
| `calculate_logic_cell_movement` | Manhattan 평균 이동량 계산 |

따라서 `node.csv`는 validity check뿐 아니라 final score에도 필수다.

## equivalent cell CSV 의미

`asap7_equivalent_cell_list.csv`는 한 줄이 하나의 equivalent group이다. 같은 논리 기능의 LVT/RVT/SLVT variant 또는 drive strength variant가 같은 줄에 묶인다. `calculate_logic_cell_movement`는 master cell이 이 group에 속한 `Inst`만 movable logic cell로 본다.
