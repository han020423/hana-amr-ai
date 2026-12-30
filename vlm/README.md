# vlm (ROS 2 패키지 vlm_bridge)

IPC 쪽과 젯슨 쪽이 같은 패키지. 빌드 때 이 폴더 경로를 `project_root.txt`로 기록하고, 실행은 이 폴더의 코드·설정·모델을 씀.

| 폴더 | 내용 |
|---|---|
| `launch/` | `ipc.launch.py`, `jetson.launch.py`, `camera.launch.py`(모두 `vlm.launch.py`를 부름) |
| `scripts/` | 실행 노드: `ipc_vlm.py`, `event_translator.py`, `event_forwarder.py`, `jetson_vlm.py`, `jetson_objects.py`, `jetson_situation.py`, `jetson_llm.py`, `jetson_thermal.py` |
| `src/` | 질문 글, 답 해석, 막힘 이벤트, 화면 그리기, 물체 나누기 |
| `config/` | `ipc_vlm.json`(주소·도메인·모델 경로·판단 기준), `jetson_objects.yaml`(물체 노드) |
| `packaging/ipc/` | IPC 설치 `setup_ipc.sh`, 터미널 환경 `scripts/ipc_env.bash` |
| `tools/acs_mock/` | 가짜 ACS 서버 |
| `models/` | 모델 기록 json만(파일 없음) |
| `tests/` | 단위 시험(`python3 -m pytest tests`) |

- `scripts/run_video_vlm.py`와 `data/` 두 파일은 젯슨 2B 작업자가 시작할 때 읽음(`jetson_vlm.py`). 지우면 2B가 안 뜸
- `scripts/ipc_env.bash`는 `packaging/ipc/scripts/ipc_env.bash`와 같은 파일. 묶음 실행(`amr_ai_bringup`)이 `<vlm 폴더>/scripts/ipc_env.bash`를 부름

설치·실행·토픽은 [../docs](../docs).
