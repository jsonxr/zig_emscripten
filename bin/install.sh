#!/bin/zsh -e

if [ -n "$BASH_VERSION" ]; then
  echo "Running under bash: $BASH_VERSION"
  SRC="${BASH_SOURCE[0]}"
elif [ -n "$ZSH_VERSION" ]; then
  echo "Running under zsh: $ZSH_VERSION"
  SRC="${(%):-%x}"
fi

SCRIPT_DIR="$(cd -- "$(dirname -- "$SRC")" >/dev/null 2>&1 && pwd)"
PROJECT_DIR="$( dirname "$SCRIPT_DIR" )"
EMSDK_DIR="$PROJECT_DIR/libs/emsdk"
DAWN_DIR="$PROJECT_DIR/libs/dawn"

# echo "SCRIPT_DIR=$SCRIPT_DIR"
# echo "PROJECT_DIR=$PROJECT_DIR"

#-------------------------------------------------------------------------------
# Dawn
#-------------------------------------------------------------------------------
if [[ -d "$DAWN_DIR" ]]; then
  echo "dawn - installed"
else
  echo "Installing dawn"
  echo "--------------------------------------------------------------------------------"
  git clone https://github.com/google/dawn.git $DAWN_DIR
  cd $DAWN_DIR
  cmake -G Ninja -B out \
    -DDAWN_USE_GLFW=ON \
    -DCMAKE_BUILD_TYPE=Release \
    -DDAWN_FETCH_DEPENDENCIES=ON \
    -DBUILD_SHARED_LIBS=OFF \
    -DDAWN_BUILD_SAMPLES=OFF \
    -DDAWN_BUILD_MONOLITHIC_LIBRARY=STATIC \
    -DDAWN_ENABLE_INSTALL=OFF \
    -DTINT_BUILD_WGSL_WRITER=OFF \
    -DTINT_BUILD_GLSL_VALIDATOR=OFF
  ninja -C out
fi


#-------------------------------------------------------------------------------
# EMSDK
#-------------------------------------------------------------------------------
if [[ -d "$EMSDK_DIR" ]]; then
  echo "emsdk - installed"
else
  echo "Installing emscripten"
  echo "--------------------------------------------------------------------------------"
  git clone https://github.com/emscripten-core/emsdk.git $EMSDK_DIR
fi

# Activate correct version of emsdk
echo "\nActivate emsdk by running:\n"
echo source "$SCRIPT_DIR/.mise.env.sh\n"
