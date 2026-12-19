#!/bin/bash
# macOS one-time setup: MPFB2 2.0.18 and the Python packages, installed inside this folder (Blender itself is not touched).
# Downloads about 93 MB: the MPFB2 extension from extensions.blender.org and scipy, scikit-image, Pillow, soundfile from PyPI.
set -e; cd "$(dirname "$0")"
BLENDER="${BLENDER_BIN:-/Applications/Blender.app/Contents/MacOS/Blender}"
BPY="$(dirname "$BLENDER")/../Resources/5.1/python/bin/python3.13"
SHA=c075b3e9b94b8e5556a5f03f4653602d02ea306de08126e8f55ed6dee28a2dad
mkdir -p downloads lib/extensions/mpfb
[ -f downloads/add-on-mpfb-v2.0.18.zip ] || curl -L -o downloads/add-on-mpfb-v2.0.18.zip "https://extensions.blender.org/download/sha256:$SHA/add-on-mpfb-v2.0.18.zip"
echo "$SHA  downloads/add-on-mpfb-v2.0.18.zip" | shasum -a 256 -c -
unzip -q -o downloads/add-on-mpfb-v2.0.18.zip -d lib/extensions/mpfb
"$BPY" -m pip install --no-deps --only-binary=:all: --target lib/bpy313 scipy==1.18.1 pillow==13.0.0 soundfile==0.14.0 cffi==2.1.1 pycparser==3.12 scikit-image==0.26.0 lazy-loader==0.6 packaging==26.4
echo "done: now run 'source env-mac.sh'"
