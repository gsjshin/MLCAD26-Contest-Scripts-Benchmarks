# jpeg_encoder Folder

`jpeg_encoder/`는 `jpeg_encoder` benchmark 평가에 필요한 Tcl 설정 폴더다.

## 파일

| 파일 | 역할 |
| --- | --- |
| `design_setup.tcl` | DEF, Verilog netlist, SDC 경로 지정 |
| `lib_setup.tcl` | ASAP7 technology/library/RC 파일 로딩 |

## design_setup.tcl

기본 입력 경로:

| 변수 | 기본값 |
| --- | --- |
| `sdc_file` | `${top_proj_dir}/benchmarks/${design_name}/jpeg_encoder.sdc` |
| `def_file` | `${top_proj_dir}/benchmarks/${design_name}/jpeg_encoder.def` |
| `verilog_netlist` | `${top_proj_dir}/benchmarks/${design_name}/jpeg_encoder.v` |

참가자 결과를 평가하려면 `def_file`과 `verilog_netlist`를 최적화된 산출물로 바꾼다. SDC는 benchmark 기준 제약 파일을 그대로 쓰는 구조다.

## lib_setup.tcl

`aes_cipher_top`과 유사하게 stdcell LEF와 AO/INVBUF/OA/SEQ/SIMPLE Liberty 계열만 로딩한다. SRAM macro LEF/Liberty는 포함하지 않는다.

마지막에 `rc_file`을 `/root/MLCAD26-Contest-Scripts-Benchmarks/asap7/setRC.tcl`로 설정한다.

## flow 연결

```text
eval.sh jpeg_encoder
  -> evaluation.tcl
     -> source jpeg_encoder/lib_setup.tcl
     -> source jpeg_encoder/design_setup.tcl
     -> jpeg_encoder_evaluation/
```

## 현재 결과 상태

현재 결과 폴더에는 `evaluation.log`, `metrics.csv`가 있으나 `node.csv`, `nets.csv`, `score.txt`는 보이지 않는다. score 계산에는 `node.csv`가 필요하다.
