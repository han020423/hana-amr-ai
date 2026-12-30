# 실행

## 순서

1. 제어·주행을 평소대로 켬(AI 몫 아님)
2. 젯슨: VLM 켬
3. IPC: AI 묶음 실행

```bash
# 젯슨 (자세히: jetson/README.md)
bash ~/hana-amr-ai/jetson/run.sh <IPC 주소>

# IPC
ros2 launch amr_ai_bringup amr02_ai.launch.py
```

- 젯슨은 `MODEL_READY`가 나오면 준비됨. LLM 노드는 VLM 준비 뒤에 시작
- IPC 화면에는 안내 문장, 꺼진 묶음 알림, 오류 줄만 나옴. 나머지는 `~/ai_logs/<시각>/<묶음>.log`, 켠 명령은 `plan.txt`
- 끄기: Ctrl+C 한 번. VLM은 최대 약 40초
- 묶음 실행을 켜는 터미널은 `source /opt/ros/jazzy/setup.bash`와 객체탐지 ws `install/setup.bash`만. 묶음마다 `ai_env.bash`가 자기 환경을 따로 불러서 `~/.bashrc`의 VLM 환경 줄이 필요 없음

## 새 IPC(.63)에서 쓴 명령

설치 위치·IPC 주소가 기본값과 달라서 `ipc_addr:=`, `vision_ws:=`, `vlm_dir:=`를 꼭 줌.

```bash
ros2 launch amr_ai_bringup amr02_ai.launch.py camera:=driving domain:=31 \
  vision_ws:=~/amr_vision_int8_wbf_rag_ws vlm_dir:=~/hana-amr-ai/vlm voice_ws:=~/ai_status_voice_ws \
  ipc_addr:=192.168.0.63 acs:=mock tts:=false vision_device:=intel:gpu
```

- 주행 카메라 토픽(도메인 31)을 다리 노드가 받아 `/ai/camera/*`로 냄
- `vision_device:=intel:gpu`: 객체탐지를 내장 GPU로. GPU 실행 환경이 깔려 있어야 함([install.md](install.md) "객체탐지 GPU")
- 보정값 파일 `~/.config/amr_camera_bridge/camera_calibration.json` 필요([install.md](install.md))
- 이 명령으로 생기는 문제: [known_issues.md](known_issues.md) "새 IPC(.63)"

## 묶음 실행 인자 (`amr02_ai.launch.py`)

| 인자 | 기본 | 뜻 |
|---|---|---|
| `camera` | control | control = 제어 8091 → `/camera/*` / driving = 주행 카메라 토픽 → 다리 노드 → `/ai/camera/*` |
| `domain` | 61 | ROS 도메인. 다리 노드·객체탐지·VLM·상태 안내·녹화가 같이 씀 |
| `camera_rotate_deg` | 0 | `camera:=driving`일 때 다리 노드 회전(0/180) |
| `calibration_file` | (비움) | `camera:=driving` 보정값 파일. 비우면 `~/.config/amr_camera_bridge/camera_calibration.json` |
| `vision_device` | intel:cpu | 객체탐지 추론 장치. intel:cpu / intel:gpu(내장 GPU) / intel:gpu.N / intel:npu. 두 YOLO 모델이 같이 감 |
| `acs` | mock | mock = 가짜 ACS(127.0.0.1:18080) / real = 실제 ACS / off |
| `acs_url` | (비움) | `acs:=real` 주소. 비우면 개발 ACS 주소(코드 기본값) |
| `acs_token_file` | (비움) | 키 파일 경로. 비우면 `~/.config/vlm/acs_token`이 있으면 그것 |
| `record` | false | ros2 bag 녹화(`~/bags/amr02_ai_<월일_시분초>`, 영상 제외, 주행 상태 글 토픽 포함) + 실행 폴더(`~/ai_logs/<시각>/`)에 상태 안내 기록 `status_voice_dump.jsonl`(끌 때 씀), TTS 기록 `tts.jsonl`, CPU 기록 `sysmon.jsonl`(2초마다) |
| `vlm_record` | false | VLM 사진·결과 저장 |
| `tts` | true | 음성 |
| `show_window` | false | 객체탐지 창·VLM 창 |
| `jetson` | 192.168.0.26 | 젯슨 주소 |
| `ipc_addr` | 192.168.0.250 | IPC 이더넷 주소(상태 안내 통신 설정). 새 IPC는 192.168.0.63 |
| `serial` | HA-AMR-002 | ACS 기체 번호 |
| `vision_ws` / `voice_ws` / `vlm_dir` | `~/Desktop/amr/amr_vision_int8_wbf_rag_ws` / `~/ai_status_voice_ws` / `~/Desktop/amr/vlm` | 설치 위치. 이 저장소로 새로 설치하면 `~/amr_vision_int8_wbf_rag_ws` / `~/ai_status_voice_ws` / `~/hana-amr-ai/vlm` |

- `record:=true` 기록으로 보는 것

  | 파일·토픽 | 내용 |
  |---|---|
  | bag `/amr/voice/text`, `/amr/status/text`·`summary`, `/amr/voice/speaking` | 낸 주변·관제 문장, 재생한 시각 |
  | bag `/amr/vision/detections`·`objects3d`·`path_block`·`status` | 찾은 물체, 막힘 판정, 처리 속도·버린 수 |
  | bag `/real_amr/saved_map/*_status`, `/real_amr/localization/*`, `/frontier/path_stop_*`, `/mapex/*` | 주행 단계·위치 추정·경로 정지. 주행 녹화는 다음 주행 때 지워져서 AI 녹화에 같이 남김 |
  | `status_voice_dump.jsonl` | 상태 안내 엔진이 판단한 상태·안내·LLM·경고·사건 전체. Ctrl+C로 끌 때 한 번 씀(갑자기 멈추면 안 남음) |
  | `tts.jsonl` | 안내마다 받음→소리 시작 ms, 캐시, 버림·끊김 |
  | `sysmon.jsonl` | 2초마다 전체 CPU, 프로세스별 순간 CPU %, CPU·메모리 대기 압력, 메모리, 온도, 새 커널 메시지(`kernel.dmesg_restrict=0`일 때). 매 줄 디스크에 바로 씀 |
- VLM은 `block_trigger:=stop`으로 고정됨(`/amr/safety/*_stopped`로 정지 알림). 인자로 바꿀 수 없음
- 로봇별 값은 [robots.md](robots.md)

## 하나씩 켜기 (문제 찾을 때)

`ai_env.bash`가 묶음별 환경을 불러옴. 터미널마다 하나씩, 그 터미널에서만 `source`.
`~/.bashrc`에 넣지 않음. 넣으면 주행이 `bash -ic`로 켜질 때 주행 통신 설정이 바뀜([install.md](install.md)).

```bash
E=<객체탐지 ws>/install/amr_ai_bringup/share/amr_ai_bringup/scripts/ai_env.bash
export AI_VISION_WS=<객체탐지 ws> AI_VLM_DIR=<VLM 폴더> AI_VOICE_WS=<상태 안내 ws> AI_ROS_DOMAIN_ID=<도메인>   # 기본값과 다를 때
source $E vision && ros2 launch amr_camera_bridge camera_bridge.launch.py nice:=10
source $E vision && nice -n 10 ros2 launch amr_vision vision.launch.py show_window:=false
source $E acs    && python3 tools/acs_mock/server.py --port 18080 --out ~/acs_mock_$(date +%Y%m%d)
source $E vlm    && nice -n 10 ros2 launch vlm_bridge ipc.launch.py camera_source:=ros block_trigger:=stop \
                    acs_serial_number:=HA-AMR-002 peer:=<젯슨 주소> acs_url:=http://127.0.0.1:18080/events headless:=true
source $E voice  && ros2 launch amr_status_voice ai_status_voice.launch.py ipc_addr:=<IPC 주소> jetson_peer:=<젯슨 주소> tts:=true
```

- 토픽만 볼 때: `source $E vision`(AI 토픽), `source $E voice_dds`(제어 토픽도 보임)
- `ai_env.bash`는 `<vlm_dir>/scripts/ipc_env.bash`를 부름
- 정지 신호(`/amr/safety/*_stopped`)가 없는 곳은 VLM을 `block_trigger:=path_block`으로 켬

## 패키지별 주요 인자

| launch | 인자 | 뜻 |
|---|---|---|
| `amr_vision vision.launch.py` | `params_file`, `camera_prefix`, `show_window`, `display_style` | 설정 파일은 컴퓨터 이름으로 고름(hana-amr-01 → `vision.yaml`, hana-amr-02 → `vision_conveyor.yaml`). `AMR_ROBOT=lift|conveyor`로 덮음 |
| `amr_camera_bridge camera_bridge.launch.py` | `source`(pair/mjpeg/driving_topics), `domain_id`, `rotate_deg`, `calibration_file`, `url` | 다리 노드 |
| `vlm_bridge ipc.launch.py` | `block_trigger`(stop/path_block), `camera_prefix`, `domain_id`, `peer`, `acs_url`, `acs_serial_number`, `acs_token_file`, `translate_ko`, `rmw` | 정지 신호가 없는 곳은 `block_trigger:=path_block` |
| `vlm_bridge jetson.launch.py` | `situation_enable`, `llm_enable`, `block_prompt`(scene/stop_fact/stop_fact2), `peer`, `domain_id` | `block_prompt`를 비우면 설정 `jetson.situation_block_prompt` |
| `vlm_bridge camera.launch.py` | `camera_rotation`(0/180) | VLM이 카메라를 직접 열 때만(제어·주행이 카메라를 쥐고 있으면 쓰지 않음) |
| `amr_status_voice ai_status_voice.launch.py` | `config`, `lift_present`, `domain_id`, `ipc_addr`, `jetson_peer`, `translate_model`, `tts` | 기본 설정은 `status_voice_amr02.yaml` |

전체 인자는 각 launch 파일의 설명(`ros2 launch <패키지> <파일> --show-args`).
