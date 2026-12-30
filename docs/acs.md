# ACS 연동

VLM IPC 쪽 `event_forwarder.py`가 `/vlm_live/event_ko`를 받아 HTTP POST(JSON)로 보냄. ACS는 사내 개발.

| 항목 | 값 |
|---|---|
| 주소 | 실행 인자 `acs_url`. 개발 ACS 주소는 `vlm/launch/vlm.launch.py`·`amr_ai_bringup/plan.py` 기본값 |
| 형식 | `acs_schema` 기본 `flat`(모든 종류가 같은 15개 키) |
| 인증 | `Authorization: Bearer <ACS_TOKEN>`. 키는 파일(`acs_token_file`, 예 `~/.config/vlm/acs_token`) 또는 환경변수 `ACS_TOKEN`. 로그·토픽에 쓰지 않음 |
| 기체 구분 | `manufacturer` HANA_AI, `serial_number` HA-AMR-001(리프트형) / HA-AMR-002(컨베이어형) |
| 받음 판정 | 2xx 응답 |
| 끊김 | 보내기 전 `results/acs_outbox`에 파일로 쌓음. 실패하면 순서대로 다시 보냄. 노드를 다시 켜도 남은 것부터 |

## 이벤트 종류

| 묶음 | `kind` | 언제 | 사진 |
|---|---|---|---|
| 정지 알림 | `blocked` | 제어 정지 신호 False → True | 있음 |
| | `still_blocked` | 정지가 이어지면 30초마다 | 없음 |
| | `cleared` | 두 정지 신호가 1초 넘게 False | 없음 |
| 정지 설명 | `blocked_detail` | 정지 뒤 4B 답이 오면(젯슨 필요) | 없음 |
| 이상 알림 | `abnormal` | 4B가 이상으로 본 장면. 같은 내용은 한 번 | 있음 |

- 정지 시작 신호는 `block_trigger:=stop`(제어 `/amr/safety/*_stopped`). 정지 신호가 없는 곳은 `block_trigger:=path_block`(객체탐지 막힘 판정 5초)
- 켤 때 이미 멈춰 있으면 그 정지는 이벤트를 내지 않음
- 사진은 화면과 같은 그림(이름 있는 물체만, 한글 이름)

## flat 형식 15개 키

| 키 | 내용 | ACS 화면 칸 |
|---|---|---|
| `schema_version` | 1 | |
| `manufacturer`, `serial_number` | 기체 구분 | |
| `kind`, `event_id`, `time`(시간대 포함 ISO 8601), `stamp_ns`, `delivery_id` | 종류·번호·시각 | |
| `see_ko` | 무엇이 보이나 | 관찰 내용 |
| `implication_ko` | 무엇을 해야 하나 | 판단·확인 필요 사항 |
| `situation_ko` | 지금 상황 | 상황 설명 |
| `expected` | `clears_soon` / `stays` / `unknown` | |
| `target` | `class_id`, `distance_m`(가장 가까운 막은 물체, 이상이면 4B 대상) | |
| `image_png_b64`, `image_raw_png_b64` | 그린 사진, 원본 사진 (`blocked`·`abnormal`만) | |

- 문장 칸은 한국어. 번역이 없으면 같은 칸의 영어
- 번역: `event_translator.py`, quickmt ft2(IPC CPU). 모델이 없으면 영어만 감
- 정지 번호 `path-<IPC 실행 번호>-<block_id>`, 이상 번호 `abn-<실행 번호>-<stamp_ns>`

## 뒤쪽 정지

정지 방향이 뒤면 설명 세 칸을 4B 답 대신 정해진 문장으로 바꿈. `expected`는 `unknown`. 끄려면 설정 `ipc.rear_stop_fixed_text: false`.

| 칸 | 한국어 | 영어 원문 |
|---|---|---|
| 관찰 내용 | 로봇 뒤 {d}m에 무언가 가까이 와서 멈췄습니다. | Something came within {d} m behind the robot and it stopped. |
| 판단·확인 필요 사항 | 로봇 뒤를 확인해 주세요. | Please check behind the robot. |
| 상황 설명 | 카메라가 앞만 비춰 원인은 사진에 보이지 않습니다. | The camera faces forward, so the cause is not in the picture. |

거리 `{d}`는 뒤 라이다 값(소수 한 자리). 거리를 모르면 "로봇 뒤에 무언가 가까이 와서 멈췄습니다."

## 시험

- 가짜 ACS: `python3 vlm/tools/acs_mock/server.py --port 18080 --out <폴더>`(브라우저 `http://127.0.0.1:18080/`). 묶음 실행 `acs:=mock`이 켬
- 파일 하나 보내 보기: `vlm/scripts/send_event_once.py`(기본은 보내지 않고 요약만, `--send`로 보냄)
