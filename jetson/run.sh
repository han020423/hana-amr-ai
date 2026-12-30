#!/usr/bin/env bash
# 젯슨 VLM + LLM 켜기. 끄기는 Ctrl+C 한 번(VLM은 최대 약 40초).
#   bash jetson/run.sh <IPC 주소> [launch 인자...]
#   예: bash jetson/run.sh 192.168.0.250
#       bash jetson/run.sh 192.168.0.63 domain_id:=31
# 로봇 젯슨(.26) 자동 시작이 쓰는 명령과 같음:
#   ros2 launch vlm_bridge jetson.launch.py situation_enable:=true llm_enable:=true peer:=<IPC 주소>
# VLM 폴더는 VLM_DIR(기본: 이 저장소의 vlm). LLM 모델·엔진 기본 위치는 ~/amr_status_llm/{models/Qwen3-1.7B_int4_awq,engines}.
set -eo pipefail
here=$(cd -- "$(dirname -- "${BASH_SOURCE[0]}")" && pwd)
vlm=$(cd -- "${VLM_DIR:-$here/../vlm}" && pwd)
peer=${1:-}
[[ -n $peer && $peer != -* ]] || { sed -n '2,8p' "$0"; exit 2; }
shift
# 다른 통신 설정이 섞이지 않게 비움(launch가 Fast DDS 설정을 직접 만듦)
unset CYCLONEDDS_URI ROS_LOCALHOST_ONLY ROS_AUTOMATIC_DISCOVERY_RANGE ROS_STATIC_PEERS
unset FASTRTPS_DEFAULT_PROFILES_FILE FASTDDS_DEFAULT_PROFILES_FILE RMW_IMPLEMENTATION
source /opt/ros/jazzy/setup.bash
source "$vlm/ros2_install/setup.bash"
cd "$vlm"
exec ros2 launch vlm_bridge jetson.launch.py situation_enable:=true llm_enable:=true peer:="$peer" "$@"
