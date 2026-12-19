# Raven Town on macOS · 在 Mac 上运行《渡鸦镇》

**中文** · [English](#english)

这份说明对应 `mac` 分支：在 Apple Silicon 的 Mac 上，用官方 Blender 5.1.2（和原项目同一版本）从 Python 脚本重建全部镜头并渲染。原项目是在 Windows + NVIDIA 显卡上开发的，下面这些地方做了兼容；在 Windows / Linux 上的原有行为不变。

## 改了什么

| 问题 | 改动 |
|---|---|
| GPU 写死为 NVIDIA OptiX | `rt/core.py` 的 `gpu()` 依次尝试 OptiX、CUDA、HIP、Metal、oneAPI，用第一个有设备的；Mac 上是 Metal。可用 `RAVEN_GPU` 指定 |
| `PYTHONPATH` 用了 Windows 的分隔符 `;` | `b.sh` 只在 Windows 的 shell 里用 `;`，其余用 `:` |
| macOS 自带 bash 3.2 不支持关联数组（`declare -A`） | `final.sh`、`compall.sh`、`batch.sh` 改成可移植的 `case` 函数 |
| 脚本调用 `python`，Mac 上只有 `python3` | 改为 `${PYTHON_BIN:-python3}` |
| shell 脚本在仓库里没有可执行权限 | 加上了可执行权限 |
| MPFB2 默认路径是 Linux 的 | `rt/mp.py` 优先用项目内的 `lib/extensions/mpfb`，否则用本系统 Blender 的扩展目录 |
| 字幕和片名字体 IM Fell English 不在仓库里 | 找不到时依次退回 `RAVEN_FONT`、macOS 自带的 Big Caslon、Blender 内置字体 |
| Homebrew 的 ffmpeg 没有 libass，烧不了 ASS 字幕 | `assemble.sh` 检测到没有 libass 时把字幕作为软字幕轨封装；没有混音文件时输出无声成片 |
| README 漏写了依赖 scikit-image | 已加入安装脚本 |
| 仓库缺 `assets/handframe.json`，也没有生成它的脚本（镜头 9、10 会报错） | 新增 `src/handframe.py`，按 `laven.hframe()` 的定义从 Laven 左手的静止姿态重建 |
| 镜头 6 要加载 11 名葬礼群众，`castall.sh` 漏了 `b` | 补上 `b` |

另外新增了四个文件：`mac-setup.sh`（一次性安装依赖）、`env-mac.sh`（环境变量）、`src/buildall.sh`（按依赖顺序构建全部镜头，可断点续跑）、`src/handframe.py`。

## 用法

```bash
./mac-setup.sh          # 一次性：下载约 93 MB（MPFB2 2.0.18 + scipy、scikit-image、Pillow、soundfile），全部装进本文件夹
source env-mac.sh       # 每次打开终端都要执行
bash src/buildall.sh    # 贴图 → 手部求解 → 葬礼群众 → 红斗篷 → S01–S11 的 .blend（M4 Pro 上约 20 分钟）
bash src/pv.sh 1 90 64 50                       # 预览：镜头 1 第 90 帧，64 采样，50% 分辨率
caffeinate -i bash src/final.sh "1 2 3 4 5 6 7 8 9 10 11"   # 正式渲染（可续跑；caffeinate 防止 Mac 中途睡眠；touch qa/STOP 可在当前镜头渲完后停下）
bash src/compall.sh "1 2 3 4 5 6 7 8 9 10 11"   # 35mm 黑白 + 选择性红色调色
bash src/assemble.sh                            # 合成 out/Raven_Town.mp4
```

依赖：Blender 5.1.2（`/Applications/Blender.app`）、Homebrew 的 `python3` 和 `ffmpeg`。Blender 本体和用户设置都不会被修改。

`final.sh` 还接受可选的环境变量 `SAMPLES`（采样数，0 表示用各镜头自己的）和 `PCT`（分辨率百分比），用于先出低质量草稿。草稿请用另一个 `RAVEN_ROOT` 文件夹，否则草稿帧会被正式渲染当成已完成而跳过。

## 已知限制

- **声音**：仓库里缺 Freesound 检索结果（`audio/q1_r.json`、`audio/q2_r.json`），旁白还需要约 330 MB 的 Kokoro 模型，所以声音无法从仓库重新生成，成片默认无声。
- **字体**：没有 IM Fell English 时用 Big Caslon 代替，片名和墓碑刻字的字形会和原片略有不同。
- **速度**（M4 Pro，Metal，原始质量 1440×1080）：每帧 0.5–24 秒，最慢的是镜头 1（雾中草地，约 24 秒）和镜头 9、10（Laven 特写，约 17 秒）；全片 1545 帧约 4 小时。第一次渲染某类场景时 Metal 要先编译内核，那一帧会多花一两分钟。

---

<a id="english"></a>

## English

This describes the `mac` branch: every shot rebuilt from the Python scripts and rendered on an Apple-silicon Mac with the official Blender 5.1.2 (the same version the project was made with). The project was developed on Windows with an NVIDIA GPU; the changes below add macOS support and leave the Windows / Linux behaviour as it was.

### What changed

| Problem | Change |
|---|---|
| GPU hard-wired to NVIDIA OptiX | `gpu()` in `rt/core.py` tries OptiX, CUDA, HIP, Metal and oneAPI and uses the first with a device (Metal on a Mac); `RAVEN_GPU` overrides |
| `PYTHONPATH` joined with the Windows separator `;` | `b.sh` uses `;` only in Windows shells and `:` elsewhere |
| macOS ships bash 3.2, which has no associative arrays (`declare -A`) | `final.sh`, `compall.sh` and `batch.sh` use portable `case` functions |
| Scripts call `python`; macOS only has `python3` | `${PYTHON_BIN:-python3}` |
| Shell scripts were committed without the executable bit | made executable |
| MPFB2's default path was the Linux one | `rt/mp.py` prefers the project's own `lib/extensions/mpfb`, then this OS's Blender extensions folder |
| The IM Fell English fonts are not in the repository | falls back to `RAVEN_FONT`, then macOS's Big Caslon, then Blender's built-in font |
| Homebrew's ffmpeg has no libass, so ASS subtitles cannot be burned in | `assemble.sh` muxes them as a soft subtitle track instead, and writes a silent film when there is no mix |
| scikit-image was missing from the README's requirements | added to the setup script |
| `assets/handframe.json` is read but nothing in the repository writes it (shots 9 and 10 fail) | new `src/handframe.py` rebuilds it from Laven's left hand at rest, with the exact definition `laven.hframe()` uses |
| Shot 6 loads eleven mourners but `castall.sh` leaves out `b` | `b` added |

New files: `mac-setup.sh` (one-time dependency install), `env-mac.sh` (environment), `src/buildall.sh` (builds everything in dependency order, resumable) and `src/handframe.py`.

### Usage

```bash
./mac-setup.sh          # once: downloads about 93 MB (MPFB2 2.0.18 plus scipy, scikit-image, Pillow, soundfile) into this folder
source env-mac.sh       # in every new terminal
bash src/buildall.sh    # texture -> hand solvers -> funeral crowd -> crimson cloak -> S01-S11 .blend files (about 20 min on an M4 Pro)
bash src/pv.sh 1 90 64 50                       # preview: shot 1, frame 90, 64 samples, 50 % resolution
caffeinate -i bash src/final.sh "1 2 3 4 5 6 7 8 9 10 11"   # final render (resumable; caffeinate keeps the Mac awake; touch qa/STOP ends it after the current shot)
bash src/compall.sh "1 2 3 4 5 6 7 8 9 10 11"   # 35mm black-and-white with selective red
bash src/assemble.sh                            # out/Raven_Town.mp4
```

Requirements: Blender 5.1.2 in `/Applications/Blender.app`, Homebrew `python3` and `ffmpeg`. Neither Blender nor its user settings are modified.

`final.sh` also takes optional `SAMPLES` (0 = each shot's own) and `PCT` (resolution percent) for a quick draft. Give a draft its own `RAVEN_ROOT` folder, or the final render will skip the draft frames as already done.

### Known limits

- **Sound**: the Freesound search results (`audio/q1_r.json`, `audio/q2_r.json`) are not in the repository and the narration needs a ~330 MB Kokoro model, so the soundtrack cannot be regenerated from the repository; the film is silent by default.
- **Fonts**: without IM Fell English the title and the tombstone lettering use Big Caslon and look slightly different.
- **Speed** (M4 Pro, Metal, final quality 1440×1080): 0.5–24 s per frame; the slowest are shot 1 (misty meadow, about 24 s) and shots 9 and 10 (Laven close-ups, about 17 s). All 1,545 frames take about 4 hours. The first render of a new kind of scene spends an extra minute or two compiling Metal kernels.
