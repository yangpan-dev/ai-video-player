# 熊猫播放器（macOS + Windows）

拖入一部没有字幕的日语/英语视频，点击播放，AI 实时识别语音并生成**原文 + 中文字幕**，全程本地运行、不联网上传。

macOS 原生播放器现已建立独立工程：[熊猫播放器原生版（SwiftUI / AppKit + libmpv）](native-macos/README.md)。提供更广的视频格式支持、画面增强与原片对比，构建后可运行 `native-macos/build/熊猫播放器.app`。原生版的功能范围和运行依赖见其 README。

```
用户拖入视频 → 点击播放/生成字幕
      ↓
主进程：FFmpeg 抽取 16kHz 音频 → whisper.cpp 识别（日语/英语原文 + 时间轴）
      ↓
本地 LLM：Qwen2.5-7B（llama.cpp）翻译成中文
      ↓
双语字幕叠加显示，可导出 .srt / .vtt
```

## 📦 下载安装（已打包程序，无需编译）

进度条悬停时间更新：[GitHub Releases v0.3.7](https://github.com/yangpan-dev/ai-video-player/releases/tag/v0.3.7)，更新说明见 [v0.3.7](releases/v0.3.7.md)。两版 macOS 安装包均已更新到 0.3.7；Windows 安装包本轮未重编，仍为 v0.3.4。

| 版本 | 安装包 |
| --- | --- |
| macOS 原生版（Apple Silicon，macOS 26+） | [DMG](https://github.com/yangpan-dev/ai-video-player/releases/download/v0.3.7/PandaPlayer-0.3.7-arm64-mac.dmg) · [ZIP](https://github.com/yangpan-dev/ai-video-player/releases/download/v0.3.7/PandaPlayer-0.3.7-arm64-mac.zip) |
| macOS Vue / Electron 版（Apple Silicon，完整 AI 引擎需 macOS 26+） | [DMG](https://github.com/yangpan-dev/ai-video-player/releases/download/v0.3.7/PandaPlayer-Electron-0.3.7-arm64.dmg) |
| Windows Vue / Electron 版（x64） | [安装程序](https://github.com/yangpan-dev/ai-video-player/releases/download/v0.3.4/PandaPlayer.Setup.0.3.4.exe) |

两版均显示「熊猫播放器」，分别使用独立设计的图标：原生版为蓝紫立体熊猫，Vue 版为青绿几何熊猫；两者均含 AI 神经节点、视频屏幕及播放三角。主界面保留视频、列表、播放控制和 AI 字幕入口；亮度、精简播放和全屏位于同一排控制栏。模型管理、识别模式、字幕字号 / 位置 / 时间偏移、自动下一集和缓存清理统一放到设置（`⌘ / Ctrl + ,`）。旧版模型、列表和观看进度保留原路径，升级无需重新下载模型。

### macOS（Apple Silicon）

1. 下载原生版 DMG 后，将应用拖到「应用程序」；使用 ZIP 时先解压。
2. 应用名为 `熊猫播放器.app`。两种 macOS 版本择一安装到「应用程序」。
3. 首次打开若弹出「**Apple 无法验证 “熊猫播放器” 是否包含可能危害 Mac 安全或泄漏隐私的恶意软件**」，请任选其一放行（当前为免费 ad-hoc 签名、未做 Apple 公证，属正常现象）：

   - **方式 A（右键打开）**：在「应用程序」文件夹里**右键点击 App →「打开」→ 弹窗再点「打开」**。
   - **方式 B（系统设置放行）**：若右键没有「打开」按钮（macOS Sequoia 15 及以上常见），按下面操作：
     1. 先尝试打开一次，让它被拦截；
     2. 打开 **系统设置 → 隐私与安全性**；
     3. 在「安全性」一栏找到「熊猫播放器 已被阻止使用」的提示，点 **「仍要打开」**，输入密码确认。
   - **方式 C（终端去除隔离属性，最彻底）**：打开「终端」粘贴并回车，直接移除下载时附加的隔离标记：
     ```bash
     xattr -dr com.apple.quarantine /Applications/熊猫播放器.app
     ```
     执行后双击即可正常打开（每次重新下载/替换 App 后需再执行一次）。

   通过 Homebrew 安装可自动剥离隔离属性、免去上述步骤（见下文）。
4. 首次使用请在应用内点「下载模型」（Whisper，约 1.6GB）和「下载翻译模型」（Qwen，约 4.4GB），下载一次后完全离线可用。

### Windows（x64）

1. 下载 `PandaPlayer.Setup.0.3.4.exe`。
2. 双击运行安装程序，按提示完成安装。
3. 若 Windows SmartScreen 拦截（当前为未签名安装包），点「更多信息 → 仍要运行」。
4. 首次使用请在应用内下载模型（同 macOS）。

### Homebrew（macOS，可选）

已内置 Cask 文件 `homebrew/Casks/ai-video-player.rb`，可自行搭建 tap 仓库分发，详见 [`homebrew/README.md`](homebrew/README.md)。

> 安装程序默认**不内置**识别/翻译模型（体积过大）。首次运行请联网下载一次，之后完全离线。
> Vue 版继续保留旧目录名以兼容升级。原生版数据位于 `~/Library/Application Support/PandaPlayer`，并可复用 Vue 版模型。Vue 版模型存放位置：macOS `~/Library/Application Support/local-ai-video-player/models`，Windows `%APPDATA%\local-ai-video-player\models`。旧安装的实际目录以原配置为准。
> 若国内下载模型失败，应用会自动走镜像 `hf-mirror.com`。

## 技术栈

| 层 | 技术 |
| --- | --- |
| 桌面壳 | Electron 43 |
| 界面 | Vue 3 + TypeScript（electron-vite） |
| 播放 & 字幕渲染 | HTML5 `<video>` + 自定义字幕叠加层 |
| 进程通信 | Electron IPC（contextBridge） |
| 音频抽取 / 转码 | FFmpeg（`ffmpeg-static`） |
| 语音识别 | [whisper.cpp](https://github.com/ggerganov/whisper.cpp)：整片用 `whisper-cli`（`-oj` JSON，按静音处切片），流式用 `whisper-server`（HTTP `/inference`，模型常驻） |
| 流式 VAD | 自研轻量能量 VAD（纯 JS，`vad.ts`），可按需换成 Silero VAD |
| 翻译 | **Qwen2.5-7B-Instruct**（本地 LLM，[llama.cpp](https://github.com/ggml-org/llama.cpp) `llama-server`，OpenAI 兼容接口，上下文感知、口语化） |

## 目录结构

```
src/
├── main/                  # Electron 主进程
│   ├── index.ts           # 窗口创建 + media:// 协议（Range 流式播放）
│   ├── ipc.ts             # IPC handler 注册
│   └── services/
│       ├── paths.ts       # 二进制/模型/临时目录解析
│       ├── ffmpeg.ts      # 抽音频 + 无损转 MP4
│       ├── whisper.ts     # whisper-cli 识别 + JSON 解析（支持时间偏移）
│       ├── whisperServer.ts # whisper-server 进程管理（流式逐段）
│       ├── streaming.ts   # 流式：ffmpeg PCM 流 → VAD → 逐段识别
│       ├── vad.ts         # 能量 VAD 分段器（纯 JS）
│       ├── models.ts      # whisper 模型下载/管理
│       ├── subtitle.ts    # SRT / WebVTT 生成
│       ├── checkpoint.ts  # 识别断点（中断后续做）
│       └── pipeline.ts    # 整片：抽音频 → 静音处切片 → 逐片识别（带断点）
├── preload/               # contextBridge 桥接（window.api）
├── shared/                # 主/渲染进程共享类型与常量
└── renderer/
    ├── index.html
    └── src/
        ├── App.vue            # 编排：拖拽/流水线/翻译/导出
        ├── components/        # DropZone / VideoPlayer / SubtitleOverlay / ControlPanel
        ├── lib/translator.ts  # 翻译 Worker 客户端
        └── worker/translate.worker.ts  # NLLB 翻译 Worker
```

## 快速开始

### 1. 安装依赖

使用 Node.js 22.12+、pnpm 10.26+（或 pnpm 11）。

```bash
pnpm install
```

> 若 pnpm 提示忽略构建脚本，需放行 `electron`、`ffmpeg-static` 的 install 脚本
> （本项目已在 `pnpm-workspace.yaml` 的 `allowBuilds` 中配置，需要 pnpm 10.26+ / 11）。

### 2. 编译 whisper.cpp 二进制（首次必需）

```bash
pnpm run build:whisper
```

- **macOS**：需要 Xcode Command Line Tools + cmake；Apple Silicon 自动启用 Metal GPU。
- **Windows**：需要 Visual Studio Build Tools（C++ 负载）或 MinGW + cmake。
- 产物位于 `resources/bin/<platform>-<arch>/whisper-cli[.exe]`。
- 也可手动编译后把二进制放到该目录，或设置环境变量 `WHISPER_BIN` 指向二进制。

### 3. 下载 Whisper 模型 + 翻译模型（首次必需）

```bash
pnpm run download:model large-v3-turbo   # Whisper 识别模型（约 1.6GB）
pnpm run download:llm                    # Qwen2.5-7B 翻译模型（约 4.4GB）
```

或在启动应用后，界面里分别点「下载模型」「下载翻译模型」。

- Whisper 模型可选：`medium / large-v3-turbo / large-v3`
- 翻译模型：Qwen2.5-7B-Instruct（Q4_K_M 量化）

> 翻译引擎也需要编译 llama.cpp：`pnpm run build:llama`（和 whisper 一样，一次即可）。

### 4. 运行

```bash
pnpm dev
```

### 5. 使用

1. 把视频文件拖入窗口（或点击「选择视频文件」）。
2. 打开时自动检测实际视频和音频编码：可直接播放就直接播放；容器或音轨不兼容时优先保留视频画质；需要重编码时自动转换，完成后播放。
3. 选择「识别模式」——**流式实时**（默认，边识别边出字幕）或 **整片批量**（先整段识别再显示）。
4. 选择 Whisper 模型与原声语言（自动检测 / 日语 / 英语 / 中文 / 法语 / 意大利语），点击「开始实时识别」/「生成字幕」。
5. 首次翻译会下载 Qwen2.5-7B 翻译模型（约 4.4GB），之后离线可用。
6. 识别完成后双语字幕随播放显示；点击「导出字幕」在同目录生成 `.zh.srt` / `.zh.vtt`。

## 播放与字幕操作

- 音量、静音、倍速、亮度和字幕样式会自动保存，切换视频或重启后继续使用。
- 点击「导入字幕」或拖入 SRT/VTT 文件；视频同目录的同名字幕会自动加载。外部字幕保留全部文本行，支持 UTF-8、UTF-16 和常见中文编码。
- 列表支持搜索、按名称自然排序（例如第 2 集排在第 10 集之前）。控制条提供上一集／下一集，在设置中可开启「播完自动播放下一集」。
- 播放控制栏中的倍速、亮度、精简播放和全屏按钮位于同一排；倍速按钮直接显示当前速度，点开可选 0.5×–2×，选择后即时生效并提示；点击亮度可直接调节并恢复原始亮度。
- 鼠标悬停在进度条上（或拖动时），指针上方会显示该处对应的时间，方便精确跳转；悬停期间底栏不会自动收起。
- 底栏不会挡画面：鼠标移入才出现，鼠标离开播放区立即隐藏，空闲约 2.6 秒后自动收起，进入全屏时先清空控制栏与光标，移动鼠标再唤出。正在调节亮度或选择倍速时不会误隐藏。
- AI 翻译拦截模型说明、分析和开场白，单独重试对应字幕；重试仍失败时保留原文，已保存的 AI 字幕加载时也会隐藏这类旧译文。
- 快捷键：空格播放／暂停，← → 跳转 5 秒，Shift + ← → 跳转 30 秒，↑ ↓ 音量，F 全屏，V 静音，P / N 上下集，⌘ / Ctrl + O 打开视频，[ / ] 调整字幕时间，M 精简模式。
- 全屏时自动隐藏鼠标；移动鼠标后立即显示，静止 2.6 秒再次隐藏，退出全屏恢复正常显示。
- 切换视频自动取消旧字幕任务，取消后的结果不会写入新视频；识别临时音频在任务结束后清理。
- **识别可以中断续做**：识别过程中点「停止生成」或直接关闭应用，已识别的部分会写入断点（批量模式每片、流式模式每约 48 秒落一次盘）。下次打开同一个文件，右上角按钮会变成「继续识别 N%」，点一下从断点接着识别，已完成的句子不会重跑、也不会丢。想从头来过，用字幕菜单里的「清除识别进度（重新开始）」；源文件被修改（重新下载 / 剪辑）后断点会自动失效。

## 视频格式兼容

两版均支持打开、拖入和递归导入音频：MP3、M4A/M4B、AAC、WAV、FLAC、OGG、Opus、AIFF、WMA 等。纯音频显示音乐界面与文件名，可使用播放 / 暂停、跳转、音量、倍速、播放进度恢复和连续播放，也可对语音音频生成 AI 双语字幕。带封面的音频按音频处理。

Vue / Electron 版对常见 MP3、AAC/M4A、PCM WAV、FLAC、Vorbis/Opus 音频优先直接播放；其他编码自动重封装或转换为 AAC，不生成视频画面。原生 macOS 版由 libmpv 直接解码。

所有入口（拖入、文件选择、播放列表）都会检测实际流信息，不再仅凭 `.mp4` 后缀判断兼容性。

- H.264 8 位 MP4、受支持的 WebM / AV1 等优先直接播放。
- H.264 / VP9 / AV1 等可复用的视频流优先重封装，避免画质损失。
- 视频可复用但 DTS / AC-3 / PCM 等音轨不兼容时，只转换音频为 AAC 双声道。
- HEVC、10 位 H.264、MPEG-2 / MPEG-4、WMV、ProRes 等自动转为 H.264 8 位 `yuv420p` + AAC；奇数尺寸会调整为偶数尺寸，无音轨的视频也可处理。
- 直接播放或重封装后仍遇到设备解码错误，会自动升级到完整转码一次；再次失败显示错误，避免无限重试。
- 转换只选择默认视频和音轨（没有默认标记时选择第一条），跳过封面、附件和字幕流。原文件不改动，AI 字幕及观看进度仍关联原文件。

文件选择和文件夹扫描增加了 MTS、MPEG、VOB、3GP、RM/RMVB、MXF 等入口。实际可解码范围取决于随应用打包的 FFmpeg；格式后缀出现在列表中不代表每个编码变体都能播放。

转换结果存于 Electron `userData/cache/transcoded`。缓存按源文件路径、大小、修改时间和处理模式区分；只发布完整成功的结果，取消或失败后删除临时文件。默认约 20 GB，按最近使用时间清理；当前播放的文件保留，因此单个超大视频可能使缓存暂时超过上限。

媒体探测、重封装、音轨转换和完整转码共用一条队列，同一时间最多执行 1 个兼容处理任务。切换视频或点击「取消」会停止旧任务，等待其 FFmpeg 进程退出后再处理新视频；快速连续切换时，尚未开始的旧任务会直接跳过。正常退出窗口也会取消任务。已完成的缓存会保留，未完成的转码不能断点续传，再次打开时需要重新处理。取消转换不会解除当前播放缓存的保护，切换视频时才释放。

### 兼容性验证

```bash
npm run typecheck
npm test                # 实际编码样本、缓存、Range 流、字幕解析和设置校验
npm run test:playback    # 构建后启动独立测试配置的 Electron，验证界面自动播放、拖动和失败回退
```

播放器测试需要桌面图形环境。测试使用临时目录，不改动日常使用的播放列表或模型；跨平台发布前应分别在 macOS / Windows 运行。

## 打包分发

```bash
pnpm run build:mac         # macOS dmg（需开发者证书才会签名；无证书则跳过）
pnpm run build:mac:adhoc   # macOS .app + ad-hoc 签名（免费，本机可用）
pnpm run build:mac:release # macOS arm64 ZIP，签名后归档，可用于 Releases
pnpm run build:mac:all     # 一条命令：编译引擎 → 构建 → 签名 → 归档 → 出校验和
pnpm run build:win         # Windows nsis
```

### macOS 安装包

macOS 包**只能在 macOS（Apple Silicon）上构建**。`electron-builder --mac` 在 Windows / Linux 上会直接报 `Build for macOS is supported only on macOS`：DMG 依赖 `hdiutil`，签名依赖 `codesign`，引擎依赖 `otool` / `install_name_tool`，AI 二进制也必须是 Mach-O。

前置：Xcode Command Line Tools（`xcode-select --install`）、CMake（`brew install cmake`）、Node 22.12+、pnpm 10.26+。

```bash
pnpm run build:mac:all   # 一条命令跑完全流程
```

该脚本会依次检查工具链、安装依赖、编译 whisper.cpp / llama.cpp 到 `resources/bin/darwin-arm64/`、构建 `.app`、ad-hoc 签名并归档 `dist/PandaPlayer-Electron-<版本>-arm64-mac.zip`，最后输出 `dist/SHA256SUMS.txt`。

没有 Mac 时用 CI：推一个 `v*` 标签，或在 GitHub Actions 里手动运行 `Build Installers` 并选择 `macos`，`.dmg` / `.zip` 会作为 Artifact 产出（见 `.github/workflows/build.yml`）。

### Windows 安装包

Windows 版依赖 Windows 原生编译的 whisper.cpp / llama.cpp 二进制，**必须在 Windows 环境（或 CI）里构建**，不能跨平台交叉编译。

**方式一：GitHub Actions（推荐，最省事）**

已内置 [`.github/workflows/build.yml`](.github/workflows/build.yml)。把代码推到 GitHub 后：

1. GitHub 仓库 → Actions 标签页。
2. 手动点「Run workflow」（或推一个 `v*` 标签）。
3. 等几分钟，Windows 的 `.exe` 安装包和 macOS 的 `.dmg` 会作为 Artifact 下载。

**方式二：本地 Windows 机器**

前置：Git、Node 22.12+、pnpm 10.26+、[Visual Studio Build Tools](https://visualstudio.microsoft.com/visual-cpp-build-tools/)（C++ 桌面开发负载）或 MinGW、CMake。

```powershell
.\scripts\build-win.ps1   # 一条命令：装依赖 → 编译 whisper/llama → 出 NSIS 安装包
```

产物在 `dist/*.exe`。

**方式三：macOS 上交叉编译（llvm-mingw）**

在 macOS 上下载 llvm-mingw 后用交叉编译产出 Windows 二进制（CPU 版，无 GPU 加速），再 `electron-builder --win --x64`：

```bash
curl -L -o .cache/llvm-mingw.tar.xz https://github.com/mstorsjo/llvm-mingw/releases/download/20260826/llvm-mingw-20260826-ucrt-macos-universal.tar.xz
node scripts/build-win-cross.mjs   # 交叉编译 whisper.cpp + llama.cpp
```

> 注：交叉编译为 CPU 版；要 GPU 加速（CUDA）仍需 Windows 原生编译。

### 签名与分发（免费方案）

- **ad-hoc 签名（免费）**：`pnpm run build:mac:adhoc` 会生成 `.app` 并用 `codesign --deep --sign -` 正确密封（正确 bundle id + 密封资源）。本机可正常使用。
- **分发给他人（免费）**：见 [`homebrew/README.md`](homebrew/README.md)，走 Homebrew Cask，`brew` 自动处理隔离属性，用户无警告安装。
- **双击即用、零警告**：需 $99/年的 Apple Developer Program（Developer ID + 公证），这是唯一官方信任来源，无免费替代。

注意事项：

- 打包前需先执行 `pnpm run build:whisper`，把目标平台的二进制放入 `resources/bin/<platform>-<arch>/`（`electron-builder` 会随 `extraResources` 打包）。
- Windows 原生打包会补齐 MSVC、OpenMP 与 OpenSSL 运行库，并在精简 PATH 下检查三个 AI 引擎能否启动。`Verify Windows Installer` 工作流还能解包指定构建产物，检查应用版本、x64 架构和包内引擎启动；该工作流仅使用只读仓库权限，发布由本机 CLI 完成。
- `ffmpeg-static` 的二进制按当前安装平台下载，**跨平台打包需在对应平台（或 CI）各跑一次依赖安装**，或改为手动放置 ffmpeg 二进制。
- whisper 模型与 Qwen 翻译模型体积较大，默认不打包进安装包；用户首次运行按需下载，或自行预置到 `resources/models/`。

## 已知限制 / 后续方向

- 流式识别采用「ffmpeg 持续解码 + 能量 VAD 分段 + whisper-server 逐段」，边识别边出字幕（近实时）。能量 VAD 对背景音乐/噪声的鲁棒性一般，可换成 Silero VAD（`vad.ts` 接口保持不变）。
- 播放仍使用 Chromium，兼容层通过 FFmpeg 重封装、转换音轨或完整转码扩展格式支持。完整转码需先处理完视频，尚未实现 mpv / VLC 式的实时原生解码；大文件首次打开可能较慢。HDR 转 SDR 色调映射、多音轨切换、内嵌 ASS/PGS 字幕渲染尚未实现。
- NLLB 翻译为通用模型，对口语/动漫台词偶有直译；可替换为更强的本地模型或在线 API（架构上翻译层已隔离，改 `translate.worker.ts` 即可）。
- 可增强：字幕样式（ASS）、断句优化、Windows CUDA 加速、Silero VAD、字幕编辑器。

## 常见问题

- **提示找不到 whisper 二进制**：先运行 `pnpm run build:whisper`。
- **启动识别时报退出码 `3221225501` / `-1073741795` / `0xC000001D`（STATUS_ILLEGAL_INSTRUCTION）**：AI 引擎二进制使用了当前 CPU 不支持的指令集，最常见是 **AVX-512**——Intel 第 12 代及以后的消费级 CPU（如 i5-13400F）已禁用 AVX-512。日志通常停在 `whisper_model_load` 打印完 `vocab = ...`、`whisper_backend_init_gpu: device 0: CPU` 之后。用 `GGML_NATIVE=OFF`（并显式 `GGML_AVX512=OFF`）重新编译引擎即可；仓库中的 `build:whisper` / `build:llama` 已默认加上这两个参数。已安装的发布版本遇到此问题，需替换 `resources/bin/win32-x64/` 下的引擎二进制，或设置 `WHISPER_SERVER_BIN` / `LLAMA_SERVER_BIN` 指向兼容的构建。
- **提示模型未下载**：运行 `pnpm run download:model medium` 或在界面点击「下载模型」。
- **下载模型报 `fetch failed` / 下载中途自动暂停**：国内访问 huggingface.co 经常超时或限速。本项目已默认使用**多源轮换**：`hf-mirror.com` → `aifasthub.com` → 官方站（路径与官方完全一致），某个源失败或连续 20 秒无数据会自动断开并切换源重试，且从 `.part` 断点续传、保留进度百分比。也可自行指定源（逗号分隔多个）：
  ```bash
  pnpm dev   # 默认多源
  HF_ENDPOINT=https://aifasthub.com,https://hf-mirror.com pnpm dev
  HF_ENDPOINT=https://hf-mirror.com pnpm run download:model medium
  ```
  Windows（PowerShell）临时设置：`$env:HF_ENDPOINT="https://aifasthub.com,https://hf-mirror.com"`。翻译 worker 使用 `VITE_HF_ENDPOINT` 覆盖（默认 `hf-mirror.com`）。
- **翻译模型首次加载慢**：NLLB 首次从 HuggingFace 下载（已走镜像），之后缓存到本地，离线可用。
- **ONNX WASM 需要联网**：当前 `onnxruntime-web` 的 `.wasm` 默认从 CDN 加载；如需完全离线，请把 `node_modules/onnxruntime-web/dist/*.wasm` 复制到本地并通过 `env.backends.onnx.wasm.wasmPaths` 指定（见 `translate.worker.ts`）。
