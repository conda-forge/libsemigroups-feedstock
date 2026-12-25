#!/bin/bash

if [[ "$CI" == "travis" ]]; then
  export CPU_COUNT=2
fi

autoreconf -vif .              || exit 1
./configure --prefix="$PREFIX" --with-external-fmt --with-external-eigen --with-external-backward --with-external-magic-enum --with-external-catch --disable-hpcombi || exit 1
make -j${CPU_COUNT}            || exit 1
if [[ "${CONDA_BUILD_CROSS_COMPILATION:-}" != "1" || "${CROSSCOMPILING_EMULATOR}" != "" ]]; then
  if [[ "${target_platform}" == "linux-ppc64le" ]]; then
    # Keep test_all small enough to avoid R_PPC64_REL24 overflows.
    make check -j${CPU_COUNT} CXXFLAGS="${CXXFLAGS} -Os" || exit 1
  else
    make check -j${CPU_COUNT} || exit 1
  fi
fi
make install
