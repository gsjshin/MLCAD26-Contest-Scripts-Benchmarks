# ASAP7 Files

## 역할

`asap7/`은 OpenROAD가 benchmark를 읽고 timing/power/routing 관련 평가를 수행하는 데 필요한 technology와 library 파일을 담는다. 참가자 입장에서는 회로를 평가하기 위한 공정/셀 라이브러리 reference data로 보면 된다.

## 구조

| 경로 | 내용 |
| --- | --- |
| `asap7/lef/` | technology LEF, standard-cell LEF, SRAM LEF |
| `asap7/lib/` | Liberty timing/power library |
| `asap7/setRC.tcl` | resistance/capacitance 관련 RC 설정 |
| `asap7/rcx_patterns.rules` | RC extraction pattern rule |
| `asap7/README.md` | ASAP7 관련 안내 |

## LEF

LEF는 physical layout 관점의 cell/technology 정보를 제공한다.

| 파일 종류 | 예 | 역할 |
| --- | --- | --- |
| tech LEF | `asap7_tech_1x_201209.lef` | layer, via, routing rule 같은 technology 정보 |
| stdcell LEF | `asap7sc7p5t_28_L/R/SL_1x_220121a.lef` | standard cell physical abstract |
| SRAM LEF | `sram_asap7_*_1rw.lef` | SRAM macro physical abstract |

## Liberty

Liberty `.lib` 파일은 timing, power, cell function 정보를 제공한다. `lib_setup.tcl`은 ASAP7의 LVT/RVT/SLVT, AO/OA/INVBUF/SEQ/SIMPLE 계열 Liberty를 읽는다.

SRAM이 있는 design은 SRAM Liberty도 추가로 읽는다.

## RC 설정

`setRC.tcl`은 OpenROAD flow에서 parasitic estimation을 위한 RC 설정으로 source된다.

`evaluation.tcl`에서는 design과 library를 읽은 뒤 다음 흐름으로 parasitic을 추정한다.

```tcl
source $rc_file
estimate_parasitics -placement
...
estimate_parasitics -global_routing
```

## 수정 여부

일반 참가자는 `asap7/` 파일을 수정하지 않는다. 이 파일들은 contest 평가 조건의 일부이므로, 바꾸면 baseline과 비교 가능한 환경이 깨질 수 있다.
