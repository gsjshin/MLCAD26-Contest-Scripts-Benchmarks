# Design Setup Files

## 역할

`evaluation/<design>/` 아래에는 design별 setup 파일이 있다.

```text
evaluation/<design>/
  design_setup.tcl
  lib_setup.tcl
```

`design_setup.tcl`은 평가할 design file 경로를 지정한다.  
`lib_setup.tcl`은 OpenROAD가 design을 읽기 위해 필요한 ASAP7 LEF/Liberty/RC 파일을 지정하고 read한다.

## design_setup.tcl

공통 구조는 다음과 같다.

```tcl
set sdc_file ${top_proj_dir}/benchmarks/${design_name}/<design>.sdc
set def_file ${top_proj_dir}/benchmarks/${design_name}/<design>.def
set verilog_netlist ${top_proj_dir}/benchmarks/${design_name}/<design>.v
```

참가자 결과를 평가하려면 `def_file`과 `verilog_netlist`를 자신의 최적화 산출물로 바꾼다. 보통 `sdc_file`은 benchmark의 원본 constraint를 유지한다.

예:

```tcl
set sdc_file ${top_proj_dir}/benchmarks/${design_name}/ariane.sdc
set def_file /path/to/my_results/ariane/optimized.def
set verilog_netlist /path/to/my_results/ariane/optimized.v
```

## lib_setup.tcl

`lib_setup.tcl`은 다음 일을 한다.

1. ASAP7 technology LEF를 읽는다.
2. standard-cell LEF를 읽는다.
3. 필요한 SRAM LEF가 있으면 함께 읽는다.
4. Liberty timing/power library를 읽는다.
5. RC 설정 파일인 `asap7/setRC.tcl` 경로를 지정한다.

공통 LEF/Liberty 종류는 다음과 같다.

| 종류 | 예 |
| --- | --- |
| tech LEF | `asap7/lef/asap7_tech_1x_201209.lef` |
| stdcell LEF | `asap7sc7p5t_28_L/R/SL_1x_220121a.lef` |
| Liberty | `asap7sc7p5t_*_FF_nldm_*.lib` |
| RC Tcl | `asap7/setRC.tcl` |

## SRAM 포함 design

일부 design은 SRAM macro가 있어 SRAM LEF/Liberty도 읽는다.

| Design | SRAM file |
| --- | --- |
| `ariane` | `sram_asap7_16x256_1rw` |
| `nvdla_c` | `sram_asap7_64x256_1rw` |
| `nvdla_p` | `sram_asap7_64x256_1rw` |

`aes_cipher_top`, `jpeg_encoder`는 현재 setup 기준 SRAM macro library를 추가로 읽지 않는다.

## 수정 시 주의점

`lib_setup.tcl`은 보통 수정하지 않는다. library 구성이 baseline 평가 조건의 일부이기 때문이다.

`design_setup.tcl`에서 contestant output 경로만 바꾸는 것이 일반적인 사용 방식이다. 경로가 잘못되면 OpenROAD가 DEF/Verilog를 읽지 못하거나 baseline 파일을 다시 평가하게 된다.
