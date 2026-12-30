# 외부 모델·데이터 출처와 라이선스

이 저장소 자체 라이선스는 정하지 않음. 아래는 Releases `models-20261230`의 모델과 그 원본.
"확인"은 2026-12-30 원본 페이지(모델 카드 라이선스 태그 또는 LICENSE 파일)에서 본 것. 나머지는 "확인 안 됨".

## 모델

| Releases 파일 | 원본 | 원본 라이선스 | 확인 | 이 저장소에서 바꾼 것 |
|---|---|---|---|---|
| `yolo_epoch22_int8_openvino` | Ultralytics YOLO11s(github.com/ultralytics/ultralytics) | AGPL-3.0 | LICENSE 확인 | 자체 데이터로 학습한 가중치, OpenVINO INT8 양자화 |
| `yolo11s_coco_int8_openvino` | Ultralytics `yolo11s.pt` | AGPL-3.0 | LICENSE 확인 | OpenVINO INT8 양자화 |
| `jetson_sam_dino_onnx_20261102` 중 FastSAM-s | FastSAM(github.com/CASIA-LMC-Lab/FastSAM), 가중치 `FastSAM-s.pt`(Ultralytics assets) | AGPL-3.0 | LICENSE 확인 | ONNX 변환 |
| `jetson_sam_dino_onnx_20261102` 중 DINOv2, `dinov2_small_openvino` | `facebook/dinov2-small` @ed25f3a | Apache-2.0 | 모델 카드 태그 확인 | ONNX·OpenVINO 변환 |
| `quickmt_en_ko_ft2_20261119`, `quickmt_en_ko_voice_ft3_20261214`, `quickmt_en_ko_voice_ft4_20261222` | `quickmt/quickmt-en-ko` @a32fa395 | CC-BY-4.0 | 모델 카드 태그 확인 | 문장 쌍 추가 학습(ft2 1,425문장, ft3 1,320쌍, ft4 1,452쌍) |
| `qwen3vl2b_int4_awq_128` | `Qwen/Qwen3-VL-2B-Instruct` @89644892 | Apache-2.0 | 모델 카드 태그 확인(LICENSE 파일은 안 봄) | INT4 AWQ 양자화 |
| `qwen3vl4b_int4_awq_128_512` | `Qwen/Qwen3-VL-4B-Instruct`(리비전 기록 없음, 원본 폴더 `qwen3vl4b_source_ebb281ec`) | Apache-2.0 | 모델 카드 태그 확인(LICENSE 파일은 안 봄) | INT4 AWQ 양자화 |
| `qwen3_1.7b_int4_awq` | `Qwen/Qwen3-1.7B`(리비전 기록 없음) | Apache-2.0 | 모델 카드 태그 확인(LICENSE 파일은 안 봄) | INT4 AWQ 양자화 |
| `tts_melo_kr_ov` | `myshell-ai/MeloTTS-Korean` | MIT | 모델 카드 태그 확인 | OpenVINO FP16 변환 |
| `tts_melo_kr_ov` 중 BERT | `kykim/bert-kor-base`(1~10층) | 확인 안 됨(모델 카드에 라이선스 없음) | — | OpenVINO FP16 변환에 포함 |
| `tts_melo_src` | MeloTTS 코드(github.com/myshell-ai/MeloTTS) | MIT, "Copyright (c) 2024 MyShell.ai" | LICENSE 확인 | 확인 안 됨(개발 PC 복사본) |
| `tts_nltk_data` | CMU Pronouncing Dictionary 0.6(nltk_data `cmudict`) | 자체 문구: 연구·상업 사용 제한 없음, 출처 표시 요청 | nltk_data 목록 확인 | 없음 |
| `tts_pylib_cp312_x86_64` 중 python-mecab-ko-dic 2.1.1.post2 | PyPI `python-mecab-ko-dic` | Apache-2.0(파이썬 패키지). 안의 mecab-ko-dic 사전 라이선스는 확인 안 됨 | PyPI 확인 | 없음 |
| `tts_pylib_cp312_x86_64`의 나머지 35개 | PyPI 각 패키지(transformers, tokenizers, huggingface_hub, g2pkk, nltk, jamo, num2words, anyascii 등) | 패키지마다 다름. 확인 안 됨 | — | 없음 |
| `gallery_dinov2_cam_clean` | 자체 촬영 사진 34장 | 자체 | — | — |

## 보정 데이터(양자화에 씀, 배포 안 함)

| 데이터 | 쓴 곳 | 라이선스 | 확인 |
|---|---|---|---|
| `lmms-lab/MMMU` validation 128장 | Qwen3-VL-2B AWQ | 확인 안 됨(데이터 카드에 라이선스 없음) | — |
| `abisee/cnn_dailymail` 128개 | Qwen3-1.7B AWQ | Apache-2.0 | 데이터 카드 태그 확인 |

## 실행에 쓰는 외부 프로그램(배포 안 함)

| 프로그램 | 라이선스 | 확인 |
|---|---|---|
| TensorRT-Edge-LLM 0.11.0 (`tensorrt-edgellm`, PyPI) | Apache-2.0, "Copyright (c) 2025, NVIDIA CORPORATION" | LICENSE 확인 |
| JetPack·TensorRT·CUDA | NVIDIA 라이선스 | 확인 안 됨 |
| OpenVINO, CTranslate2, ROS 2 Jazzy | 각 프로젝트 | 확인 안 됨 |

## 출처 표시

CC-BY-4.0(quickmt 파생 3개)은 출처 표시가 필요함. 배포·사용 때 아래 문구를 같이 둠.

> quickmt-en-ko (https://huggingface.co/quickmt/quickmt-en-ko), CC-BY-4.0. 이 모델은 그것을 문장 쌍으로 추가 학습한 것.

| 원본 | 표시 |
|---|---|
| MeloTTS | MIT 저작권 문구와 허락 문구를 사본에 포함(LICENSE 조건) |
| DINOv2, Qwen3 계열, TensorRT-Edge-LLM | Apache-2.0 사본과 저작권 표시 유지(라이선스 조건) |
| CMU Pronouncing Dictionary | "Copyright 1998 Carnegie Mellon University", 출처 표시 요청 |

## AGPL-3.0

YOLO 2종과 FastSAM-s는 원본이 AGPL-3.0. 배포할 때 저작권·라이선스 표시 유지와 대응 소스 제공 조건이 있음(LICENSE §4~6, 네트워크 사용 §13). 자체 학습·양자화한 가중치에 이 조건이 어디까지 미치는지는 확인 안 됨.
