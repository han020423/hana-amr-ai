# 토픽

이름은 코드·설정 기본값. 도메인은 [robots.md](robots.md).

## 카메라 (다리 노드가 냄)

| 토픽 | 종류 | 받는 쪽 |
|---|---|---|
| `/camera/color/image_raw`, `/camera/depth/image_raw` | sensor_msgs/Image | 객체탐지, VLM IPC (`camera:=control`) |
| `/camera/color/camera_info`, `/camera/depth/camera_info` | sensor_msgs/CameraInfo | 같음 |
| `/ai/camera/color/image_raw`, `/ai/camera/depth/image_raw`(16UC1 mm, 컬러 시점) | sensor_msgs/Image | 같음 (`camera:=driving`) |
| `/ai/camera/color/camera_info`, `/ai/camera/depth/camera_info` | sensor_msgs/CameraInfo | 같음 |
| `/ai/camera/status` | diagnostic_msgs/DiagnosticArray | 확인용 |

`camera:=driving`에서 다리 노드가 받는 주행 카메라 토픽: `/camera/color/image_raw/compressed`, `/camera/depth/image_raw`(32FC1 m, 깊이 시점), `/camera/registered_color/camera_info`(깊이 내부값), `/camera/color/camera_info`(있으면).

## 객체탐지 (amr_vision이 냄)

| 토픽 | 종류 | 받는 쪽 |
|---|---|---|
| `/amr/vision/detections` | vision_msgs/Detection2DArray | 상태 안내, VLM IPC |
| `/amr/vision/objects` | amr_vision_msgs/TrackedObjectArray | 확인용 |
| `/amr/vision/objects3d` | vision_msgs/Detection3DArray | VLM IPC (화면) |
| `/amr/vision/object_labels` | sensor_msgs/Image 16UC1 | VLM IPC |
| `/amr/vision/path_block` | amr_vision_msgs/PathBlock | VLM IPC (`block_trigger:=path_block`일 때 이벤트) |
| `/amr/vision/floor_plane` | std_msgs/String (JSON) | VLM IPC |
| `/amr/vision/walls` | vision_msgs/Detection3DArray | VLM IPC |
| `/amr/vision/status` | diagnostic_msgs/DiagnosticArray | 확인용 |
| `/amr/vision/image_annotated` | sensor_msgs/Image | 확인용 |

서비스: `/amr/vision/floor/recalibrate`(std_srvs/Trigger, 카메라 장착값 다시 찾기).
받는 것: 카메라 토픽, `/vlm_live/object_hints`(amr_vision_msgs/ObjectHintArray, 젯슨 물체 노드 결과).

## VLM (접두사 `/vlm_live`)

| 토픽 | 방향 | 내용 |
|---|---|---|
| `/vlm_live/image/compressed`, `/vlm_live/depth/compressed`, `/vlm_live/camera_info` | IPC → 젯슨 | 영상·깊이 |
| `/vlm_live/detections`, `/vlm_live/floor_plane`, `/vlm_live/walls`, `/vlm_live/object_labels` | IPC → 젯슨 | 객체탐지 결과 중계 |
| `/vlm_live/registry` | IPC → 젯슨 | 등록 갤러리 사진 묶음 |
| `/vlm_live/path_block` | IPC → 젯슨 | 막힘 상태(정지 신호로 만든 것, 5Hz) |
| `/vlm_live/block_context` | IPC → 젯슨 | 정지 종류·앞뒤·거리 (`block_prompt` stop_fact 계열에서 씀) |
| `/vlm_live/result`, `/vlm_live/status` | 젯슨 → IPC | 2B 결과·상태 (JSON) |
| `/vlm_live/objects`, `/vlm_live/object_hints` | 젯슨 → IPC | 물체 노드 결과 |
| `/vlm_live/situation`, `/vlm_live/situation_status` | 젯슨 → IPC | 4B 판단·상태 |
| `/vlm_live/situation_ko` | IPC | 4B 칸 한국어(화면용) |
| `/vlm_live/event` | IPC | 정지·이상 이벤트 (JSON) |
| `/vlm_live/event_ko` | IPC | 위 이벤트 + 한국어(`*_ko`). ACS 전송 노드가 받음 |
| `/vlm_live/acs_status` | IPC | ACS 연결·쌓인 수 (1초마다) |

VLM IPC가 받는 제어 토픽: `/amr/safety/deceleration_stopped`, `/amr/safety/emergency_stopped`(std_msgs/Bool, True = 실제로 멈춤).

## 상태 안내 (amr_status_voice가 냄)

| 토픽 | 종류 | 내용 |
|---|---|---|
| `/amr/voice/text` | std_msgs/String (JSON) | 주변 안내. `text`(영어), `text_ko`, `kind`, `priority` |
| `/amr/voice/text_plain`, `/amr/voice/text_plain_ko` | std_msgs/String | 같은 문장, 글만 |
| `/amr/voice/cancel` | std_msgs/String | 로봇이 움직이면 말하던 장애물 정지 문장 끊기 |
| `/amr/status/text` | std_msgs/String (JSON) | 관제 상태 문장 |
| `/amr/status/summary` | std_msgs/String (JSON) | 구간 요약(도착 때, 이동 중 5분마다) |

- 받는 토픽은 제어·주행 쪽 약 65개(위치·경로·바퀴·정지 신호·라이다·`/diagnostics`·`/rosout`·`/amr/acs_drive_command`·`/amr/vision/detections` 등). 목록: [CONTROL_HANDOFF.md](../ros_ws/src/amr_status_voice/CONTROL_HANDOFF.md) 2절, 코드 `engine_v6/v5/inputs5.py`
- AMR-02 실제 이름에 맞춘 바꾸기·끄기: `status_voice_amr02.yaml`의 `topics.remap`·`topics.disable`
- LLM: 액션 `/amr/llm/generate_text`(amr_llm_msgs/action/GenerateText, 젯슨 jetson_llm이 받음)
- JSON 칸 설명: [CONTROL_HANDOFF.md](../ros_ws/src/amr_status_voice/CONTROL_HANDOFF.md) 1절

## 음성 (amr_voice_tts)

| 토픽 | 방향 | 내용 |
|---|---|---|
| `/amr/voice/text` | 받음 | `text_ko`·`priority`로 소리 냄 |
| `/amr/voice/cancel` | 받음 | 말하던 것 끊기 |
| `/amr/voice/speaking` | 냄 (std_msgs/Bool) | 말하는 동안 True |
