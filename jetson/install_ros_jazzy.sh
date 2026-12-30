#!/usr/bin/env bash
# 젯슨 ROS 2 Jazzy 설치. sudo가 필요하므로 사용자가 직접 실행.
#   sudo bash jetson/install_ros_jazzy.sh
#
# 12/18 젯슨 .20을 .26과 같게 맞출 때 쓴 스크립트와 같은 단계:
# ros_pkgs.txt(.26에 깔린 ros-jazzy 패키지 207개) + colcon + python3.12-venv만 설치.
# GPU(CUDA·cuDNN·TensorRT·nvidia-*) 패키지가 바뀌거나 기존 패키지가 지워지는 계획이면 멈춤.
# 12/18에는 ros2-apt-source 1.3.0~noble을 썼음. 이 스크립트는 공식 저장소의 최신판을 받음.
set -euo pipefail
if [[ $(id -u) -ne 0 ]]; then
    echo 'sudo bash install_ros_jazzy.sh 로 실행하세요.' >&2
    exit 1
fi
[[ -r /etc/nv_tegra_release ]] || { echo '젯슨(L4T)이 아닙니다.' >&2; exit 1; }
source /etc/os-release
[[ "$VERSION_ID" == 24.04 ]] || { echo 'Ubuntu 24.04(JetPack 7.2)용입니다.' >&2; exit 1; }
here=$(cd -- "$(dirname -- "${BASH_SOURCE[0]}")" && pwd)
work=$(mktemp -d)
trap 'rm -rf -- "$work"' EXIT
export DEBIAN_FRONTEND=noninteractive NEEDRESTART_MODE=l
dpkg-query -W '-f=${binary:Package}\t${Version}\n' > "$work/system_before.tsv"
if [[ ! -f /etc/apt/sources.list.d/ros2.sources ]] && ! dpkg -s ros2-apt-source >/dev/null 2>&1; then
    tag=$(curl -fsSL https://api.github.com/repos/ros-infrastructure/ros-apt-source/releases/latest \
          | python3 -c 'import json,re,sys; t=json.load(sys.stdin)["tag_name"]; assert re.fullmatch(r"[0-9.]+", t); print(t)')
    curl -fL -o "$work/ros2-apt-source.deb" \
        "https://github.com/ros-infrastructure/ros-apt-source/releases/download/${tag}/ros2-apt-source_${tag}.noble_all.deb"
    dpkg --install "$work/ros2-apt-source.deb"
fi
apt-get update
mapfile -t pkgs < "$here/ros_pkgs.txt"
pkgs+=(python3-colcon-common-extensions python3.12-venv)
apt-get -s --no-remove --no-install-recommends install "${pkgs[@]}" > "$work/apt_plan.txt"
if grep -q '^Remv ' "$work/apt_plan.txt"; then
    echo '패키지 삭제가 계획돼 멈춥니다:' >&2
    grep '^Remv ' "$work/apt_plan.txt" >&2
    exit 1
fi
if grep -E '^Inst (cuda|libcudnn|tensorrt|libnvinfer|nvidia-)' "$work/apt_plan.txt"; then
    echo 'GPU 패키지가 바뀌는 계획이라 멈춥니다.' >&2
    exit 1
fi
apt-get -y --no-remove --no-install-recommends -o Dpkg::Options::=--force-confold install "${pkgs[@]}"
test -f /opt/ros/jazzy/setup.bash
echo "완료: ros 패키지 $(dpkg-query -W -f='${binary:Package}\n' 'ros-jazzy-*' 2>/dev/null | wc -l)개"
