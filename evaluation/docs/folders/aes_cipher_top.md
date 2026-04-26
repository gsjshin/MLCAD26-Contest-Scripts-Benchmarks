# aes_cipher_top Folder

`aes_cipher_top/`는 `aes_cipher_top` benchmark 평가에 필요한 Tcl 설정 폴더다.

## 파일

| 파일 | 역할 |
| --- | --- |
| `design_setup.tcl` | DEF, Verilog netlist, SDC 경로 지정 |
| `lib_setup.tcl` | ASAP7 technology/library/RC 파일 로딩 |

## design_setup.tcl

기본 입력 경로:

| 변수 | 기본값 |
| --- | --- |
| `sdc_file` | `${top_proj_dir}/benchmarks/${design_name}/aes_cipher_top.sdc` |
| `def_file` | `${top_proj_dir}/benchmarks/${design_name}/aes_cipher_top.def` |
| `verilog_netlist` | `${top_proj_dir}/benchmarks/${design_name}/aes_cipher_top.v` |

참가자 결과를 평가하려면 `def_file`과 `verilog_netlist`를 최적화된 산출물로 바꾼다. SDC는 benchmark 기준 제약 파일을 그대로 쓰는 구조다.

## lib_setup.tcl

stdcell LEF와 AO/INVBUF/OA/SEQ/SIMPLE 계열 LVT/RVT/SLVT Liberty를 로딩한다. SRAM macro LEF/Liberty는 포함하지 않는다.

마지막에 `rc_file`을 `/root/MLCAD26-Contest-Scripts-Benchmarks/asap7/setRC.tcl`로 설정한다.

## flow 연결

```text
eval.sh aes_cipher_top
  -> evaluation.tcl
     -> source aes_cipher_top/lib_setup.tcl
     -> source aes_cipher_top/design_setup.tcl
     -> aes_cipher_top_evaluation/
```

## 현재 결과 상태

현재 결과 폴더에는 `evaluation.log`, `metrics.csv`, `node.csv`, `nets.csv`, `score.txt`가 존재한다.
