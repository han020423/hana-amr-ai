#!/usr/bin/env bash
# 젯슨 모델 받기(Releases → 설치 위치, sha256 확인). models/get_models.sh jetson과 같음.
#   bash jetson/get_models.sh [--vlm DIR] [--llm DIR] [--force]
exec bash "$(cd -- "$(dirname -- "${BASH_SOURCE[0]}")/.." && pwd)/models/get_models.sh" jetson "$@"
