# 熊猫播放器 · 原生 macOS 版

独立于 Electron 版本的 Swift 工程。使用 SwiftUI / AppKit 构建界面，libmpv 实时解码和渲染视频，不需要先把整部电影转换为 MP4。

## 当前功能

- 多格式播放：MKV、MP4、AVI、MOV、WebM、TS/M2TS、WMV、FLV、MPEG、VOB、RMVB、MXF 等入口。实际编码支持由加载的 libmpv / FFmpeg 决定；不保证所有损坏、加密或特殊编码文件都能播放。
- 音频播放：MP3、M4A/M4B、AAC、WAV、FLAC、OGG、Opus、AIFF、WMA、APE 等；支持打开、拖入、访达打开和递归导入。纯音频显示音乐界面，可调节音量、倍速、进度和生成 AI 双语字幕；嵌入封面不会被当成视频。
- 播放列表、文件夹递归导入、自然排序、搜索、最近播放、观看进度恢复、自动下一集、单片循环。
- 播放 / 暂停、精确拖动、倍速、音量、静音、全屏、窗口置顶、画面比例和 PNG 截图。底栏的倍速按钮显示当前速度，点开是 0.5×–2× 的速率网格，选择后立即生效并提示，速度会被记住。鼠标悬停在进度条上或拖动时，指针上方会显示该处时间；悬停底栏期间不会自动收起。
- 底栏浮在画面上，不占用视频高度：鼠标移入播放区才出现，鼠标离开立即收起，空闲约 2.6 秒自动隐藏，进入全屏时先清空控制栏与光标，移动鼠标再唤出；亮度或倍速面板打开期间不会误隐藏。
- 多音轨、内嵌字幕、外部 SRT/ASS/SSA/VTT/PGS 字幕、字幕大小和时间偏移。
- 五种画面预设：原片、清晰自然、影院、动画、低清优化。
- EWA Lanczos 高质量放大、轻度锐化、去色带、hqdn3d 降噪、去隔行、亮度 / 对比度 / 饱和度 / Gamma。
- HDR → SDR 色调映射；当前视频输出为 SDR，不输出原生 EDR / Dolby Vision。
- 原片对比和画面设置记忆。所有处理只影响观看，不修改视频文件。
- 参考 Vue 版的深色与蓝色主题，左侧播放列表 / 历史、主工具栏保留 AI 字幕入口，任务状态仅在运行时显示。
- 后台递归扫描多层子文件夹，按完整路径自然排序，重叠目录与重复文件自动去重，无 10,000 文件截断。
- Whisper + Qwen 完全本地识别翻译：流式逐段、整片批量、导入 SRT/VTT 后翻译，双语 / 原文 / 中文字幕及 SRT/VTT 导出。
- 翻译使用字幕 ID 与结构约束保持逐条对应；有效译文即时保存，缺失 / 空白项最多单独重试两次。仍失败的条目保留原文并继续后续字幕，结束后可点击「重试翻译」仅补译未完成项。
- 拦截「用户提供了额外信息」「以下是译文」等模型说明并单独重试，旧缓存中的这类内容会隐藏并清理；原台词本身谈到用户、信息或翻译时保留正常译文。
- 识别语言选择（自动检测、日语、英语、中文、法语、意大利语）、模型下载与目录选择、字幕缓存恢复、切换视频取消旧任务、退出清理 AI 进程。
- 原生版使用蓝紫立体图标、Vue 版使用青绿几何图标，均包含熊猫、AI 神经节点与视频播放元素（PNG / ICNS / ICO），兼容旧版已有模型与 Lumen 播放列表。

画质增强是实时缩放和画面后处理，**尚未包含神经网络超分辨率、补帧或 AI 修复**。识别和翻译已迁入；AI 引擎与 FFmpeg 随应用打包，模型首次按需下载，或复用旧版已下载模型，不将视频上传到网络。

## 构建运行

完整安装包要求 Apple Silicon + macOS 26 或以上：当前复用的 Whisper / llama.cpp 原生二进制最低部署版本为 26.0，构建会验证此约束。界面源码的 SwiftPM 目标仍为 macOS 14，但要支持旧系统的完整 AI 功能，需要另外重编译兼容版本的引擎。只需要包含 macOS SDK 的 Swift 工具链 / Command Line Tools；也可用 Xcode 打开本目录的 `Package.swift`。

首次克隆仓库时，先在**仓库根目录**准备引擎与构建依赖。`resources/bin`、模型、安装包和构建缓存均不进入 Git：

```bash
# 已安装 Xcode Command Line Tools、Node.js 和 pnpm 的前提下
brew install cmake mpv
pnpm install
pnpm run build:whisper
pnpm run build:llama
node scripts/prepare-mac-resources.mjs
```

以上命令复用仓库已有的引擎构建脚本；`pnpm install` 同时准备 FFmpeg。AI 模型无需预先放入源码目录，运行应用后可在「设置 → 字幕与 AI」中下载，或选择已有模型目录。然后构建原生应用：

```bash
cd native-macos
./scripts/build-app.sh
open build/熊猫播放器.app
```

构建产物：`native-macos/build/熊猫播放器.app`。首次编译系统 SwiftUI 模块可能需要较长时间。

播放器动态寻找引擎，顺序为：

1. `PANDAPLAYER_LIBMPV` 指定的库。
2. App 内 `Contents/Frameworks/libmpv.2.dylib`。
3. Apple Silicon / Intel 的 Homebrew libmpv。
4. **仅 Debug 构建**：本机已安装 IINA 的 `Contents/Frameworks/libmpv.2.dylib`。

当前机器已安装 IINA，Debug 版可直接运行；不会修改 IINA，也不会复制它的二进制。其他机器可通过 `brew install mpv` 准备引擎。使用自定义库时，应让依赖的 `@rpath` 能正确解析。

构建脚本使用 SwiftPM 原生构建后端，兼容当前机器只安装 Command Line Tools 时的构建环境，无需下载第三方 Swift 包。

## 独立安装包

一键生成包含播放引擎的 Release 应用、DMG 和 ZIP：

```bash
./scripts/package-mac.sh
```

产物位于 `dist/PandaPlayer-0.3.4-arm64-mac.dmg` 和同名 ZIP。默认优先查找 Homebrew 的 libmpv，本机没有时使用已安装 IINA 的播放运行库。安装后不再依赖 IINA、旧版播放器或 Homebrew。仅复制所需动态库，保留来源与依赖致谢，并检查包内链接和签名。当前完整包面向 Apple Silicon，最低 macOS 26；未作 Apple 公证。

准备自己可再分发的 libmpv 构建，然后：

```bash
CONFIGURATION=release BUNDLE_MPV=1 \
  PANDAPLAYER_LIBMPV=/opt/homebrew/lib/libmpv.2.dylib \
  ./scripts/build-app.sh
```

脚本递归打包非系统 dylib、调整加载路径，并作本机 ad-hoc 签名。**公开发布前**需要检查 mpv / FFmpeg 等实际构建的许可证、附上所需许可和源码材料，并完成 Developer ID 签名与公证。现有仓库的 MIT 声明不能覆盖这些依赖；详见 [THIRD_PARTY.md](THIRD_PARTY.md)。一键打包只在本地生成文件，不上传或发布。

## 简洁界面（0.3.1）

主界面保留视频、播放列表、播放控制和 AI 字幕按钮。顶部参数栏、常驻模型信息、媒体信息行与重复说明已收起，空闲时不显示任务状态。

- 右上角齿轮或 `⌘,` 打开设置，分为「字幕与 AI、画面、声音、播放」。
- 模型管理、识别模式、原声语言、字幕大小 / 偏移、画质增强、音轨、窗口置顶、循环和媒体信息统一放入设置。
- 底部字幕图标快速切换显示方式、导入 / 翻译 / 导出字幕。
- 亮度、精简播放和全屏按钮位于同一排；亮度按钮展开调节滑块。精简播放隐藏标题栏与列表，鼠标移动唤出控制条，按 Esc 或再次点击按钮还原。
- 列表右上角 `+` 添加视频或文件夹，包含全部子文件夹；排序和清空也在此菜单。
- 快进 / 后退保留键盘方向键，截图可从设置或文件菜单访问。

## 全屏切换稳定性（0.3.2）

全屏的标题栏、侧栏和控制栏布局现在在系统动画开始前完成，动画结束时只确认状态，不再第二次改变视频边距。自定义标题栏统一管理顶部空间，窗口缩放时同步刷新子视图；OpenGL 画布尺寸与渲染视口在同一把上下文锁下提交，避免旧尺寸画面闪回。

全屏回归增加几何检查：进入和退出动画结束后不再发生额外边距跳变、控制栏显隐不改变视频区域、过渡期间视频不越出窗口。测试窗口不保存到实际用户的窗口偏好中。详见 [切换几何记录](Tests/Performance/fullscreen-v0.3.2.json)。

## 全屏与渲染性能（0.3.1）

视频使用独立串行队列渲染；libmpv 帧通知合并处理，界面主线程不再逐帧绘制或等待显示时机。窗口尺寸与 Retina 比例变化通过 OpenGL 上下文锁同步；全屏控制栏覆盖在画面上，显示或隐藏时不改变视频区域尺寸。连续点击全屏会等待当前切换完成，退出时先释放渲染上下文再销毁播放引擎。

可追加真实 1080p / 4K 全屏回归：

```bash
PANDAPLAYER_FULLSCREEN_TEST=1 ./scripts/test.sh
```

会生成测试视频并连续进入 / 退出全屏，记录切换耗时和主线程心跳延迟，检查期间继续出帧、渲染器不重建、实际像素非黑、快速重复点击及暂停后调整窗口的重绘。测试需要图形登录会话，使用独立资料库。

本机 Apple M1 Pro 的生成测试片实测：1080p 四次切换从约 1.4–6 秒降到约 0.68–0.76 秒；4K 修复后约 0.71–0.80 秒。该结果包含 macOS 自带全屏动画，详见 [原始测量记录](Tests/Performance/fullscreen-v0.3.1.json)。

## 快捷键

| 操作 | 快捷键 |
| --- | --- |
| 打开视频 / 文件夹 | ⌘O / ⇧⌘O |
| 播放 / 暂停 | 空格，或点击画面 |
| 快进 / 后退 | ← / →（视频获得焦点时 Shift 为 30 秒） |
| 音量 | ↑ / ↓（视频获得焦点时） |
| 全屏 | ⌃⌘F，或双击画面；视频获得焦点时 F |
| 上 / 下一个 | ⌘[ / ⌘] |
| 加载字幕 | ⌘L |
| 字幕提前 / 延后 | [ / ]（视频获得焦点时） |
| 保存截图 | ⇧⌘S |
| 原片对比 | ⌘B |
| 播放列表 / 画面设置 | ⌘1 / ⌘2 |
| 设置 | ⌘, |

## 验证

```bash
./scripts/test.sh
```

包括 78 项核心逻辑检查，以及用仓库现有 FFmpeg 生成真实 H.264/AAC、H.264/AC-3 MKV、HEVC 10-bit、VP9 WebM、MPEG-4 AVI、多音轨和 ASS 字幕测试片。集成测试直接调用 libmpv，验证解码、时长、跳转、暂停和画面预设属性。

翻译控制器的故障注入检查无需下载模型，使用 Python 3 在本机模拟漏译、空译文和截断输出，检查部分结果保存、后续字幕继续处理、缓存恢复和仅补译未完成项：

```bash
./scripts/test-translation.sh
```

已有 Qwen 模型时，可追加真实模型的多批字幕检查（含换行、引号、日语、重复文本和已有译文）：

```bash
.build/debug/PandaPlayer --ai-test --translation-cases /absolute/path/to/english-speech.mp4
```

已有 Whisper large-v3-turbo 与 Silero VAD 模型时，可运行真实 AI 服务回归检查（传入一段英语语音视频）：

```bash
.build/debug/PandaPlayer --ai-server-test /absolute/path/to/english-speech.mp4
```

检查静音首段、手动 / 自动语言、极短静音、正常语音、语音后静音、请求中途引擎退出和取消任务。Whisper 启动时关闭额外的语言概率计算，避免 VAD 过滤掉全部音频后在生成 JSON 时崩溃；正常识别的语言自动检测保留。

在可访问图形服务的登录会话中，可追加 GPU 和窗口集成测试：

```bash
PANDAPLAYER_RENDER_TEST=1 PANDAPLAYER_WINDOW_TEST=1 ./scripts/test.sh
```

GPU 测试将真实视频渲染到离屏帧缓冲，检查有效画面、调节后的像素变化以及原片恢复。窗口测试会打开原生窗口、播放生成的 MKV，验证视频视图确实产生帧，随后自动退出；使用独立测试资料库。它们不截取用户桌面。菜单点击、拖放与全屏交互仍需在本机进行人工验收。

## 工程结构

```text
Sources/
  PlayerCore/        媒体类型、预设、属性校验、时间与恢复策略
  CMPV/              libmpv 稳定 C ABI 的最小动态桥接
  PandaPlayer/
    MPVEngine.swift  引擎加载、命令、事件与播放状态
    VideoSurface.swift  原生 OpenGL 视频视图、Retina、键盘和全屏鼠标
    PlayerStore.swift   播放列表、持久化、画面设置和字幕音轨
    ContentView.swift   主窗口与播放控制
    AppSettingsView.swift  字幕与 AI / 画面 / 声音 / 播放设置
    PictureInspector.swift  画面设置内容
Tests/PlayerCoreTests/
Resources/Info.plist
scripts/              构建、依赖打包、测试
```

视频通过 libmpv 的稳定 OpenGL render API 嵌入 AppKit；该 API 对应 mpv 的 `gpu` 渲染路径。OpenGL 在 macOS 已弃用，但当前仍可用。这一版优先验证格式兼容性和实际观看能力；未来可单独替换视频渲染层，不影响资料库和播放业务逻辑。

数据存放于 `~/Library/Application Support/PandaPlayer/library.json`，偏好存放于应用的 UserDefaults。测试可用 `PANDAPLAYER_STATE_DIR` 指定独立资料库目录。
