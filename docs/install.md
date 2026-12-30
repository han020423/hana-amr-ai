# 설치

빌드·파일 교체는 제어·주행을 멈춘 상태에서 함. 모델 파일은 따로 받음([models/README.md](../models/README.md)).

## 지금 AMR-02 IPC 설치 위치

| 무엇 | 위치 | 설치 방식 |
|---|---|---|
| 객체탐지 ws (amr_vision_msgs, amr_vision, amr_camera_bridge, amr_ai_bringup) | `~/Desktop/amr/amr_vision_int8_wbf_rag_ws` | `src`가 깃 저장소 `ros_ws/src`를 가리킴, `--symlink-install` |
| 상태 안내 ws (amr_llm_msgs, amr_status_voice, amr_voice_tts) | `~/ai_status_voice_ws` | 패키지 복사, 일반 빌드 |
| VLM | `~/Desktop/amr/vlm` | 저장소 파일 + `setup_ipc.sh` |
| 번역 모델(상태 안내) | `~/ai_status_voice/models/quickmt_en_ko_voice_ft3_20261214` | 복사 |
| 음성 모델·소스·파이썬 패키지 | `~/ai_status_voice/tts/{melo_kr_ov,melo_src,pylib}` | 복사 |
| 등록 갤러리·DINOv2 | `~/rag_test/{gallery_dinov2_cam_clean,dinov2_small}` | 복사 |

지금 IPC 갱신은 [deploy/README.md](../deploy/README.md)의 스크립트로 함. 아래는 새 IPC에 이 저장소로 처음 설치하는 순서.

## IPC 새로 설치

저장소를 IPC에 받음(예: `~/hana-amr-ai`).

1. 객체탐지

```bash
cp -r <모델>/epoch22_int8_openvino_model <모델>/yolo11s_coco_int8_openvino_model ~/hana-amr-ai/ros_ws/src/amr_vision/models/
bash ~/hana-amr-ai/ros_ws/install.sh          # apt·pip 설치, ~/amr_vision_int8_wbf_rag_ws에 amr_vision_msgs·amr_vision 빌드
cd ~/amr_vision_int8_wbf_rag_ws
ln -s ~/hana-amr-ai/ros_ws/src/amr_camera_bridge ~/hana-amr-ai/ros_ws/src/amr_ai_bringup src/
source /opt/ros/jazzy/setup.bash
colcon build --symlink-install --packages-select amr_vision_msgs amr_vision amr_camera_bridge amr_ai_bringup \
  --cmake-args -DPython3_EXECUTABLE=/usr/bin/python3
```

- `install.sh`는 Ubuntu 24.04 x86_64, ROS Jazzy, 인터넷, sudo 필요
- ws 이름은 `install.sh` 안의 값(`~/amr_vision_int8_wbf_rag_ws`). 묶음 실행 기본값(`~/Desktop/amr/...`)과 다르면 `vision_ws:=`로 줌
- 모델을 넣거나 바꾸면 다시 빌드
- `camera:=driving`을 쓰면 numba 설치 권장(없으면 numpy로 돎, CPU 약 4배)

2. 상태 안내·음성

```bash
mkdir -p ~/ai_status_voice_ws/src
cp -r ~/hana-amr-ai/ros_ws/src/{amr_llm_msgs,amr_status_voice,amr_voice_tts} ~/ai_status_voice_ws/src/
cd ~/ai_status_voice_ws && source /opt/ros/jazzy/setup.bash
colcon build --cmake-args -DPython3_EXECUTABLE=/usr/bin/python3
```

- 번역 모델·음성 모델은 위 표의 위치에 둠. 다른 곳이면 `ai_status_voice.launch.py`의 `translate_model`·`tts_model_dir`·`tts_melo_src`·`tts_pylib`
- 번역에 쓰는 ctranslate2·sentencepiece 폴더 기본값은 `~/hana-vlm-integration/2_vlm_IPC/.pylib/translate`. 묶음 실행은 이 인자를 넘기지 않으므로 새 IPC에서는 이 경로에 VLM의 `.pylib/translate`를 링크
- 음성 의존성 목록: [amr_voice_tts/README.md](../ros_ws/src/amr_voice_tts/README.md)
- 점검: `ros2 run amr_status_voice preflight`(읽기만). 자세한 순서: [amr_status_voice/INSTALL_AMR.md](../ros_ws/src/amr_status_voice/INSTALL_AMR.md)

3. VLM IPC 쪽

```bash
bash ~/hana-amr-ai/vlm/packaging/ipc/setup_ipc.sh <젯슨 주소>       # 처음. 갱신은 뒤에 --skip-packages
```

- apt 설치, `vlm/ros2_install`에 vlm_bridge 빌드, `~/.bashrc`에 VLM 환경 등록, `vlm/.pylib/translate`에 번역 패키지
- 번역 모델 `quickmt_en_ko_ft2_20261119`는 `vlm/.cache/ipc_setup/quickmt_en_ko_ft2_20261119.tar.gz`를 두고 다시 실행하면 해시 확인 뒤 `vlm/models/`에 풂. 없으면 영어만 감
- 묶음 실행에는 `vlm_dir:=~/hana-amr-ai/vlm`
- 객체탐지 ws `setup.bash`는 `~/.bashrc`에서 VLM 환경 줄보다 뒤에 둠

4. ACS 키

- 키 파일 `~/.config/vlm/acs_token`(chmod 600). 값은 저장소에 넣지 않음
- `acs:=real`이면 이 파일이 있을 때 씀. 다른 경로는 `acs_token_file:=`

## 젯슨

젯슨 VLM 폴더(지금 `~/Desktop/vlm`)는 깃이 아닌 복사본. 기존 젯슨(.26)에서 폴더째 복사해 새 젯슨(.20)을 맞춘 기록이 있음. 처음부터 만드는 절차는 이 저장소에 없음.

| 필요한 것 | 위치(vlm 폴더 기준) |
|---|---|
| Edge-LLM 파이썬 | `.venv-edgellm`(`requirements-edgellm.txt`: tensorrt-edgellm 0.11.0), `.cache/video/python` |
| 2B 모델·엔진 | `models/qwen3vl2b_int4_awq_128`, `models/edgellm` |
| 4B 모델 | `models/qwen3vl4b_int4_awq_128_512` |
| 물체 노드 엔진 | `models/jetson_sam_dino_20261102`(fastsam_s_fp16.plan, dinov2_s_fp16.plan) |
| LLM 1.7B | `~/amr_status_llm/models/Qwen3-1.7B_int4_awq`, 엔진 `~/amr_status_llm/engines` |

빌드(메시지 두 개를 같은 install에):

```bash
cd ~/Desktop/vlm && source /opt/ros/jazzy/setup.bash
colcon --log-base .cache/ros2_build_log build --base-paths . <amr_vision_msgs·amr_llm_msgs 폴더> \
  --packages-select amr_vision_msgs amr_llm_msgs vlm_bridge \
  --build-base .cache/ros2_build --install-base ros2_install --cmake-args -DPython3_EXECUTABLE=/usr/bin/python3
```

- ROS 설치 스크립트: `vlm/scripts/install_ros2_jazzy_native.sh`(sudo, GPU 패키지는 안 바꿈)
- 상대 IPC 주소: 설정 `config/ipc_vlm.json`의 `network.jetson_peer`(저장소 값 192.168.0.10) 또는 실행 때 `peer:=`
