# macOS: run `source env-mac.sh` in the raven-town folder before using src/*.sh (works in bash and zsh).
# MPFB2 and the extra Python packages live inside the project (lib/extensions, lib/bpy313); mac-setup.sh installs them.
if [ ! -f src/rt/core.py ]; then echo "run 'source env-mac.sh' from inside the raven-town folder"; return 1 2>/dev/null || exit 1; fi
export RAVEN_ROOT="$(pwd)"
export BLENDER_BIN="${BLENDER_BIN:-/Applications/Blender.app/Contents/MacOS/Blender}"
export PYTHON_BIN="${PYTHON_BIN:-python3}"
export FFMPEG_BIN="${FFMPEG_BIN:-ffmpeg}"
export FFPROBE_BIN="${FFPROBE_BIN:-ffprobe}"
export RAVEN_GPU="${RAVEN_GPU:-METAL}"
mkdir -p assets/tex assets/cast blends renders preview/exr qa frames out mpfb-home
"$BLENDER_BIN" --version 2>/dev/null | head -1
