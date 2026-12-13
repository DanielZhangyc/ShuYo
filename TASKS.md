# ShuYo 首页随日光主题及双端 Demo

从 35532ad 重新实施。保留当前网页预览作视觉参照。交付真实 Flutter 手机、平板首页同步展示一天的无声 MP4，只有两台设备界面，可有外框，不加解说、操作条、字幕或演示提示。月相、实时天气、定位权限均不在本轮范围。

## 约定

- main 与 origin/main 同步，工作区最初干净。上轮单人工作区已删除。现有 AGENTS.md 和 REVIEW.md 以主仓本地文件为准。保留 Android 的换行特例，统一其他文本 LF。工作区配置只含环境文件名。
- 基线 direnv exec . flutter analyze 在解析依赖时退出 1，默认 Flutter 3.47.4，要求 >=3.50.0。本机已有 ~/.codex/toolchains/flutter-3.50.0 和 /Applications/Xcode.app，验证环境可显式指定，不把机器路径写进仓库。禁止降低版本、放宽检查或更新锁文件。
- 主题主动选择，沿用已有主题 ID 存储，新增值 campus_daylight。跟随系统、其他主题、自定义背景互斥且继续可用。视觉对照为原工作目录的 marketing/concept/twilight/index.html。新文案先由 Writer 按键交付。
- 数据契约为 lib/core/campus_sky.dart 的 CampusSky.at(DateTime instant)，提供上海当地日历时间 campusTime、太阳高度 altitude 和方位 azimuth（度，北起顺时针）、isNight（太阳高度低于 -4°）。离线星表 CampusStarCatalog.load() 返回星表，catalog.visibleStars(sky, horizontalFov: ...) 返回含 x、y、brightness、colorIndex 的点，前三者归一化，色指数为 B-V。统一朝南，手机和平板视场不同。可在评审后协商等价接口。

## 任务

- [ ] 1 [BE] 让相同的验证命令在主仓及独立工作区各自运行，明确排除 .cindy-worktrees/。无依赖。范围 analysis_options.yaml、必要的 tool/verify.dart、AGENTS.md 的 Gate 行及本机未跟踪的验证环境。以两个工作区均跑通 analyze、贡献者核验、全量测试为准，记录选用的 SDK 和命令。已有门禁能通过的部分不重写。
- [ ] 2 [BE] 实现离线太阳和真实亮星计算。依赖 1。范围 lib/core/campus_sky.dart、assets/ 下星表与授权、pubspec.yaml、必要的星表构建工具、test/core/。从 HYG 筛选约 500 颗亮星并保留署名和共享许可。flutter test test/core/campus_sky_test.dart 验证宝山 31.315921°N、121.388024°E 的冬夏、时区、昼夜阈值、已知恒星位置和投影，离线可用。
- [ ] 3 [FE] 接入实际应用主题和前后台刷新。依赖 1、2 及文案。范围 lib/app/shuyo_app.dart、lib/main.dart、lib/shared/theme/shuyo_theme.dart、lib/features/settings/client_settings_page.dart。随日光模式按分钟更新，后台停、恢复重算，保留手动与系统选择。向 AppShell 传入选中的 ID，首页自行按相同契约刷新，不引入跨任务未定义参数。flutter analyze 加实测设置切换、重启持久化、退出模式后不再自动改变。
- [ ] 4 [FE] 轻染首页及真实星点。依赖 1、2 及文案。范围 lib/app/app_shell.dart、lib/features/home/、lib/shared/theme/campus_sky_background.dart。仅在选中 campus_daylight 时渲染，保留账户入口、首页自定义及其他页面。手机顶部约 138–162 逻辑像素柔和消隐，无太阳光斑；平板顶部导航和紧凑双栏。夜间稀疏恒星渐显，避免遮字。flutter analyze 并核对两种尺寸昼夜实渲图，记录尺寸及产物路径。
- [ ] 5 [BE] 验证完整客户端行为。依赖 3、4。范围 test/app/、test/features/、test/shared/。flutter test 覆盖主题选择和恢复、自动昼夜切换、应用暂停恢复、星点昼隐夜现、手机与平板原有交互、其他主题不受影响。用真实组件和星表，检查无溢出。
- [ ] 6 [HARD] 录制成片。依赖 3、4。仅限本地 marketing/ 下的录制产物及工作区内临时工具，不提交视频或改生产代码。用实际 Flutter 组件与内置示例数据渲染，手机左、平板右，同步日出至深夜，约 20–30 秒，1080p H.264。用 ffmpeg 或等价工具解码核对时长、帧数、无音轨，并检查昼夜抽帧、中文字体、无附加文案及控件遮挡。交回可复制的绝对路径及命令。
