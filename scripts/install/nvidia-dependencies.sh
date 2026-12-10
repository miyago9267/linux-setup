#!/usr/bin/env bash
# 安裝 NVIDIA 驅動與 CUDA（僅限 Ubuntu 24.04 x86_64）。

set -euo pipefail
# shellcheck source=../../lib/common.sh
source "$(dirname "$(readlink -f "${BASH_SOURCE[0]}")")/../../lib/common.sh"
script_help "$@"
require_root

detect_os
[[ "${OS_ID}" == ubuntu && "${OS_VERSION_ID}" == 24.04 ]] || die 'This script is only for Ubuntu 24.04'
[[ "$(dpkg --print-architecture)" == amd64 ]] || die 'This script only supports x86_64'


# shellcheck disable=SC2016
CUDA_ENV_VARS='
# CUDA Environment Variables
export CUDA_HOME=/usr/local/cuda
export LD_LIBRARY_PATH="/usr/local/cuda/lib64:${LD_LIBRARY_PATH}"
export PATH="/usr/local/cuda/bin:${PATH}"
'

wget https://developer.download.nvidia.com/compute/cuda/repos/ubuntu2404/x86_64/cuda-keyring_1.1-1_all.deb
dpkg -i ./cuda-keyring_1.1-1_all.deb
apt-get update
apt-get install -y --no-install-recommends nvidia-headless-580 nvidia-utils-580
apt-get install -y --no-install-recommends cuda-toolkit-12-9
apt-get install -y --no-install-recommends cudnn
echo "${CUDA_ENV_VARS}" >>/etc/bash.bashrc
echo "${CUDA_ENV_VARS}" >>/etc/profile
rm ./cuda-keyring_1.1-1_all.deb
