#!/usr/bin/env bash
# 물체 노드 TensorRT 엔진 만들기(ONNX → FP16 .plan). 젯슨마다 한 번. sudo 안 씀.
#   bash jetson/build_engines.sh [VLM 폴더]      # 기본: 이 저장소의 vlm
# 명령은 11/02 .26 빌드 로그(build_fastsam.log, build_dino.log) 첫 줄 그대로. TensorRT 10.16.2.10.
# Edge-LLM 엔진(2B·4B·1.7B)은 여기서 만들지 않음. 처음 켤 때 자동으로 만들어짐(README 참고).
set -euo pipefail
here=$(cd -- "$(dirname -- "${BASH_SOURCE[0]}")" && pwd)
vlm=$(cd -- "${1:-$here/../vlm}" && pwd)
dir="$vlm/models/jetson_sam_dino_20261102"
trtexec=${TRTEXEC:-/usr/src/tensorrt/bin/trtexec}
[[ -x $trtexec ]] || { echo "trtexec 없음: $trtexec (JetPack TensorRT)" >&2; exit 1; }
cd "$dir"
python3 - <<'PY'
import hashlib, json
want = json.load(open('export.json'))
for key, onnx in (('fastsam_s', 'fastsam_s.onnx'), ('dinov2_s', 'dinov2_s.onnx')):
    got = hashlib.sha256(open(onnx, 'rb').read()).hexdigest()
    assert got == want[key]['onnx_sha256'], f'{onnx} 해시가 export.json과 다름'
print('ONNX 해시 확인')
PY
build() {  # plan, log, trtexec 인자...
    local plan=$1 log=$2; shift 2
    if [[ -f $plan ]]; then echo "있음, 건너뜀: $plan (다시 만들려면 지우고 실행)"; return; fi
    "$trtexec" "$@" --saveEngine="$plan.tmp" --skipInference > "$log" 2>&1 || { echo "실패: $log" >&2; tail -5 "$log" >&2; return 1; }
    mv "$plan.tmp" "$plan"; echo "만듦: $plan"
}
build fastsam_s_fp16.plan build_fastsam.log --onnx=fastsam_s.onnx --fp16
build dinov2_s_fp16.plan build_dino.log --onnx=dinov2_s.onnx --fp16 \
    --minShapes=image:1x3x224x224 --optShapes=image:4x3x224x224 --maxShapes=image:8x3x224x224
