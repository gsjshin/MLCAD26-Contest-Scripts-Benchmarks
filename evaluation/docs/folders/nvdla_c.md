# nvdla_c Folder

`nvdla_c/`는 `nvdla_c` benchmark 평가에 필요한 Tcl 설정 폴더다.

## 파일

| 파일 | 역할 |
| --- | --- |
| `design_setup.tcl` | DEF, Verilog netlist, SDC 경로 지정 |
| `lib_setup.tcl` | ASAP7 technology/library/RC 파일 로딩 |

## design_setup.tcl

기본 입력 경로:

| 변수 | 기본값 |
| --- | --- |
| `sdc_file` | `${top_proj_dir}/benchmarks/${design_name}/nvdla_c.sdc` |
| `def_file` | `${top_proj_dir}/benchmarks/${design_name}/nvdla_c.def` |
| `verilog_netlist` | `${top_proj_dir}/benchmarks/${design_name}/nvdla_c.v` |

참가자 결과를 평가하려면 `def_file`과 `verilog_netlist`를 최적화된 산출물로 바꾼다. SDC는 benchmark 기준 제약 파일을 그대로 쓰는 구조다.

## lib_setup.tcl

공통 ASAP7 stdcell LEF/Liberty에 더해 `sram_asap7_64x256_1rw.lef` 및 `sram_asap7_64x256_1rw.lib`를 포함한다.

마지막에 `rc_file`을 `/root/MLCAD26-Contest-Scripts-Benchmarks/asap7/setRC.tcl`로 설정한다.

## flow 연결

```text
eval.sh nvdla_c
  -> evaluation.tcl
     -> source nvdla_c/lib_setup.tcl
     -> source nvdla_c/design_setup.tcl
     -> nvdla_c_evaluation/
```

## 현재 결과 상태

현재 결과 폴더에는 `evaluation.log`, `metrics.csv`가 있으나 `node.csv`, `nets.csv`, `score.txt`는 보이지 않는다. score 계산에는 `node.csv`가 필요하다.
