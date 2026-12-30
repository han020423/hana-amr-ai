# 로봇별 값

| 항목 | AMR-02 (HA-AMR-002 컨베이어형) | AMR-01 (HA-AMR-001 리프트형) |
|---|---|---|
| 컴퓨터 이름 | hana-amr-02 | hana-amr-01 |
| IPC 주소 | 192.168.0.250 (지금 IPC, 묶음 실행 기본값). 새 IPC 192.168.0.63(`ipc_addr:=` 필요) | 코드에 없음 |
| 젯슨 주소 | 192.168.0.26 (묶음 실행 기본값) | 코드에 없음 |
| ROS 도메인 | 61 | 31 |
| 카메라 | 지금 제어 카메라 프로그램(8091), `camera:=control` | 주행 카메라 노드, `camera:=driving` |
| 카메라 회전 | 0 | `camera_rotate_deg:=180` (뒤집어 단 카메라) |
| 객체탐지 설정 | `vision_conveyor.yaml` (카메라 높이 0.71m, 각도 0°) | `vision.yaml` (카메라 높이 0.35m, 각도 −5°) |
| 상태 안내 설정 | `status_voice_amr02.yaml`, `lift_present` false | `status_voice_amr01.yaml`, `lift_present` true |
| ACS 기체 번호 | HA-AMR-002 | HA-AMR-001 |

- 객체탐지 설정은 컴퓨터 이름으로 자동 선택. 카메라 장착 높이·각도는 켤 때 바닥을 보고 다시 추정(`obstacle_auto_mount`)
- 카메라 높이·각도 값은 추정 전·실패 때 쓰는 값

## AMR-02

```bash
ros2 launch amr_ai_bringup amr02_ai.launch.py                       # 지금 방식
ros2 launch amr_ai_bringup amr02_ai.launch.py camera:=driving        # 주행 카메라 노드로 바꾼 뒤
```

- 통신: 제어는 Cyclone(자기 PC 안만). AI는 Fast DDS. 상태 안내 launch는 제어 토픽도 받는 Fast DDS 설정 파일을 켤 때 만듦(`~/.ros/ai_status_voice/fastdds_ai_status_voice.xml`)
- 다리 노드는 주행 카메라 토픽(Cyclone)을 자기 Fast DDS 설정으로 받음(받는 버퍼 4MB)
- 주행 프로그램(hana-amr-lift)으로 통합하면 그쪽 도메인에 `domain:=`을 맞춤. 주행 저장소 기준 도메인 31, Cyclone(lo 전용). AMR-02에서 이 조합으로 돌린 기록 없음(12/29 시험은 도메인 61)
- `camera:=driving` 전에 보정값 파일 필요: 제어 카메라 프로그램이 켜진 상태에서 `amr_camera_bridge/tools/save_amr02_calibration.py`, 또는 카메라가 비었을 때 `read_orbbec_calibration.py --robot AMR-02`

## AMR-01

```bash
ros2 launch amr_ai_bringup amr02_ai.launch.py camera:=driving domain:=31 camera_rotate_deg:=180 \
  serial:=HA-AMR-001 ipc_addr:=<IPC 주소> jetson:=<젯슨 주소>
```

- 묶음 실행 파일 이름은 amr02지만 인자로 AMR-01에도 씀
- 묶음 실행은 상태 안내 설정을 넘기지 않음. 그대로 켜면 상태 안내가 `status_voice_amr02.yaml`(리프트 없음)로 뜸
- AMR-01 상태 안내는 [run.md](run.md)의 하나씩 켜기로 켬: `ai_status_voice.launch.py config:=<share>/config/status_voice_amr01.yaml lift_present:=true domain_id:=31 ...`
- 보정값: 주행 카메라 프로그램을 끈 상태에서 `read_orbbec_calibration.py --robot AMR-01`
- 패키지 안 `config/calibration/amr01_driving_repo_8c84fa1.json`은 주행 저장소 보정 파일 사본. 어느 카메라 값인지 모름. AMR-01에서 다시 뽑아야 함
- AMR-01에서 AI를 돌려 본 기록 없음

## 카메라 펌웨어

| 로봇 | 펌웨어 | 깊이 필터 |
|---|---|---|
| AMR-02 | 1.4.60 | FalsePositiveFilter 없음, 3단계 |
| AMR-01 | 1.8.10 (주행 명세) | 4단계 |

IPC의 pyorbbecsdk2(2.1.3)와 ROS libOrbbecSDK(2.9.3)가 충돌함. 주행 카메라 노드를 IPC에서 켤 때 `LD_LIBRARY_PATH`에 pyorbbecsdk 폴더를 먼저 둠.
