#!/bin/bash

echo "##########################################################################"
echo "PySide" $VERSION
echo "##########################################################################"

echo "VERSION          = $VERSION"
echo "SAT_qt_IS_NATIVE = $SAT_qt_IS_NATIVE"
echo "DIST_NAME        = $DIST_NAME"
echo "DIST_VERSION     = $DIST_VERSION"
echo "PYTHONBIN        = $PYTHONBIN"
echo "PYTHON_VERSION   = $PYTHON_VERSION"
echo "SOURCE_DIR       = $SOURCE_DIR"
echo "BUILD_DIR        = $BUILD_DIR"
echo "PRODUCT_INSTALL  = $PRODUCT_INSTALL"
echo "NUM_PROC         = $(nproc)"
echo "qmake            = $(which qmake6)"
echo "qtpaths          = $(which qtpaths6)"

echo "=========================================================================="
#exit 1

echo "*** copying sources"
rm -rf $BUILD_DIR
mkdir $BUILD_DIR
cd $BUILD_DIR
cp -r $SOURCE_DIR/* $BUILD_DIR

echo "*** installing pyside"
LINUX_DISTRIBUTION="$DIST_NAME$DIST_VERSION"
#$PYTHONBIN setup.py install --prefix=${PRODUCT_INSTALL}  --parallel=$(nproc) --build-tests --skip-docs --qtpaths=$(which qtpaths6)
$PYTHONBIN setup.py install --prefix=${PRODUCT_INSTALL}  --parallel=$(nproc) --skip-docs --qtpaths=$(which qtpaths6)
if [ $? -ne 0 ]; then
    echo "ERROR on build"
    exit 1
fi

echo "*** check path"
if [ -d "${PRODUCT_INSTALL}/local" ]; then
    mv ${PRODUCT_INSTALL}/local/* ${PRODUCT_INSTALL}/
    rm -rf ${PRODUCT_INSTALL}/local
fi

# occurs on FD42 -  need to figure out where it is set
if [ -d ${PRODUCT_INSTALL}/lib64 ]; then
    mv ${PRODUCT_INSTALL}/lib64 ${PRODUCT_INSTALL}/lib
fi

if [ -d ${PRODUCT_INSTALL}/lib/python${PYTHON_VERSION}/dist-packages ]; then
    mv ${PRODUCT_INSTALL}/lib/python${PYTHON_VERSION}/dist-packages ${PRODUCT_INSTALL}/lib/python${PYTHON_VERSION}/site-packages
fi

if [ "${SAT_qt_IS_NATIVE}" == "1" ]; then
    cd ${PRODUCT_INSTALL}/lib/python${PYTHON_VERSION}/site-packages/PySide6
    if [ "$LINUX_DISTRIBUTION" == "FD42" ]; then
        ln -sf /usr/bin/uic-qt6 uic
        ln -sf /usr/bin/rcc-qt6 rcc
    else
        ln -sf $(which qtchooser) uic
        ln -sf $(which qtchooser) rcc
    fi
fi

cp ${PRODUCT_INSTALL}/lib/python${PYTHON_VERSION}/site-packages/PySide6/examples/utils/pyside6_config.py ${PRODUCT_INSTALL}/bin/pyside6_config.py
if [ $? -ne 0 ]; then
    echo "FATAL: could not copy pyside6_config.py"
    exit 1
fi

chmod 755 ${PRODUCT_INSTALL}/bin/pyside6_config.py

echo
echo "########## END"

exit 0
