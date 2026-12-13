# ShuYo 首页随日光主题及双端 Demo

从 35532ad 重新实施。保留当前网页预览作视觉参照。交付真实 Flutter 手机、平板首页同步展示一天的无声 MP4，只有两台设备界面，可有外框，不加解说、操作条、字幕或演示提示。月相、实时天气、定位权限均不在本轮范围。

## 约定

- main 与 origin/main 同步，工作区最初干净。上轮单人工作区已删除。现有 AGENTS.md 和 REVIEW.md 以主仓本地文件为准。保留 Android 的换行特例，统一其他文本 LF。工作区配置只含环境文件名。
- 基线 direnv exec . flutter analyze 在解析依赖时退出 1，默认 Flutter 3.47.4，要求 >=3.50.0。本机已有 ~/.codex/toolchains/flutter-3.50.0 和 /Applications/Xcode.app，验证环境可显式指定，不把机器路径写进仓库。禁止降低版本、放宽检查或更新锁文件。
- 主题主动选择，沿用已有主题 ID 存储，新增值 campus_daylight。跟随系统、其他主题、自定义背景互斥且继续可用。视觉对照为原工作目录的 marketing/concept/twilight/index.html。新文案先由 Writer 按键交付。
- 数据契约为 lib/core/campus_sky.dart 的 CampusSky.at(DateTime instant)，提供上海当地日历时间 campusTime、太阳高度 altitude 和方位 azimuth（度，北起顺时针）、isNight（太阳高度低于 -4°）。离线星表 CampusStarCatalog.load() 返回星表，catalog.visibleStars(sky, horizontalFov: ...) 返回含 x、y、brightness、colorIndex 的点，前三者归一化，色指数为 B-V。统一朝南，手机和平板视场不同。可在评审后协商等价接口。

## 任务

- [x] 1 [BE] 已评审 4c9b475，合入 e2e0be6。仅 analysis_options.yaml 明确排除 .cindy-worktrees/**。独立工作区和主仓均用 Flutter 3.50.0、Dart 3.14.0、Xcode.app 运行 flutter analyze && dart run tool/update_contributors.dart --check && flutter test，均无分析问题、8 位贡献者快照有效、1215 项测试通过。独立工作区额外用编译错误探针验证排除范围。未改锁文件和本机默认环境。
- [x] 2 [BE] 实现离线太阳和真实亮星计算。依赖 1，独立工作区先开发，任务 1 合入后同步复验。范围 lib/core/campus_sky.dart、assets/ 下星表与授权、pubspec.yaml、必要的星表构建工具、test/core/。从 HYG 筛选约 500 颗亮星并保留署名和共享许可。flutter test test/core/campus_sky_test.dart 验证宝山 31.315921°N、121.388024°E 的冬夏、时区、昼夜阈值、已知恒星位置和投影，离线可用。 119091d 评审通过，合入 e170e07。专项 5 项通过，主仓分析无问题、贡献者快照有效、全量 1220 项通过。星表保留 500 颗，手机视场 90°、平板 150°，资产许可入口为 CampusStarCatalog.licenseAsset。太阳未计大气折射，恒星含一阶岁差，未计自行。
- [x] 3 [FE] 轻染首页及真实星点。依赖 1、2 及文案。范围 lib/app/app_shell.dart、lib/features/home/、lib/shared/theme/campus_sky_background.dart。AppShell 接收可空 CampusSky? sky，空值维持现状。首页只用传入快照，不另起时钟，日期、问候随上海时段变化且不受旧静态缓存影响。保留账户入口、首页自定义、演示提示及其他页面。手机顶部约 138–162 逻辑像素柔和消隐，无太阳光斑，平板顶部导航和紧凑双栏。夜间稀疏恒星渐显，避免遮字。flutter analyze、flutter test test/app 通过，双尺寸实渲验收在任务 5。 修复教师节长问候遮字，复审 ce75183 通过，合入 619e337。独立工作区 test/app 38 项通过，主仓分析通过、8 位贡献者快照有效、全量 1220 项通过。
- [x] 4 [FE] 接入实际应用主题和前后台刷新。依赖 3 及文案。范围 lib/app/shuyo_app.dart、lib/main.dart、lib/shared/theme/shuyo_theme.dart、lib/features/settings/client_settings_page.dart。ShuYoApp 单处采时，允许测试注入同一时刻，按分钟更新、后台停、恢复首帧重算。主题与 AppShell 共用同一 CampusSky，退出模式传 null，保留手动与系统选择。flutter analyze 和 flutter test test/features/settings 通过，任务 5 用集成测试验收切换与重启。 通过 LicenseRegistry 注册 CampusStarCatalog.licenseAsset。 63a971d 评审通过，合入 a39e89f，设置 36 项及临时生命周期和许可探针通过，主仓分析、贡献者核验和 1220 项测试通过。
- [x] 5 [BE] 验证完整客户端行为。依赖 4。范围 test/app/、test/features/、test/shared/。flutter test test/app/daylight_test.dart 覆盖选择、重启持久化、−4° 两侧及恢复首帧主题与首页同步、分时问候、退出自动模式、星点昼隐夜现、手机与平板原有交互及其他主题。使用真实组件和星表，报告双尺寸昼夜实际渲染命令、截图路径和溢出检查，再跑全量门禁。 加入上海 2026-09-10 20:00、390×810、顶部安全区 24 的长问候避让回归，确认顶部星点仍可见。 3d463b9 评审通过，合入 a7ca73d。专项 3 项通过，临时 flutter test build/daylight_render_test.dart 实渲 390×810 和 1210×834 昼夜无溢出。主仓分析、贡献者核验和 1223 项测试通过。偏好通过应用重建验证，未跑真实进程重启、模拟器或真机。
- [x] 6 [HARD] 录制成片。依赖 4。仅限本地 marketing/ 下的录制产物及工作区内临时工具，不提交视频或改生产代码。仅录制工具把内置示例数据传给普通 Flutter 首页，不走显示提示条的演示模式。手机左、平板右，共用一个可控时间，同步日出至深夜，约 20–30 秒，1080p H.264。用 ffmpeg -i 文件 -f null - 核对时长、帧数、无音轨，并检查昼夜抽帧、中文字体、无附加文案及控件遮挡。交回绝对路径及命令。Lead 在回收工作区前复制到主仓 marketing/ShuYo-Daylight.mp4，复核解码和 git check-ignore、git ls-files，确保未入 Git。 基于 069b223 的成片已复制至主仓并通过独立评审，SHA256 4f5d9f7713b833d1946f0b3f56ca3957be8b57343ced18001ee2f5c7dde211a3。全片解码 856 帧，28.53 秒，1080p H.264 30fps，无音轨，未入 Git。
- [x] 7 [HARD] 总评发现跨时区时普通首页日期和今日课程可能不一致。依赖 4、5。仅 lib/app/app_shell.dart 与 test/app/daylight_test.dart。先在 TZ=UTC flutter test test/app/daylight_test.dart 复现，再让两条课程摘要路径与随日光页头共用上海日历时间，跨日、恢复及进出模式及时刷新，保留其他主题原有行为。用已配置课表验证日期、课时与切换，并运行全量门禁。 2a55bc2 复审通过，合入 509f783。UTC 下修前周三课程缺失，修后主仓专项 3 项、分析、贡献者核验和全量 1223 项通过。普通首页使用缓存课表，在线同步路径仅静态核对。
