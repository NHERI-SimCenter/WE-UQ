#!/bin/bash
set -euo pipefail

# Usage: makeLinuxDeps.sh
#
# Builds VTK 9.6.2 against Qt6 and installs it into DEPS/ (Linux version of makeMacDeps.sh).
# Qt: set QT to the Qt install (e.g. ~/Qt/6.10.2/gcc_64), or have it on CMAKE_PREFIX_PATH.
# System packages VTK needs beyond those listed in makeLinux.sh (Ubuntu 24.04):
#
#   sudo apt-get install -y libx11-dev libxt-dev libxcursor-dev libgl-dev

PREFIX=$(pwd)/DEPS
QT="${QT:-}"

QT_FLAG=""
if [ -n "${QT}" ]; then
    QT_FLAG="-DCMAKE_PREFIX_PATH=${QT}"
fi

mkdir -p "$PREFIX"

if [ ! -d "VTK-9.6.2" ]; then
    echo "--- Cloning VTK 9.6.2 repository ---"
    git clone --branch v9.6.2 --depth 1 https://github.com/Kitware/VTK.git VTK-9.6.2
fi

cd VTK-9.6.2
mkdir -p build
cd build

cmake .. \
    -DCMAKE_INSTALL_PREFIX="$PREFIX" \
    ${QT_FLAG} \
    -DCMAKE_BUILD_TYPE=Release \
    -DBUILD_SHARED_LIBS=ON \
    -DVTK_GROUP_ENABLE_StandAlone=WANT \
    -DVTK_GROUP_ENABLE_Rendering=WANT \
    -DVTK_GROUP_ENABLE_Qt=WANT \
    -DVTK_QT_VERSION=6 \
    -DVTK_GROUP_ENABLE_MPI=DONT_WANT

cmake --build . --config Release --parallel "${CMAKE_BUILD_PARALLEL_LEVEL:-$(nproc)}"
cmake --install .

cd ../..

echo "Build complete!"
