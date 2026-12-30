# hana-amr-ai

AMR(HA-AMR-001 리프트형, HA-AMR-002 컨베이어형)의 AI 쪽 프로그램.
카메라로 물체를 잡고 거리를 잼. 상태를 음성·관제 문장으로 알림. 멈춘 장면을 설명해 ACS로 보냄.

주행(SLAM·자율주행)과 제어(라이다·바퀴·제어 카메라 프로그램)는 이 저장소에 없음. AI는 그쪽 토픽을 받기만 함.

## 구성

| 구성 | 장비 | 하는 일 |
|---|---|---|
| 기본형 | IPC | 객체탐지(YOLO11s INT8), 주변 음성 안내(MeloTTS), 관제 문장(틀 문장), ACS 정지 알림(사진 포함) |
| 고급형 | IPC + 젯슨 | 기본형 + 정지 설명·이상 알림(Qwen3-VL-4B), 등록 물체 이름(DINOv2), 이름 없는 물체 분류(Qwen3-VL-2B), LLM 문장(Qwen3-1.7B) |

젯슨이 없을 때 동작은 [docs/architecture.md](docs/architecture.md).

## 폴더

```
hana-amr-ai/
├── ros_ws/src/      IPC ROS 2 패키지 7개 (객체탐지·다리 노드·상태 안내·음성·묶음 실행·메시지 2개)
├── ros_ws/install.sh  객체탐지 처음 설치
├── vlm/             VLM 패키지 vlm_bridge (IPC 쪽 + 젯슨 쪽, 젯슨 LLM 노드)
├── jetson/          젯슨 처음부터 세우기(ROS·파이썬 환경·엔진·빌드·실행 스크립트)
├── deploy/ipc_amr02/  지금 AMR-02 IPC 설치 스크립트
├── tests/           amr_vision 시험 (패키지 시험은 각 패키지 test/)
├── models/          모델 목록, 받기 스크립트 get_models.sh (파일은 Releases)
├── docs/            구성·설치·실행·토픽·ACS·로봇별 값·알려진 문제
└── THIRD_PARTY.md   모델 출처·라이선스
```

모델 받기: `bash models/get_models.sh ipc` / `bash models/get_models.sh jetson` (Releases [`models-20261230`](https://github.com/han020423/hana-amr-ai/releases/tag/models-20261230))

## 빠른 시작 (AMR-02 IPC, 설치가 끝난 상태)

```bash
ros2 launch amr_ai_bringup amr02_ai.launch.py              # 가짜 ACS, 화면 없음, 음성 켬
ros2 launch amr_ai_bringup amr02_ai.launch.py acs:=real    # 실제 ACS
```

젯슨(고급형):

```bash
bash jetson/run.sh <IPC 주소>     # = ros2 launch vlm_bridge jetson.launch.py situation_enable:=true llm_enable:=true peer:=<IPC 주소>
```

끄기는 Ctrl+C 한 번. 제어는 켜지도 끄지도 않음.

## 문서

| 문서 | 내용 |
|---|---|
| [docs/architecture.md](docs/architecture.md) | 노드 구성, 데이터 흐름, 젯슨 없을 때 |
| [docs/install.md](docs/install.md) | IPC·젯슨 설치, 모델 넣는 곳 |
| [jetson/README.md](jetson/README.md) | 젯슨 버전, 처음부터 세우는 순서, 엔진 |
| [docs/run.md](docs/run.md) | 실행 명령, 인자 |
| [docs/topics.md](docs/topics.md) | 토픽 이름·종류·내는 쪽·받는 쪽 |
| [docs/acs.md](docs/acs.md) | ACS 이벤트 종류와 칸 |
| [docs/robots.md](docs/robots.md) | AMR-01·AMR-02 값 |
| [docs/known_issues.md](docs/known_issues.md) | 알려진 문제, 남은 일 |
| [models/README.md](models/README.md) | 모델 목록, Releases 파일·sha256 |
| [THIRD_PARTY.md](THIRD_PARTY.md) | 모델 출처·라이선스 |
| [deploy/README.md](deploy/README.md) | 지금 IPC 설치 스크립트 |

패키지별 자세한 내용은 각 패키지 README(`ros_ws/src/*/README.md`).

이 저장소 라이선스는 미정. 모델 라이선스는 [THIRD_PARTY.md](THIRD_PARTY.md).
