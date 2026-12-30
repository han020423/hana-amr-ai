# 구성

## 장비

| 장비 | 하는 일 | 통신 |
|---|---|---|
| IPC (Ubuntu 24.04, ROS 2 Jazzy) | 카메라 영상 받기, 객체탐지, 상태 안내·음성, VLM IPC 쪽(화면·이벤트·ACS 전송) | 제어·주행과 같은 PC. AI는 Fast DDS |
| 젯슨 Orin NX 16GB (JetPack 7.2) | VLM 2B·4B, 물체 노드(FastSAM·DINOv2), LLM 1.7B | IPC와 이더넷, Fast DDS 상대 주소 지정 |
| 카메라 Gemini 335L | 컬러·깊이 | 제어 카메라 프로그램 또는 주행 카메라 노드가 엶. AI는 직접 열지 않음 |

## IPC 노드

`amr_ai_bringup amr02_ai.launch.py`가 아래 묶음을 차례로 켬(묶음마다 통신 설정 따로).

| 순서 | 묶음 | 패키지 | 하는 일 |
|---|---|---|---|
| 1 | 다리 노드 | amr_camera_bridge | 제어 카메라 프로그램(8091) 또는 주행 카메라 토픽을 받아 AI용 영상 토픽으로 냄 |
| 2 | 객체탐지 | amr_vision | YOLO11s 두 개(자체 5종 + COCO, 사람은 WBF로 합침), 깊이 장애물, 막힘 판정, 추적 |
| 2 | 가짜 ACS | vlm `tools/acs_mock` | 시험용 ACS 서버(`acs:=mock`일 때만) |
| 3 | VLM IPC 쪽 | vlm_bridge `ipc_vlm.py` 외 | 영상·깊이·물체를 젯슨으로 보냄, 정지 이벤트, 번역(quickmt ft2), ACS 전송 |
| 4 | 상태 안내·음성 | amr_status_voice, amr_voice_tts | 제어·주행 토픽으로 주변 안내·관제 문장, MeloTTS로 소리 |
| 5 | 녹화 | ros2 bag | `record:=true`일 때만 |

상태 안내의 `amr_status_voice/engine_v6/`(v2~v23 폴더)는 옛 판 모음이 아님. 실행 엔진이 판마다 앞 판 파일을 불러 쓰는 구조(예: `core.py`가 v8·v9·v23을, `engine6`이 v4를 부름). import를 따라가 보면 24개 파일이 모두 불러짐. 하나라도 빼면 노드가 안 뜸. 이 폴더는 고치지 않는 복사본.

## 젯슨 노드

`vlm_bridge jetson.launch.py`.

| 노드 | 켜는 인자 | 하는 일 |
|---|---|---|
| jetson_vlm | 늘 켬 | Qwen3-VL-2B. 이름 없는 물체 분류 |
| jetson_objects | `objects_enable`(jetson.launch 기본 true) | FastSAM·DINOv2. 물체 나누기·합치기·등록 이름 |
| jetson_situation | `situation_enable:=true` | Qwen3-VL-4B. 3장 사진으로 정상/이상, 정지 설명 |
| jetson_llm | `llm_enable:=true` | Qwen3-1.7B. 상태 안내 문장(ROS 2 액션) |
| jetson_thermal | `thermal_enable`(기본 true) | 온도·팬·전력 기록 |

## 흐름

```
카메라 → (제어 8091 / 주행 카메라 토픽) → 다리 노드 → /camera/* 또는 /ai/camera/*
   → 객체탐지 → /amr/vision/*  → 상태 안내 → /amr/voice/*, /amr/status/* → 음성 노드 → 스피커
                               → VLM IPC → /vlm_live/* ↔ 젯슨 → /vlm_live/event → 번역 → ACS
제어 정지 신호 /amr/safety/*_stopped → VLM IPC 정지 이벤트
```

토픽 표는 [topics.md](topics.md).

## 젯슨이 없을 때

| 기능 | 젯슨이 없으면 |
|---|---|
| 정지 설명 | 정지 알림과 사진만 감 |
| 이상 알림 | 없음 |
| 등록 물체 이름 | "장애물"로 나옴 |
| 이름 없는 물체 분류 | "장애물"로 나옴 |
| LLM 문장 | 같은 내용을 정해진 문장으로 말함 |

- 상태 안내 노드는 LLM 액션이 없으면 틀 문장으로 계속 냄. 액션이 다시 뜨면 LLM 문장으로 돌아옴
- 젯슨을 끈 채로 처음부터 끝까지 돌려 본 확인은 없음
- 등록 물체 이름은 설정(`registry_enable`)으로 IPC에서도 돌릴 수 있음. 최근 IPC만으로 돌린 기록 없음

## 카메라

| 방식 | 인자 | 받는 곳 | 상태 |
|---|---|---|---|
| 제어 카메라 프로그램 | `camera:=control`(기본) | 제어 8091 `/pair` → `/camera/*` | AMR-02 지금 방식 |
| 주행 카메라 노드 | `camera:=driving` | 주행 `depth_camera.py` 토픽 → 다리 노드가 컬러 시점 mm로 바꿈 → `/ai/camera/*` | AMR-02 실제 카메라로 12/29 시험(거리 차이 −11~+7cm) |

`camera:=driving`의 보정값 파일은 `~/.config/amr_camera_bridge/camera_calibration.json`. 만드는 도구는 `amr_camera_bridge/tools/`(AMR-02 `save_amr02_calibration.py`, AMR-01 `read_orbbec_calibration.py`).
