# 지금 AMR-02 IPC 설치 스크립트

12/21~12/29 AMR-02 IPC 설치에 쓴 스크립트. 예전 저장소 amr_detection(모델이 깃 LFS에 있음) 기준.

| 파일 | 하는 일 |
|---|---|
| `ipc_amr02/make_bundle.sh` | 개발 PC: 커밋에서 IPC에 필요한 패키지만 tar.gz 묶음으로 |
| `ipc_amr02/ipc_ai_install.sh` | IPC: `check`(읽기만) / `install` / `rollback [백업폴더]` |

```bash
bash deploy/ipc_amr02/make_bundle.sh                       # → dist/ipc_amr02/amr_ai_ipc_<날짜>_<커밋>.tar.gz
# IPC에서
tar xzf amr_ai_ipc_<날짜>_<커밋>.tar.gz
bash amr_ai_ipc_<날짜>_<커밋>/deploy/ipc_amr02/ipc_ai_install.sh check
bash amr_ai_ipc_<날짜>_<커밋>/deploy/ipc_amr02/ipc_ai_install.sh install   # AI 노드를 끈 뒤
```

## install이 하는 일

1. 묶음 sha256 확인
2. AI 프로세스가 돌면 멈춤(제어 프로세스는 건드리지 않음)
3. 객체탐지: IPC의 `~/Desktop/amr/amr_detection` 저장소를 묶음 커밋으로 checkout(origin, 안 되면 묶음 안 git bundle)
4. 상태 안내: 묶음 패키지를 `~/ai_status_voice_ws/src`에 복사
5. 예전 build·install·log는 `~/ai_deploy_backup/<날짜_시각>/`로 옮김
6. 두 ws 빌드, 설치 뒤 확인(설정 값, import, 한글 글꼴, Pillow, 자동 설정 선택)

- sudo 안 씀. 제어 폴더·VLM·젯슨·`~/.bashrc`·번역·음성 모델은 안 건드림
- 경로는 환경변수로 바꿈: `AI_VOICE_WS`, `AI_VISION_WS`, `AI_DET_REPO`, `AI_BACKUP_ROOT`

## 이 저장소에서 쓸 때

- 이 저장소는 모델을 깃에 넣지 않음. 모델 없는 묶음으로 install하면 IPC 저장소 checkout 때 객체탐지 모델이 지워질 수 있어서, `make_bundle.sh`는 모델이 없으면 멈추게 바꿔 둠
- 그래서 이 저장소에서는 묶음을 만들 수 없음. 새 IPC는 [docs/install.md](../docs/install.md)의 직접 설치로 함
- 예전 저장소로 만든 묶음은 그대로 씀. `check`는 읽기만 함
- VLM은 이 스크립트가 바꾸지 않음. VLM은 `vlm/packaging/ipc/setup_ipc.sh`
