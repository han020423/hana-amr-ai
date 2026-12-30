# 젯슨

고급형의 젯슨 쪽. VLM(Qwen3-VL-2B·4B), 물체 노드(FastSAM·DINOv2), 상태 안내 LLM(Qwen3-1.7B)을 `vlm_bridge jetson.launch.py` 하나로 켬.
코드는 `vlm/`(scripts/jetson_*.py, launch/jetson.launch.py), 메시지는 `ros_ws/src/amr_vision_msgs`·`amr_llm_msgs`.

## 장비와 버전

2026-12-30 시험 젯슨(.20)·로봇 젯슨(.26)에서 읽은 값. 두 대 같음.

| 항목 | 값 |
|---|---|
| 장비 | Jetson Orin NX 16GB (Seeed reComputer J401), 메모리 15GB, 저장 NVMe |
| 이미지 | Seeed `mfi_recomputer-orin-nx-16g-j401-7.2.0-39.2.0-2026-08-28` |
| L4T / JetPack | R39.2.0 / 7.2-b187 |
| 우분투 / 커널 | 24.04.4 / 6.8.12-1021-tegra |
| CUDA / cuDNN / TensorRT | 13.2.1 / 9.20.0.46 / 10.16.2.10 |
| 시스템 파이썬 | 3.12.3. cv2 4.8.0(nvidia-opencv), numpy 1.26.4, scipy 1.11.4, tensorrt 10.16.2.10(python3-libnvinfer) |
| ROS | Jazzy, apt(ros2-apt-source), ros-jazzy 패키지 207개([ros_pkgs.txt](ros_pkgs.txt)), ros-base 0.11.0, Fast DDS·Cyclone 둘 다 |
| Edge-LLM 환경 | `vlm/.venv-edgellm`(python3.12 venv, `--system-site-packages`), tensorrt-edgellm 0.11.0(PyPI wheel, cp312 manylinux_2_39_aarch64) |
| 영상용 cv2 | `vlm/.cache/video/python`에 opencv-python 4.11.0.86 (추론 자식만 PYTHONPATH로 씀) |
| 전원 모드 | 40W (nvpmodel mode 4), `nvpmodel.service` 켜짐 |
| jetson_clocks | 서비스 없음. 쓰지 않음 |
| 모두 켠 뒤 남는 메모리 | 약 2.1GB (12/18 .20) |

- 두 젯슨 계정·홈이 다름: .26 `hana`, .20 `hana02`
- .20은 12/18 같은 이미지로 다시 플래시한 뒤 .26 폴더를 복사해 맞춤

## 이 폴더

| 파일 | 하는 일 | sudo |
|---|---|---|
| `install_ros_jazzy.sh` | ROS Jazzy 207개 + colcon + python3.12-venv. GPU 패키지가 바뀌거나 지워지는 계획이면 멈춤 | 필요(사용자가 실행) |
| `ros_pkgs.txt` | .26에 깔린 ros-jazzy 패키지 목록 | — |
| `setup_venv.sh` | `.venv-edgellm`, `.cache/video/python` 만들고 불러오기 확인 | 안 씀 |
| `get_models.sh` | Releases에서 젯슨 모델 받기(sha256 확인, 4B 조각 합침) | 안 씀 |
| `build_engines.sh` | FastSAM·DINOv2 ONNX → TensorRT FP16 `.plan` | 안 씀 |
| `build_ros.sh` | vlm_bridge + 메시지 2개를 `vlm/ros2_install`에 빌드 | 안 씀 |
| `run.sh` | VLM + LLM 켜기 | 안 씀 |

## 처음부터 세우는 순서

새 젯슨에 이 순서 전체를 해 본 적은 없음. 단계마다 .20·.26에서 쓴 명령과 같음.

| 순서 | 할 일 | 명령 |
|---|---|---|
| 1 | 플래시 | 위 Seeed 이미지. 12/18 .20: 개발 PC WSL Ubuntu-22.04에서 `l4t_initrd_flash.sh --flash-only --massflash 1 --network usb0`, 젯슨은 `sudo reboot --force forced-recovery`, usbipd로 APX(0955:7323) 연결. 이미지 받는 곳 확인 안 됨 |
| 2 | 전원 모드 | `sudo nvpmodel -m 4` (40W) |
| 3 | 저장소 | `git clone https://github.com/han020423/hana-amr-ai.git ~/hana-amr-ai` |
| 4 | ROS | `sudo bash ~/hana-amr-ai/jetson/install_ros_jazzy.sh` |
| 5 | 파이썬 환경 | `bash ~/hana-amr-ai/jetson/setup_venv.sh` (wheel 약 447MB 받음) |
| 6 | 모델 | `bash ~/hana-amr-ai/jetson/get_models.sh` (약 5GB 받음) |
| 7 | 물체 노드 엔진 | `bash ~/hana-amr-ai/jetson/build_engines.sh` |
| 8 | 빌드 | `bash ~/hana-amr-ai/jetson/build_ros.sh` |
| 9 | 실행 | `bash ~/hana-amr-ai/jetson/run.sh <IPC 주소>` |

- VLM 폴더는 저장소의 `vlm`(`~/hana-amr-ai/vlm`). 다른 곳이면 각 스크립트 첫 인자 또는 `VLM_DIR`, `get_models.sh --vlm`
- LLM 모델은 `~/amr_status_llm/models/Qwen3-1.7B_int4_awq`, 엔진은 `~/amr_status_llm/engines`(launch 기본값). 바꾸면 `get_models.sh --llm`과 launch `llm_model:=`·`llm_engines:=`
- 처음 켤 때 Edge-LLM 엔진을 만듦(아래). 1.7B는 약 3~4분(기록). 2B·4B 시간은 확인 안 됨
- 준비되면 `MODEL_READY`, 4B는 `SITUATION_READY`. 12/18 .20(엔진 있음): 11.1초, 14.2초

## 모델과 엔진

| 모델 | 받는 곳(Releases 키) | 위치 | 엔진 |
|---|---|---|---|
| Qwen3-VL-2B INT4 AWQ | `qwen3vl2b` | `vlm/models/qwen3vl2b_int4_awq_128` | Edge-LLM, `vlm/models/edgellm` |
| Qwen3-VL-4B INT4 AWQ | `qwen3vl4b` (2조각) | `vlm/models/qwen3vl4b_int4_awq_128_512` | Edge-LLM, `vlm/models/edgellm` |
| FastSAM-s, DINOv2-S ONNX | `sam_dino_onnx` | `vlm/models/jetson_sam_dino_20261102` | TensorRT `.plan`, 같은 폴더 |
| Qwen3-1.7B INT4 AWQ | `qwen3_1.7b` | `~/amr_status_llm/models/Qwen3-1.7B_int4_awq` | Edge-LLM, `~/amr_status_llm/engines` |

Edge-LLM 엔진
- `experimental.server.LLM(model=…, cache_dir=…)`가 엔진이 없으면 만들고 있으면 씀
- 위치: `<cache_dir>/engines/model-<모델 파일 내용 해시>/i4096-b1-kv4096-none-<설정 해시>/`(`llm.engine`, `visual/visual.engine`, 토크나이저)
- 키가 모델 내용 기준이라 모델 폴더 경로가 달라도 같은 엔진을 씀(.20이 .26 엔진 복사본을 그대로 씀)
- 크기: `vlm/models/edgellm` 119MB(엔진 3개, 그중 하나는 예전 원본 2B용), `~/amr_status_llm/engines` 26MB
- 2B·4B `cache_dir`은 `vlm/config/ipc_vlm.json`의 `jetson.engine_cache`

TensorRT `.plan` (11/02 .26 빌드 로그 첫 줄)

```bash
trtexec --onnx=fastsam_s.onnx --saveEngine=fastsam_s_fp16.plan --fp16 --skipInference
trtexec --onnx=dinov2_s.onnx --saveEngine=dinov2_s_fp16.plan --fp16 \
  --minShapes=image:1x3x224x224 --optShapes=image:4x3x224x224 --maxShapes=image:8x3x224x224 --skipInference
```

- `trtexec`는 `/usr/src/tensorrt/bin/trtexec`(JetPack)
- ONNX 해시는 `vlm/models/jetson_sam_dino_20261102/export.json`. `build_engines.sh`가 먼저 확인
- .20은 .26의 `.plan`을 복사해 씀. 켤 때 TensorRT 경고 "engine plan file across different models of devices" 2번(.26에서도 같은 횟수)

모델을 만든 방법은 [models/README.md](../models/README.md).

## 실행

```bash
bash ~/hana-amr-ai/jetson/run.sh 192.168.0.250                 # AMR-02 지금 IPC
bash ~/hana-amr-ai/jetson/run.sh 192.168.0.63                  # 새 IPC
bash ~/hana-amr-ai/jetson/run.sh 192.168.0.63 domain_id:=31    # 도메인을 바꿀 때
```

`run.sh`가 하는 것(로봇 젯슨 자동 시작과 같은 명령):

```bash
source /opt/ros/jazzy/setup.bash && source ~/hana-amr-ai/vlm/ros2_install/setup.bash
cd ~/hana-amr-ai/vlm
ros2 launch vlm_bridge jetson.launch.py situation_enable:=true llm_enable:=true peer:=<IPC 주소>
```

- 끄기: Ctrl+C 한 번. VLM은 최대 약 40초
- 켜는 순서: 젯슨 → IPC 묶음 실행

## 바꿀 설정

| 설정 | 바꾸는 곳 | 기본 |
|---|---|---|
| IPC 주소 | launch `peer:=` 또는 `vlm/config/ipc_vlm.json` `network.jetson_peer` | 설정 파일 값 192.168.0.10. 실제 IPC는 .250(AMR-02), .63(새 IPC) |
| ROS 도메인 | launch `domain_id:=` 또는 `network.domain_id` | 61. AMR-01 31 |
| 멈춤 질문 | launch `block_prompt:=`(scene/stop_fact/stop_fact2) 또는 `jetson.situation_block_prompt` | scene (12/29 결정: 멈춤 때도 평소 질문) |
| LLM 모델·엔진 | launch `llm_model:=`, `llm_engines:=` | `~/amr_status_llm/...` |
| 4B 끄기 / LLM 끄기 | `situation_enable:=false`, `llm_enable:=false` | jetson.launch 기본은 둘 다 끔, `run.sh`는 둘 다 켬 |

- 통신은 launch가 Fast DDS 설정을 직접 만듦. `run.sh`는 켜기 전에 다른 DDS 환경 변수를 지움
- 전체 인자: `ros2 launch vlm_bridge jetson.launch.py --show-args`

## 자동 시작

| 항목 | .26 | .20 |
|---|---|---|
| systemd AI 서비스 | 없음 | 없음 |
| GNOME 자동 시작 | `~/.config/autostart/amr02-terminals.desktop` → `~/amr_autostart/start_all.sh`가 터미널 창에서 위 launch | 등록 안 함 |
| 자동 로그인 | 꺼짐 | 확인 안 됨 |
| `firmware-path.service` (GPU 펌웨어 경로를 `/usr/lib/firmware`로) | 있음, 켜짐 | 없음. 없이 12/18 시험 통과 |

- `~/amr_autostart`는 IPC 창(라이다·모터·ACS 등)과 같이 묶인 묶음이라 이 저장소에 넣지 않음
- `firmware-path.service`가 필요한 경우는 확인 안 됨

## 예전 방식

`ros_ws/src/amr_status_voice/tools/jetson/amr_status_llm/`(TCP 39511 LLM 서버, start/stop/status)는 예전 연결 방식. 지금 상태 안내 설정(`llm.backend: ros_action`)은 launch `llm_enable:=true`의 `jetson_llm.py`를 씀. `~/amr_status_llm` 폴더는 모델·엔진 위치로만 씀.

## 확인 안 됨

- 이 저장소 순서로 새 젯슨을 처음부터 세운 기록 없음
- `setup_venv.sh`의 `pip check` 결과(예전 기록에 명령만 있음)
- 2B·4B Edge-LLM 엔진을 새로 만드는 시간
- Seeed 이미지 받는 곳
