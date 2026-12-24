#!/bin/bash

echo "##########################################################################"
echo "cgal" $VERSION
echo "##########################################################################"

rm -rf $BUILD_DIR
mkdir $BUILD_DIR
cd $BUILD_DIR

CMAKE_OPTIONS=
CMAKE_OPTIONS+=" -DCMAKE_INSTALL_PREFIX=${PRODUCT_INSTALL}"
if [ -n "$SAT_DEBUG" ]; then
    CMAKE_OPTIONS+=" -DCMAKE_BUILD_TYPE:STRING=Debug"
else
    CMAKE_OPTIONS+=" -DCMAKE_BUILD_TYPE:STRING=Release"
fi
CMAKE_OPTIONS+=" -DCMAKE_INSTALL_LIBDIR:STRING=lib"
CMAKE_OPTIONS+=" -DWITH_examples=ON"
CMAKE_OPTIONS+=" -DWITH_tests=OFF"
CMAKE_OPTIONS+=" -DBUILD_TESTING=OFF"
CMAKE_OPTIONS+=" -DWITH_demos=ON"
CMAKE_OPTIONS+=" -DCGAL_ENABLE_TESTING=ON"

if [ $DIST_NAME = "macOS" ]; then
    CMAKE_OPTIONS+=" $SAT_CMAKE_OPTIONS"
    CMAKE_OPTIONS+=" -DBoost_ROOT=${BOOST_ROOT_DIR}"
    CMAKE_OPTIONS+=" -DEIGEN3_INCLUDE_DIR=${EIGEN_ROOT_DIR}/include"
fi

echo "*** cmake" $CMAKE_OPTIONS
cmake $CMAKE_OPTIONS $SOURCE_DIR
if [ $? -ne 0 ]; then
    echo "ERROR on CMake"
    exit 1
fi

echo
echo "*** make" $MAKE_OPTIONS
make $MAKE_OPTIONS
if [ $? -ne 0 ]; then
    echo "ERROR on make"
    exit 2
fi

echo
echo "*** make install"
make install
if [ $? -ne 0 ]; then
    echo "ERROR on make install"
    exit 3
fi

echo "########## END"
