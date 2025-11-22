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


echo "SCRIPT_DIR=$SCRIPT_DIR"
echo "PROJECT_DIR=$PROJECT_DIR"


#-------------------------------------------------------------------------------
# EMSDK
#-------------------------------------------------------------------------------
if [[ ! -d "$EMSDK_DIR" ]]; then
  echo "emsdk - not installed"
  echo "run bin/install.sh"
  #exit
fi

# Activate correct version of emsdk
echo "$EMSDK_DIR/emsdk install $EMSDK_VERSION"
$EMSDK_DIR/emsdk install $EMSDK_VERSION
#$EMSDK_DIR/emsdk activate $EMSDK_VERSION
#source $EMSDK_DIR/emsdk_env.sh
