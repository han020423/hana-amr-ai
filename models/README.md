# 모델 목록

모델 파일은 저장소에 없음. 외장 디스크 또는 사내 공유로 따로 넘김.
크기를 모르는 칸은 "확인 안 됨".

| 모델 | 도는 곳 | 하는 일 | 크기 | 설정상 경로 |
|---|---|---|---|---|
| YOLO11s 자체 학습 epoch22 INT8 OpenVINO (5종: AMR, cart, forklift, palletjack, person) | IPC CPU | 물체 찾기 | .bin 9.6MB + .xml 0.7MB | `ros_ws/src/amr_vision/models/epoch22_int8_openvino_model/` |
| YOLO11s COCO INT8 OpenVINO | IPC CPU | 사람만 씀. epoch22 사람과 WBF로 합침 | .bin 9.7MB + .xml 0.7MB | `ros_ws/src/amr_vision/models/yolo11s_coco_int8_openvino_model/` |
| MeloTTS 한국어 OpenVINO FP16 (`melo_kr_ov`) | IPC CPU | 안내 문장을 소리로 | 283MB | `~/ai_status_voice/tts/melo_kr_ov` |
| quickmt 영→한 ft3 (`quickmt_en_ko_voice_ft3_20261214`) | IPC CPU | 상태 안내 LLM 문장 번역 | 197MB(model.bin) | `~/ai_status_voice/models/quickmt_en_ko_voice_ft3_20261214` |
| quickmt 영→한 ft4 (`quickmt_en_ko_voice_ft4_20261222`) | (설정에서 안 씀) | ft3 + 모터 문장 | 197MB(model.bin) | — |
| quickmt 영→한 ft2 (`quickmt_en_ko_ft2_20261119`) | IPC CPU | VLM 설명 번역 | 197MB(model.bin) | `vlm/models/quickmt_en_ko_ft2_20261119/` |
| Qwen3-VL-2B INT4 AWQ (`qwen3vl2b_int4_awq_128`) | 젯슨 | 이름 없는 물체 분류 | 2.19GB(model.safetensors) | `vlm/models/qwen3vl2b_int4_awq_128/`, 엔진 `vlm/models/edgellm/` |
| Qwen3-VL-4B INT4 AWQ (`qwen3vl4b_int4_awq_128_512`) | 젯슨 | 정지 설명, 이상 알림 | 확인 안 됨 | `vlm/models/qwen3vl4b_int4_awq_128_512/` |
| FastSAM-s FP16 TensorRT (`fastsam_s_fp16.plan`) | 젯슨 | 물체 나누기 | 확인 안 됨 | `vlm/models/jetson_sam_dino_20261102/` |
| DINOv2-S/14 FP16 TensorRT (`dinov2_s_fp16.plan`) | 젯슨 | 등록 물체 비교 | 확인 안 됨 | `vlm/models/jetson_sam_dino_20261102/` |
| DINOv2-S/14 OpenVINO (`dinov2_small`) | IPC (지금 꺼 둠) | 등록 물체 비교 | 85MB | `~/rag_test/dinov2_small` |
| Qwen3-1.7B INT4 AWQ | 젯슨 | 안내·관제 문장, 구간 요약 | 확인 안 됨 | `~/amr_status_llm/models/Qwen3-1.7B_int4_awq`, 엔진 `~/amr_status_llm/engines` |

모델과 함께 넘길 데이터:

| 데이터 | 크기 | 경로 | 비고 |
|---|---|---|---|
| 등록 갤러리 `gallery_dinov2_cam_clean` | 97MB | `~/rag_test/gallery_dinov2_cam_clean` | 등록 물체 our_amr, kiosk, black_chair. 다시 만들 수 없음. IPC가 젯슨으로 보냄 |

## 원본과 만드는 법

| 모델 | 원본 | 만드는 법 |
|---|---|---|
| YOLO epoch22 | 자체 학습 `epoch22.pt`(76MB, 예전 amr_detection 저장소 `models/`) | NNCF PTQ INT8, 보정 1,000장. 스크립트는 예전 저장소 `scripts/quantize_openvino.py` |
| YOLO COCO | Ultralytics `yolo11s.pt` | 예전 저장소 `scripts/quantize_coco_person_openvino.py` |
| quickmt ft2·ft3·ft4 | `quickmt/quickmt-en-ko` @a32fa395 | 문장 쌍 추가 학습. ft2는 4B 설명 문장 1,425개, ft3는 상태 안내 문장 1,320쌍, ft4는 1,452쌍. 기록: `vlm/models/quickmt_en_ko_ft2_20261119/source_record.json` |
| Qwen3-VL-2B | `Qwen/Qwen3-VL-2B-Instruct` @89644892 | TensorRT-Edge-LLM 0.11.0 `tensorrt_edgellm.scripts.quantize llm --quantization int4_awq --image_dataset mmmu --num_samples 128`. 기록: `vlm/models/qwen3vl2b_int4_awq_128/quantization_record.json`. 다시 하면 결과가 바이트 단위로 같지 않을 수 있음 |
| Qwen3-VL-4B | 원본 폴더 이름 `qwen3vl4b_source_ebb281ec` | 만든 기록 없음 |
| FastSAM-s, DINOv2(젯슨) | FastSAM-s.pt, `facebook/dinov2-small` @ed25f3a | ONNX → 젯슨에서 TensorRT FP16. 해시: `vlm/models/jetson_sam_dino_20261102/export.json` |
| DINOv2(IPC) | `facebook/dinov2-small` @ed25f3a | OpenVINO FP32 변환. 기록: `vlm/models/dinov2_small/model_lock.json` |
| MeloTTS | MeloTTS-Korean, BERT `kykim/bert-kor-base` 1~10층 | OpenVINO FP16 변환. 예전 저장소 `experiments/voice_status/tts_openvino/convert.py` |
| Qwen3-1.7B | Qwen3-1.7B | 개발 PC에서 INT4 AWQ(11/30). 이 저장소에 기록 없음 |

- 젯슨 TensorRT 엔진(`.plan`, Edge-LLM 엔진)은 장비마다 다시 만들 수 있음. Edge-LLM 엔진은 처음 켤 때 자동으로 만듦
- 객체탐지 모델을 넣은 뒤에는 객체탐지 ws를 다시 빌드

## 라이선스 (원본 기준)

| 모델 | 라이선스 |
|---|---|
| YOLO11s, FastSAM-s(Ultralytics) | AGPL-3.0 |
| quickmt-en-ko | CC-BY-4.0 |
| DINOv2 | Apache-2.0 |
| Qwen3-VL-2B·4B, Qwen3-1.7B | Apache-2.0 (확인 안 됨, 원본 페이지 기준 확인 필요) |
| MeloTTS | MIT (확인 안 됨) |
| kykim/bert-kor-base | 확인 안 됨 |
