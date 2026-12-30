# 모델 목록

모델 파일은 저장소에 없음. GitHub Releases [`models-20261230`](https://github.com/han020423/hana-amr-ai/releases/tag/models-20261230)에 둠.

```bash
bash models/get_models.sh ipc       # IPC 모델 전부
bash models/get_models.sh jetson    # 젯슨 모델 전부
bash models/get_models.sh --only yolo_epoch22,yolo_coco
bash models/get_models.sh --list
```

- 받은 파일마다 `models/SHA256SUMS`, 합친 묶음은 `models/release.tsv`의 sha256으로 확인한 뒤 풂. 다르면 멈춤
- 이미 있는 폴더는 건너뜀. 바꾸려면 `--force`(기존 폴더는 `<폴더>.bak_<시각>`으로 옮김)
- 설치 위치 바꾸기: `--vlm`, `--voice`, `--rag`, `--llm`. 받은 파일 두는 곳 `--cache`(기본 `~/.cache/hana-amr-ai/models-20261230`)
- 필요: curl, sha256sum, python3. sudo 안 씀
- ft4는 `ipc` 전부 받기에 안 들어감. `--only ft4`

## 파일

| 키 | Releases 파일 | 묶음 크기 | 풀린 크기 | 장비 | 넣는 위치 |
|---|---|---|---|---|---|
| `yolo_epoch22` | `yolo_epoch22_int8_openvino.tar.gz` | 8.0MiB | 9.9MB | IPC | `ros_ws/src/amr_vision/models/epoch22_int8_openvino_model/` |
| `yolo_coco` | `yolo11s_coco_int8_openvino.tar.gz` | 7.6MiB | 9.9MB | IPC | `ros_ws/src/amr_vision/models/yolo11s_coco_int8_openvino_model/` |
| `ft2` | `quickmt_en_ko_ft2_20261119.tar.gz` | 167.5MiB | 190MB | IPC | `<VLM>/models/quickmt_en_ko_ft2_20261119/` |
| `ft3` | `quickmt_en_ko_voice_ft3_20261214.tar.gz` | 167.5MiB | 190MB | IPC | `~/ai_status_voice/models/quickmt_en_ko_voice_ft3_20261214/` |
| `ft4` | `quickmt_en_ko_voice_ft4_20261222.tar.gz` | 167.5MiB | 190MB | (설정에서 안 씀) | `~/ai_status_voice/models/quickmt_en_ko_voice_ft4_20261222/` |
| `melo_kr_ov` | `tts_melo_kr_ov.tar.gz` | 257.5MiB | 283MB | IPC | `~/ai_status_voice/tts/melo_kr_ov/` |
| `melo_src` | `tts_melo_src.tar.gz` | 5.4MiB | 22MB | IPC | `~/ai_status_voice/tts/melo_src/` |
| `tts_pylib` | `tts_pylib_cp312_x86_64.tar.gz` | 56.5MiB | 218MB | IPC | `~/ai_status_voice/tts/pylib/` |
| `nltk_data` | `tts_nltk_data.tar.gz` | 1.7MiB | 4.6MB | IPC | `~/ai_status_voice/tts/nltk_data/` |
| `dinov2_ipc` | `dinov2_small_openvino.tar.gz` | 78.1MiB | 85MB | IPC | `~/rag_test/dinov2_small/` |
| `gallery` | `gallery_dinov2_cam_clean.tar.gz` | 96.2MiB | 97MB | IPC | `~/rag_test/gallery_dinov2_cam_clean/` |
| `qwen3vl2b` | `qwen3vl2b_int4_awq_128.tar.gz` | 1639.8MiB | 2.1GB | 젯슨 | `<VLM>/models/qwen3vl2b_int4_awq_128/` |
| `qwen3vl4b` | `qwen3vl4b_int4_awq_128_512.tar.gz.part00`, `.part01` | 1900.0 + 800.3MiB | 3.4GB | 젯슨 | `<VLM>/models/qwen3vl4b_int4_awq_128_512/` |
| `sam_dino_onnx` | `jetson_sam_dino_onnx_20261102.tar.gz` | 126.0MiB | 141MB | 젯슨 | `<VLM>/models/jetson_sam_dino_20261102/` |
| `qwen3_1.7b` | `qwen3_1.7b_int4_awq.tar.gz` | 1041.2MiB | 1.3GB | 젯슨 | `~/amr_status_llm/models/Qwen3-1.7B_int4_awq/` |

- `<VLM>`: 기본 저장소의 `vlm`. AMR-02 IPC 지금 설치본은 `~/Desktop/amr/vlm`
- sha256은 [SHA256SUMS](SHA256SUMS)(올린 파일)와 [release.tsv](release.tsv)(합친 묶음)
- 4B 합친 묶음 sha256: `29b35ce98ee9eb807ede456a23c219a6116339fd1d6e9f88601db62df3cce009`
- ft2 묶음은 `vlm/packaging/ipc/setup_ipc.sh`도 같은 파일을 받음(묶음 안 파일 7개가 `source_record.json`과 같아야 함)
- `tts_pylib`은 개발 PC venv에서 36개 배포판만 모은 것(cp312 x86_64). numpy·openvino·scipy는 IPC 것을 씀. requirements 파일은 없음
- `gallery`는 사무실에서 찍은 사진(뒤에 사람이 작게 보이는 사진 있음). EXIF 없음
- 객체탐지 모델을 넣은 뒤에는 객체탐지 ws를 다시 빌드

손으로 받기(스크립트 없이):

```bash
T=https://github.com/han020423/hana-amr-ai/releases/download/models-20261230
curl -fLO $T/yolo_epoch22_int8_openvino.tar.gz && sha256sum yolo_epoch22_int8_openvino.tar.gz   # SHA256SUMS와 비교
tar -xzf yolo_epoch22_int8_openvino.tar.gz -C ~/hana-amr-ai/ros_ws/src/amr_vision/models/
# 4B: 두 조각을 받아 합친 뒤 풂
cat qwen3vl4b_int4_awq_128_512.tar.gz.part00 qwen3vl4b_int4_awq_128_512.tar.gz.part01 > qwen3vl4b_int4_awq_128_512.tar.gz
```

## 하는 일

| 모델 | 도는 곳 | 하는 일 | 설정상 경로 |
|---|---|---|---|
| YOLO11s 자체 학습 epoch22 INT8 OpenVINO (5종: AMR, cart, forklift, palletjack, person) | IPC CPU | 물체 찾기 | `ros_ws/src/amr_vision/models/epoch22_int8_openvino_model/` |
| YOLO11s COCO INT8 OpenVINO | IPC CPU | 사람만 씀. epoch22 사람과 WBF로 합침 | `ros_ws/src/amr_vision/models/yolo11s_coco_int8_openvino_model/` |
| MeloTTS 한국어 OpenVINO FP16 | IPC CPU | 안내 문장을 소리로 | `~/ai_status_voice/tts/melo_kr_ov` |
| quickmt 영→한 ft3 | IPC CPU | 상태 안내 LLM 문장 번역 | `~/ai_status_voice/models/quickmt_en_ko_voice_ft3_20261214` |
| quickmt 영→한 ft4 | (설정에서 안 씀) | ft3 + 모터 문장 | — |
| quickmt 영→한 ft2 | IPC CPU | VLM 설명 번역 | `vlm/models/quickmt_en_ko_ft2_20261119/` |
| Qwen3-VL-2B INT4 AWQ | 젯슨 | 이름 없는 물체 분류 | `vlm/models/qwen3vl2b_int4_awq_128/`, 엔진 `vlm/models/edgellm/` |
| Qwen3-VL-4B INT4 AWQ | 젯슨 | 정지 설명, 이상 알림 | `vlm/models/qwen3vl4b_int4_awq_128_512/`, 엔진 `vlm/models/edgellm/` |
| FastSAM-s FP16 TensorRT | 젯슨 | 물체 나누기 | `vlm/models/jetson_sam_dino_20261102/fastsam_s_fp16.plan` |
| DINOv2-S/14 FP16 TensorRT | 젯슨 | 등록 물체 비교 | `vlm/models/jetson_sam_dino_20261102/dinov2_s_fp16.plan` |
| DINOv2-S/14 OpenVINO | IPC (지금 꺼 둠) | 등록 물체 비교 | `~/rag_test/dinov2_small` |
| Qwen3-1.7B INT4 AWQ | 젯슨 | 안내·관제 문장, 구간 요약 | `~/amr_status_llm/models/Qwen3-1.7B_int4_awq`, 엔진 `~/amr_status_llm/engines` |
| 등록 갤러리 `gallery_dinov2_cam_clean` (데이터) | IPC가 젯슨으로 보냄 | 등록 물체 our_amr, kiosk, black_chair. 다시 만들 수 없음 | `~/rag_test/gallery_dinov2_cam_clean` |

## 올리지 않은 것

| 무엇 | 이유 | 만드는 법 |
|---|---|---|
| 젯슨 TensorRT `.plan` (FastSAM 26MB, DINOv2 50MB) | 장비·TensorRT 버전마다 다시 만듦 | `jetson/build_engines.sh` |
| Edge-LLM 엔진 (2B·4B·1.7B) | 같음 | 처음 켤 때 자동([jetson/README.md](../jetson/README.md)) |
| `.venv-edgellm`, TensorRT·JetPack 라이브러리 | NVIDIA 배포물 | `jetson/setup_venv.sh`, JetPack 이미지 |
| 원본 16비트 모델(`qwen3vl4b_source_*` 등) | 원본은 Hugging Face에서 받음 | 아래 표 |

## 원본과 만드는 법

| 모델 | 원본 | 만드는 법 |
|---|---|---|
| YOLO epoch22 | 자체 학습 `epoch22.pt`(76MB, 예전 amr_detection 저장소 `models/`) | NNCF PTQ INT8, 보정 1,000장. 스크립트는 예전 저장소 `scripts/quantize_openvino.py` |
| YOLO COCO | Ultralytics `yolo11s.pt` | 예전 저장소 `scripts/quantize_coco_person_openvino.py` |
| quickmt ft2·ft3·ft4 | `quickmt/quickmt-en-ko` @a32fa395 | 문장 쌍 추가 학습. ft2는 4B 설명 문장 1,425개, ft3는 상태 안내 문장 1,320쌍, ft4는 1,452쌍. 기록: `vlm/models/quickmt_en_ko_ft2_20261119/source_record.json`, ft3·ft4 묶음 안 `source_record.json`·`README.md` |
| Qwen3-VL-2B | `Qwen/Qwen3-VL-2B-Instruct` @89644892 | TensorRT-Edge-LLM 0.11.0 `tensorrt_edgellm.scripts.quantize llm --quantization int4_awq --image_dataset mmmu --num_samples 128`(개발 PC RTX 5070 Ti, modelopt 0.45.0). 기록: `vlm/models/qwen3vl2b_int4_awq_128/quantization_record.json`. 다시 하면 결과가 바이트 단위로 같지 않을 수 있음 |
| Qwen3-VL-4B | 원본 폴더 이름 `qwen3vl4b_source_ebb281ec` | 만든 기록 없음 |
| FastSAM-s(젯슨) | `FastSAM-s.pt` | ONNX(torch 2.9.1+cu128) → 젯슨 `trtexec --fp16`. 해시: `vlm/models/jetson_sam_dino_20261102/export.json` |
| DINOv2(젯슨) | `facebook/dinov2-small` @ed25f3a | ONNX(torch 2.13.0+cu130) → 젯슨 `trtexec --fp16`, 입력 1~8장 224×224 |
| DINOv2(IPC) | `facebook/dinov2-small` @ed25f3a | OpenVINO FP32 변환. 기록: `vlm/models/dinov2_small/model_lock.json`, 묶음 안 `conversion.json` |
| MeloTTS | MeloTTS-Korean, BERT `kykim/bert-kor-base` 1~10층 | OpenVINO FP16 변환. 예전 저장소 `experiments/voice_status/tts_openvino/convert.py` |
| Qwen3-1.7B | `Qwen3-1.7B`(개발 PC 폴더, 리비전 기록 없음) | 11/30 개발 PC INT4 AWQ(modelopt 0.45.0, 보정 `abisee/cnn_dailymail` 128개). 기록: 묶음 안 `c30_quantize_record.json`. model.safetensors는 개발 PC·.26 같음(sha256 `985d76f8…`) |

라이선스·출처: [THIRD_PARTY.md](../THIRD_PARTY.md).
