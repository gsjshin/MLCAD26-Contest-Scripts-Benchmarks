# OpenROAD

## 역할

`OpenROAD/`는 contest 평가에 사용할 OpenROAD fork/submodule이다. 루트 README는 참가자에게 이 repo에 포함된 OpenROAD copy를 사용하라고 안내한다. contest evaluation과 최대한 같은 결과를 얻으려면 같은 OpenROAD version을 사용하는 것이 중요하다.

현재 submodule 상태는 `OpenROAD`가 `MLCAD26` branch head 기준이고, 내부 `third-party/abc`도 submodule로 연결되어 있다.

## 빌드 방법

루트 README 기준 local build 흐름은 다음과 같다.

```bash
git clone https://github.com/ASU-VDA-Lab/MLCAD26-Contest-Scripts-Benchmarks.git
cd MLCAD26-Contest-Scripts-Benchmarks
git submodule update --init --recursive
cd OpenROAD
git checkout MLCAD26
sudo ./etc/DependencyInstaller.sh -all
./etc/Build.sh
```

Docker image를 쓰는 방법도 제공된다.

```bash
docker pull tsjafri/mlcad2026:2026-03-24
docker run -it --name mlcad2026 --hostname MLCAD2026 \
  tsjafri/mlcad2026:2026-03-24 \
  /bin/bash -c "cd && cd MLCAD26-Contest-Scripts-Benchmarks/ && git pull && exec bash"
```

## 평가에서 쓰는 binary

`evaluation/eval.sh`는 다음 binary를 직접 호출한다.

```bash
/root/MLCAD26-Contest-Scripts-Benchmarks/OpenROAD/build/bin/openroad
```

따라서 local build를 했다면 이 경로에 binary가 있어야 한다.

## contest 관점에서 중요한 연결 지점

| 위치 | 의미 |
| --- | --- |
| `OpenROAD/build/bin/openroad` | evaluation flow 실행 binary |
| `OpenROAD/src/rsz` | resizer 관련 algorithm을 개선하려는 경우 관심 영역 |
| `OpenROAD/docs/` | OpenROAD 자체 문서 |
| `OpenROAD/test/` | OpenROAD 자체 테스트 자료 |

이 매뉴얼은 OpenROAD 내부 전체 구조를 해설하지 않는다. contest 사용자가 평가 flow를 실행하고, algorithm discovery를 위해 수정 후보 위치를 찾는 데 필요한 범위만 다룬다.

## 수정 시 주의점

OpenROAD source를 수정했다면 반드시 다시 build해야 한다. 이후 같은 `evaluation/eval.sh`를 실행하면 새 binary 기준으로 평가된다.

contest scoring은 OpenROAD 실행 결과 log에 의존하므로, report format을 바꾸는 수정은 `parse_log.py`가 metric을 못 읽게 만들 수 있다.
