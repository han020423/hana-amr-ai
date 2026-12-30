#!/usr/bin/env bash
# 젯슨 ROS 빌드: vlm_bridge + 메시지 2개(amr_vision_msgs, amr_llm_msgs)를 <VLM>/ros2_install 하나에.
#   bash jetson/build_ros.sh [VLM 폴더]      # 기본: 이 저장소의 vlm
# 12/18 .20에서 쓴 colcon 명령과 같음(메시지 폴더 위치만 이 저장소 ros_ws/src로).
set -eo pipefail
here=$(cd -- "$(dirname -- "${BASH_SOURCE[0]}")" && pwd)
repo=$(cd -- "$here/.." && pwd)
vlm=$(cd -- "${1:-$repo/vlm}" && pwd)
msgs=$(mktemp -d "$vlm/.cache/msgs_src.XXXXXX" 2>/dev/null || { mkdir -p "$vlm/.cache"; mktemp -d "$vlm/.cache/msgs_src.XXXXXX"; })
trap 'rm -rf -- "$msgs"' EXIT
# 메시지 패키지를 한 폴더에 복사(vlm 폴더가 저장소 밖이어도 되게)
cp -r "$repo/ros_ws/src/amr_vision_msgs" "$repo/ros_ws/src/amr_llm_msgs" "$msgs/"
source /opt/ros/jazzy/setup.bash
cd "$vlm"
colcon --log-base .cache/ros2_build_log build --base-paths . "$msgs" \
    --packages-select amr_vision_msgs amr_llm_msgs vlm_bridge \
    --build-base .cache/ros2_build --install-base ros2_install \
    --cmake-args -DPython3_EXECUTABLE=/usr/bin/python3
echo "빌드 끝: $vlm/ros2_install"
