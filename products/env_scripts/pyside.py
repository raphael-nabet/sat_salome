#!/usr/bin/env python
#-*- coding:utf-8 -*-

import os.path
import platform
import subprocess

def set_env(env, prereq_dir, version):
    pyver = 'python' + env.get('PYTHON_VERSION')
    env.set('PYSIDE_ROOT_DIR', prereq_dir)
    env.set('PYSIDE6_ROOT_DIR', prereq_dir)
    env.set("PYSIDE_VERSION",version)
    env.set("SALOME_USE_PYSIDE","1")
    if not platform.system() == "Windows" :
        env.prepend('PATH', os.path.join(prereq_dir, 'bin'))
        env.prepend('LD_LIBRARY_PATH', os.path.join(prereq_dir, 'lib'))
        env.prepend('LD_LIBRARY_PATH', os.path.join(prereq_dir, 'lib', pyver, 'site-packages', 'PySide6'))
        env.prepend('LD_LIBRARY_PATH', os.path.join(prereq_dir, 'lib', pyver, 'site-packages', 'shiboken6'))
        env.prepend('PYTHONPATH', os.path.join(prereq_dir, 'lib', pyver, 'site-packages'))
        env.set('PYSIDE6_PYTHON_DIR', os.path.join(prereq_dir, 'lib', pyver, 'site-packages'))
  elif platform.system() == "Darwin" :
      env.prepend('PATH', os.path.join(prereq_dir, 'bin'))
        env.prepend('DYLD_LIBRARY_PATH', os.path.join(prereq_dir, 'lib'))
        env.prepend('DYLD_LIBRARY_PATH', os.path.join(prereq_dir, 'lib', pyver, 'site-packages', 'PySide6'))
        env.prepend('DYLD_LIBRARY_PATH', os.path.join(prereq_dir, 'lib', pyver, 'site-packages', 'shiboken6'))
        env.prepend('PYTHONPATH', os.path.join(prereq_dir, 'lib', pyver, 'site-packages'))
        env.set('PYSIDE2_PYTHON_DIR', os.path.join(prereq_dir, 'lib', pyver, 'site-packages'))
    else:
        env.prepend('PATH', os.path.join(prereq_dir, 'Scripts'))
        env.prepend('PYTHONPATH', os.path.join(prereq_dir, 'Lib', 'site-packages'))
        env.prepend('PATH', os.path.join(prereq_dir, 'Scripts'))
        env.prepend('PATH', os.path.join(prereq_dir, 'Lib', 'site-packages', 'PySide6'))
        env.prepend('PATH', os.path.join(prereq_dir, 'Lib', 'site-packages', 'shiboken6'))
        env.prepend('PATH', os.path.join(prereq_dir, 'Lib', 'site-packages', 'shiboken_generator'))
        env.set('PYSIDE6_PYTHON_DIR', os.path.join(prereq_dir, 'Lib', 'site-packages'))

def _query_native_pyside_dir(env):
    # Native PySide6 (apt python3-pyside6.*) does not expose a fixed prefix like
    # a sat prerequisite does: ask the interpreter itself where it landed
    # (e.g. /usr/lib/python3/dist-packages on Debian, not lib/pythonX.Y/site-packages).
    python_bin = env.get('PYTHONBIN') or 'python3'
    try:
        out = subprocess.check_output(
                [python_bin, "-c", "import PySide6, os; print(os.path.dirname(PySide6.__file__)); print(PySide6.__version__)"],
                universal_newlines=True)
    except (subprocess.CalledProcessError, OSError):
        return None, None
    lines = out.splitlines()
    if len(lines) < 2:
        return None, None
    return lines[0].strip(), lines[1].strip()

def set_nativ_env(env):
    env.set("SALOME_USE_PYSIDE","1")
    pyside_pkg_dir, pyside_version = _query_native_pyside_dir(env)
    if not pyside_pkg_dir:
        return
    site_packages_dir = os.path.dirname(pyside_pkg_dir)
    # e.g. /usr/lib/python3/dist-packages -> prereq_dir = /usr
    prereq_dir = os.path.dirname(os.path.dirname(site_packages_dir))
    env.set('PYSIDE_ROOT_DIR', prereq_dir)
    env.set('PYSIDE6_ROOT_DIR', prereq_dir)
    env.set('PYSIDE6_PYTHON_DIR', site_packages_dir)
    if pyside_version:
        env.set("PYSIDE_VERSION", pyside_version)
