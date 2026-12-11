#!/bin/bash

set -euo pipefail

if command -v apt-get >/dev/null; then
    apt-get update
    apt-get upgrade
elif command -v dnf >/dev/null; then
    dnf upgrade
else
    pacman -Syu
fi
