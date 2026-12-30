# 설치

빌드·파일 교체는 제어·주행을 멈춘 상태에서 함. 모델 파일은 Releases에서 받음([models/README.md](../models/README.md)).

## 설치 위치

| 무엇 | AMR-02 IPC(.250, 예전 저장소로 설치) | 새로 설치(이 저장소, 새 IPC .63 기준) |
|---|---|---|
| 저장소 | — | `~/hana-amr-ai` |
| 객체탐지 ws (amr_vision_msgs, amr_vision, amr_camera_bridge, amr_ai_bringup) | `~/Desktop/amr/amr_vision_int8_wbf_rag_ws` | `~/amr_vision_int8_wbf_rag_ws`(`install.sh` 값). `src`가 저장소 `ros_ws/src`를 가리킴, `--symlink-install` |
| 상태 안내 ws (amr_llm_msgs, amr_status_voice, amr_voice_tts) | `~/ai_status_voice_ws` | `~/ai_status_voice_ws`. 패키지 복사, 일반 빌드 |
| VLM | `~/Desktop/amr/vlm` | `~/hana-amr-ai/vlm`. 저장소 파일 + `setup_ipc.sh` |
| 번역 모델(VLM) ft2 | `~/Desktop/amr/vlm/models/quickmt_en_ko_ft2_20261119` | `~/hana-amr-ai/vlm/models/quickmt_en_ko_ft2_20261119` |
| 번역 모델(상태 안내) ft3 | `~/ai_status_voice/models/quickmt_en_ko_voice_ft3_20261214` | 같음 |
| 음성 모델·소스·파이썬 패키지·nltk 데이터 | `~/ai_status_voice/tts/{melo_kr_ov,melo_src,pylib,nltk_data}` | 같음 |
| 등록 갤러리·DINOv2 | `~/rag_test/{gallery_dinov2_cam_clean,dinov2_small}` | 같음 |
| `camera:=driving` 보정값 파일 | — | `~/.config/amr_camera_bridge/camera_calibration.json` |
| ACS 키 | `~/.config/vlm/acs_token` | 같음 |

- `nltk_data`는 `melo_src` 옆에 두면 음성 노드가 알아서 씀
- 지금 AMR-02 IPC 갱신은 [deploy/README.md](../deploy/README.md)의 스크립트로 함. 아래는 새 IPC에 이 저장소로 처음 설치하는 순서

## `~/.bashrc`에 넣지 않음

- VLM 환경(`vlm/scripts/ipc_env.bash`)은 `ROS_DOMAIN_ID=61`, `RMW_IMPLEMENTATION=rmw_fastrtps_cpp`, `ROS_AUTOMATIC_DISCOVERY_RANGE=LOCALHOST`, `ROS_STATIC_PEERS`, Fast DDS 프로필을 그 터미널 전체에 걺
- 주행이 `bash -ic`로 켜지는 PC(새 IPC)는 `~/.bashrc`를 읽으므로, 여기에 넣으면 주행 통신 설정이 바뀜
- `setup_ipc.sh`는 12/30부터 `~/.bashrc`를 바꾸지 않음(예전처럼 넣으려면 `--write-bashrc`). `install.sh`도 바꾸지 않음
- 묶음 실행(`amr02_ai.launch.py`)은 묶음마다 `bash -c 'source ai_env.bash <묶음>; exec …'`로 켜서 `~/.bashrc` 없이 돎
- 노드를 손으로 켤 때는 그 터미널에서만 `source`([run.md](run.md) 하나씩 켜기)

## IPC 새로 설치

Ubuntu 24.04 x86_64, ROS Jazzy, 인터넷. sudo가 필요한 단계(apt·udev·그룹)는 사용자가 실행.

```bash
git clone https://github.com/han020423/hana-amr-ai.git ~/hana-amr-ai
bash ~/hana-amr-ai/models/get_models.sh ipc      # 모델 받기(약 1.1GB), sudo 안 씀
```

### 1. 객체탐지

```bash
bash ~/hana-amr-ai/ros_ws/install.sh             # apt·udev(sudo) + pip + amr_vision_msgs·amr_vision 빌드
# 이미 깔린 PC: bash ~/hana-amr-ai/ros_ws/install.sh --skip-apt   (sudo 안 부름)
cd ~/amr_vision_int8_wbf_rag_ws
ln -s ~/hana-amr-ai/ros_ws/src/amr_camera_bridge ~/hana-amr-ai/ros_ws/src/amr_ai_bringup src/
source /opt/ros/jazzy/setup.bash
colcon build --symlink-install --packages-select amr_vision_msgs amr_vision amr_camera_bridge amr_ai_bringup \
  --cmake-args -DPython3_EXECUTABLE=/usr/bin/python3
```

| `install.sh` 옵션 | 뜻 |
|---|---|
| (없음) | apt·udev(sudo) + pip + 빌드 |
| `--skip-apt` | apt·udev 건너뜀. sudo 안 부름 |
| `--skip-pip` | pip 건너뜀. 버전 확인은 그대로 해서 다르면 멈춤 |

- ws 이름은 `install.sh` 안의 값(`~/amr_vision_int8_wbf_rag_ws`). 묶음 실행 기본값(`~/Desktop/amr/...`)과 달라서 묶음 실행에 `vision_ws:=`를 꼭 줌
- 등록 검색 모델은 `~/rag_test/dinov2_small`(설정 `embedding_model_path`). `install.sh`는 그 폴더가 있으면 열어서 확인함. AMR-02 설정은 IPC 등록 검색을 꺼 둠
- 모델을 넣거나 바꾸면 다시 빌드
- 설치 뒤 저장소 폴더를 옮기지 않음(ws `src`가 저장소를 가리킴)

`camera:=driving`을 쓸 때 더 할 것:

```bash
pip install --user --break-system-packages numba==0.60.0      # 없으면 numpy로 돎(CPU 약 4배)
```

- 보정값 파일 `~/.config/amr_camera_bridge/camera_calibration.json`이 필요함. 주행 카메라 노드가 `/camera/color/camera_info`를 내지 않음
- AMR-02: 제어 카메라 프로그램이 켜진 상태에서 `python3 ~/hana-amr-ai/ros_ws/src/amr_camera_bridge/tools/save_amr02_calibration.py`, 또는 카메라를 아무도 안 쓸 때 `read_orbbec_calibration.py --robot AMR-02`
- AMR-01: 주행 카메라 프로그램을 끈 상태에서 `read_orbbec_calibration.py --robot AMR-01`
- 다른 위치면 묶음 실행 `calibration_file:=`

객체탐지 GPU (선택, Intel 내장 GPU가 있는 IPC):

- 커널 드라이버(i915·xe)는 Ubuntu에 들어 있음. 사용자 쪽 GPU 실행 환경만 깔면 됨
- Ubuntu 24.04 기본 저장소 판(23.43)은 새 GPU(Arrow Lake 8086:7dd1)를 못 잡음. Intel 저장소 판(26.44)으로 깜

```bash
sudo add-apt-repository -y ppa:kobuk-team/intel-graphics
sudo apt-get update
sudo apt-get install intel-opencl-icd libze-intel-gpu1 libze1 clinfo
```

- 확인: `clinfo -l`에 Intel(R) Graphics, `python3 -c "import openvino as ov; print(ov.Core().available_devices)"`에 `GPU`
- 켜기: 묶음 실행 `vision_device:=intel:gpu`
- 12/30 새 IPC(Core Ultra 5 225H) 실측, 실제 사진 5장 × 40번: 한 장 추론 CPU 20.8·23.5ms → GPU 11.7·13.9ms(epoch22·COCO), 추론 프로세스 CPU 782·726% → 99%. 결과는 점수 차 0.05 안(기준선 근처 낮은 점수 1개만 빠짐). 사람·AMR이 나오는 장면 비교는 안 함

### 2. 상태 안내·음성

```bash
mkdir -p ~/ai_status_voice_ws/src
cp -r ~/hana-amr-ai/ros_ws/src/{amr_llm_msgs,amr_status_voice,amr_voice_tts} ~/ai_status_voice_ws/src/
cd ~/ai_status_voice_ws && source /opt/ros/jazzy/setup.bash
colcon build --cmake-args -DPython3_EXECUTABLE=/usr/bin/python3
```

- 번역 모델·음성 모델·`nltk_data`는 위 표의 위치(`get_models.sh ipc`가 넣음). 다른 곳이면 `ai_status_voice.launch.py`의 `translate_model`·`tts_model_dir`·`tts_melo_src`·`tts_pylib`
- 번역에 쓰는 ctranslate2·sentencepiece 폴더 기본값은 `~/hana-vlm-integration/2_vlm_IPC/.pylib/translate`. 묶음 실행은 이 인자를 넘기지 않으므로 새 IPC에서는 이 경로에 VLM의 `.pylib/translate`를 링크
- 음성 의존성 목록: [amr_voice_tts/README.md](../ros_ws/src/amr_voice_tts/README.md)
- 점검: `ros2 run amr_status_voice preflight`(읽기만)
- [amr_status_voice/INSTALL_AMR.md](../ros_ws/src/amr_status_voice/INSTALL_AMR.md)는 12/15 예전 저장소 기준 문서. ws 이름(`~/amr_status_voice_ws`)과 받는 곳(비공개 amr_detection)이 이 문서와 다름. 이름·위치는 이 문서를 따름

### 3. VLM IPC 쪽

```bash
bash ~/hana-amr-ai/vlm/packaging/ipc/setup_ipc.sh <젯슨 주소>                   # apt·udev·그룹(sudo) + 빌드
bash ~/hana-amr-ai/vlm/packaging/ipc/setup_ipc.sh <젯슨 주소> --skip-packages   # 패키지가 이미 깔린 PC(처음에도 됨), 갱신
```

- 하는 일: apt 설치(`--skip-packages`면 건너뜀), `vlm/ros2_install`에 vlm_bridge 빌드, `vlm/.pylib/translate`에 번역 패키지, `config/ipc_vlm.json`의 `network.ipc_peer`를 젯슨 주소로
- `~/.bashrc`는 바꾸지 않음(위 절)
- 번역 모델 ft2: 폴더에 파일 7개가 있고 해시가 `source_record.json`과 맞으면 그대로 씀(`get_models.sh ipc`가 넣은 것, 손으로 복사한 파일 7개 모두 통과). 없으면 Releases `models-20261230`에서 받음. 받지 못하면 영어만 감
- 묶음 실행에는 `vlm_dir:=~/hana-amr-ai/vlm`

### 4. ACS 키

- 키 파일 `~/.config/vlm/acs_token`(chmod 600). 값은 저장소에 넣지 않음
- `acs:=real`이면 이 파일이 있을 때 씀. 다른 경로는 `acs_token_file:=`

### 5. 새 IPC에서 묶음 실행

설치 위치와 IPC 주소가 묶음 실행 기본값(AMR-02 .250)과 달라서 `ipc_addr:=`, `vision_ws:=`, `vlm_dir:=`를 꼭 줌. 새 IPC(.63)에서 쓴 명령은 [run.md](run.md).

## 젯슨

처음부터 세우는 순서·버전·엔진: [jetson/README.md](../jetson/README.md).

| 필요한 것 | 위치(VLM 폴더 기준) | 만드는 곳 |
|---|---|---|
| Edge-LLM 파이썬 | `.venv-edgellm`(tensorrt-edgellm 0.11.0), `.cache/video/python`(opencv-python 4.11.0.86) | `jetson/setup_venv.sh` |
| 2B·4B 모델 | `models/qwen3vl2b_int4_awq_128`, `models/qwen3vl4b_int4_awq_128_512` | `jetson/get_models.sh` |
| 2B·4B 엔진 | `models/edgellm` | 처음 켤 때 자동 |
| 물체 노드 엔진 | `models/jetson_sam_dino_20261102`(fastsam_s_fp16.plan, dinov2_s_fp16.plan) | `jetson/build_engines.sh` |
| LLM 1.7B | `~/amr_status_llm/models/Qwen3-1.7B_int4_awq`, 엔진 `~/amr_status_llm/engines` | `jetson/get_models.sh`, 엔진은 처음 켤 때 자동 |
| ROS 빌드 | `ros2_install`(vlm_bridge, amr_vision_msgs, amr_llm_msgs) | `jetson/build_ros.sh` |

- 지금 로봇 젯슨(.26)·시험 젯슨(.20)의 VLM 폴더(`~/Desktop/vlm`)는 깃이 아닌 복사본
- 상대 IPC 주소: 실행 때 `peer:=` 또는 설정 `config/ipc_vlm.json`의 `network.jetson_peer`(저장소 값 192.168.0.10)
