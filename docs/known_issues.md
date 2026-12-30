# 알려진 문제와 남은 일

2026-12-30 기준.

## 설치·실행

| 항목 | 내용 |
|---|---|
| 지금 IPC 설치본 | AMR-02 IPC는 예전 저장소(amr_detection, vlm)에서 설치됨. 이 저장소로 바꿔 설치한 적 없음 |
| 설치 스크립트 | `deploy/ipc_amr02`는 모델이 깃에 있는 예전 저장소 기준. 이 저장소에서는 묶음 만들기가 멈춤([deploy/README.md](../deploy/README.md)) |
| 젯슨 폴더 | 지금 젯슨 두 대는 깃이 아닌 복사본. 처음부터 세우는 순서는 [jetson/README.md](../jetson/README.md)에 적었지만 새 젯슨에 처음부터 해 본 적 없음. 4B 만든 기록, 1.7B 원본 리비전 기록 없음 |
| 번역 패키지 경로 | 상태 안내 `translate_pylib` 기본값이 옛 폴더 `~/hana-vlm-integration/2_vlm_IPC/.pylib/translate`. 묶음 실행은 이 값을 넘기지 않음 |
| AMR-01 | 묶음 실행이 상태 안내 설정(`status_voice_amr02.yaml`)을 넘기지 않음. AMR-01에서 AI를 돌려 본 기록 없음 |
| 주행 통합 | `camera:=driving`은 AMR-02 실제 카메라로 도메인 61에서만 시험. 도메인 31·주행 프로그램 전체와 같이 돌린 기록 없음 |
| 카메라 토픽 이름 | 제어 카메라 프로그램이 12/23부터 원본 토픽(`/camera/depth/image_raw` 등)도 냄. `camera:=control` 다리 노드 출력과 이름이 겹칠 수 있음(확인 안 됨) |
| 젯슨 없이 | 젯슨을 끈 채 처음부터 끝까지 돌린 확인 없음 |

## 새 IPC(.63)

12/30 새 IPC에 이 저장소로 설치하고 `camera:=driving domain:=31`로 켤 때 나온 것([run.md](run.md)).

| 항목 | 내용 |
|---|---|
| 정지 신호 | 새 IPC(.63)는 아직 제어와 통합 전이라 `/amr/safety/*_stopped`가 없음. 통합되면 들어옴. 그전에는 VLM 정지 알림 안 나감. 묶음 실행은 VLM을 `block_trigger:=stop`으로 고정(인자로 못 바꿈) |
| 상태 안내 통신 | 상태 안내 통신 설정은 127.0.0.1 참가자 인덱스 0~95만 찾음(`ai_status_voice.launch.py` `MAX_INDEX = 95`, AMR-02 제어 Cyclone 값). 주행 Cyclone은 120까지 씀. 96~120 참가자의 토픽은 못 받을 수 있음(확인 안 됨) |
| 카메라 보정값 | 주행 카메라 노드가 `/camera/color/camera_info`를 내지 않음. 다리 노드는 보정값 파일(`~/.config/amr_camera_bridge/camera_calibration.json`)이 있어야 깊이를 컬러에 맞춤 |
| `~/.bashrc` | VLM 환경 줄이 터미널 전체 통신 설정을 바꿔 `bash -ic`로 켜지는 주행 설정이 바뀜. 새 IPC에는 넣지 않음. 12/30부터 `setup_ipc.sh` 기본이 안 넣기 |
| 묶음 실행 기본값 | `ipc_addr`(192.168.0.250), `vision_ws`, `vlm_dir` 기본값이 AMR-02 .250 설치 기준. 새 IPC는 셋 다 줘야 함 |
| CPU 경합 | 주행(SLAM·자율주행)과 AI가 같은 IPC에서 돎. 객체탐지 CPU(추론 스레드 12개)가 600%를 넘고 CPU 대기 압력 27%, 처리 약 4.3장/초. 객체탐지를 GPU로(`vision_device:=intel:gpu`) 옮기는 것으로 대응. GPU로 켠 실제 운행 결과는 아직 없음 |
| TTS 메모리 | 켤 때 미리 만들 문장 때문에 3~4분 CPU를 많이 쓰고, 그 뒤 메모리 약 4.5GB를 계속 차지함 |
| 카메라 USB | 카메라가 USB 2.0(480M)으로 붙고, 12/30에 세 번 빠졌다 다시 붙음. 같은 날 IPC가 두 번 멈춘 것도 그 직후였음(원인 확정 안 됨) |

## 기능

| 항목 | 내용 |
|---|---|
| 멈춤 질문 | 12/29 평소 질문(`block_prompt` scene)으로 바꾸기로 함. 설정 `jetson.situation_block_prompt`는 아직 `stop_fact` |
| VLM 설명 번역 | ft2·ft3 모두 VLM 문장에서 뜻이 깨지는 경우가 있음(12/29 비교). VLM 문장으로 추가 학습은 안 함 |
| 4B 설명 | 뒤 두 칸에 "움직임 없음" 류 반복, 앞 AMR을 못 알아보는 경우 있음 |
| 번역 모델 ft4 | 만들어 둠(모터 문장 더 학습). 설정은 ft3 그대로 |
| 상태 안내 | 막힌 쪽 키를 누르고 0.3초 안에 풀리면 안내가 잠깐 시작됨. 그대로 두기로 함 |
| 뒤 라이다 경고 | 진단 경고 원인 확인 안 됨. 경고 이름만으로 원인을 정하지 않음 |
| 배터리·리프트 토픽 | 상태 안내 설계의 `/amr/battery`·`/amr/lift_state`는 가칭. AMR-02 설정에서는 꺼 둠 |
| 등록 물체 | IPC 등록 비교는 꺼 둠(`registry_enable: false`). 젯슨이 함. 갤러리는 Releases `gallery` |

## 남은 일

- 관제 LLM 문장을 ACS로 보내기: 정지 문장은 막힘 알림에 칸 추가, 고장·경고·요약은 새 종류로 보내는 안. ACS 담당 회신 대기
- 멈춤 질문 설정을 scene으로 바꿔 로봇 젯슨에 적용
- AMR-01 설치와 보정값 뽑기
- 주행 프로그램 통합 뒤 `camera:=driving`으로 전환하고 같이 돌려 보기

## 시험이 건너뛰는 것

| 시험 | 이유 |
|---|---|
| amr_status_voice `test_engine_copy`·`test_convert_roundtrip`·`test_options_1207` 일부 | 예전 저장소의 실험 폴더와 비교하는 시험. 이 저장소에는 실험 폴더가 없어 건너뜀 |
| amr_status_voice `test_translate` 일부, vlm `test_event_translator` 일부 | 번역 모델 없음 |
| vlm `test_acs_schema`·`test_rmw_select`·`test_stop_block` 일부 | 예전 저장소 git 기록의 코드와 비교. 이 저장소에는 그 기록이 없음 |
