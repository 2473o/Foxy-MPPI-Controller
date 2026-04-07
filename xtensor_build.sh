SCRIPT_DIR="$( cd "$( dirname "${BASH_SOURCE[0]}" )" && pwd )"

git clone -b 0.7.5 --depth 1 https://gh-proxy.org/github.com/xtensor-stack/xtl.git src/xtl
git clone -b 11.0.0 --depth 1 https://gh-proxy.org/github.com/xtensor-stack/xsimd.git src/xsimd
git clone -b 0.25.0 --depth 1 https://gh-proxy.org/github.com/xtensor-stack/xtensor.git src/xtensor

rm -rf $SCRIPT_DIR/{build,install}
mkdir -p $SCRIPT_DIR/{build,install}

cmake -S $SCRIPT_DIR/src/xtl/ -B $SCRIPT_DIR/build/xtl \
      -DCMAKE_INSTALL_PREFIX=$SCRIPT_DIR/install/xtl \
      -GNinja
ninja install -C $SCRIPT_DIR/build/xtl

export xtl_DIR=$SCRIPT_DIR/install/xtl/share/cmake/xtl

cmake -S $SCRIPT_DIR/src/xsimd/ -B $SCRIPT_DIR/build/xsimd \
      -DCMAKE_INSTALL_PREFIX=$SCRIPT_DIR/install/xsimd \
      -GNinja
ninja install -C $SCRIPT_DIR/build/xsimd

export xsimd_DIR=$SCRIPT_DIR/install/xsimd/lib/cmake/xsimd

cmake -S $SCRIPT_DIR/src/xtensor \
      -B $SCRIPT_DIR/build/xtensor \
      -DCMAKE_INSTALL_PREFIX=$SCRIPT_DIR/install/xtensor \
      -Dxtl_DIR=$xtl_DIR \
      -Dxsimd_DIR=$xsimd_DIR \
      -DXTENSOR_USE_XSIMD=ON \
      -GNinja
ninja install -C $SCRIPT_DIR/build/xtensor

export xtensor_DIR=$SCRIPT_DIR/install/xtensor/share/cmake/xtensor