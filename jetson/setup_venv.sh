#!/usr/bin/env bash
# 젯슨 Edge-LLM 파이썬 환경 만들기. sudo 안 씀(python3.12-venv는 install_ros_jazzy.sh가 깖).
#   bash jetson/setup_venv.sh [VLM 폴더]      # 기본: 이 저장소의 vlm
#
# 만드는 것
#   <VLM>/.venv-edgellm        python3.12 venv(--system-site-packages). TensorRT·CUDA는 JetPack 시스템 것을 씀
#                              tensorrt-edgellm[server]==0.11.0은 PyPI의 cp312 manylinux_2_39_aarch64 wheel(약 447MB)
#   <VLM>/.cache/video/python  추론 자식 프로세스용 opencv-python 4.11.0.86(--no-deps, PYTHONPATH로만 씀)
# 모두 예전 기록(vlm 저장소 README, 10/14 영상 기록)과 같은 명령. 시험 젯슨 .20의 pip freeze와 버전이 같아야 함.
set -euo pipefail
here=$(cd -- "$(dirname -- "${BASH_SOURCE[0]}")" && pwd)
vlm=$(cd -- "${1:-$here/../vlm}" && pwd)
[[ -r /etc/nv_tegra_release ]] || { echo '젯슨(L4T)에서 실행하세요.' >&2; exit 1; }
[[ $(id -u) -ne 0 ]] || { echo '일반 사용자로 실행하세요.' >&2; exit 1; }
cd "$vlm"
if [[ ! -x .venv-edgellm/bin/python ]]; then
    python3.12 -m venv --system-site-packages .venv-edgellm
fi
.venv-edgellm/bin/python -m pip install -r requirements-edgellm.txt
.venv-edgellm/bin/python -m pip check || echo '경고: pip check가 충돌을 알림(시스템 패키지와의 충돌일 수 있음, 아래 확인 결과를 봄)'
.venv-edgellm/bin/python -m pip install --only-binary=:all: --no-deps --target .cache/video/python opencv-python==4.11.0.86
# 확인: TensorRT(시스템), Edge-LLM 실행부, 서버 API, 영상용 cv2
PYTHONPATH=.cache/video/python .venv-edgellm/bin/python - <<'PY'
import cv2, tensorrt
from tensorrt_edgellm import runtime
runtime.load()
from experimental.server import LLM, SamplingParams  # jetson_vlm.py·jetson_situation.py·jetson_llm.py가 씀
import importlib.metadata as md
print('tensorrt', tensorrt.__version__, '/ tensorrt-edgellm', md.version('tensorrt-edgellm'), '/ cv2', cv2.__version__)
PY
echo "Edge-LLM 환경 준비: $vlm/.venv-edgellm"
