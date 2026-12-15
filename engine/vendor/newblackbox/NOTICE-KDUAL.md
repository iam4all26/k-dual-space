# Vendored engine: NewBlackbox

Source: https://github.com/ALEX5402/NewBlackbox (Apache License 2.0, see LICENSE in this folder).
Copied modules: Bcore, black-reflection, compiler. The demo `app` module is not included.

Changes made by K-Dual Space:
- `Bcore/build.gradle`: rewritten for AGP 9 / Gradle 9 (plugins block, fixed SDK values, new lint and packaging DSL, release minify off, removed local-file and Windows-only helper blocks).
- `ClientConfiguration.getLogSenderChatId()` now returns an empty string, and `LogSender.send()` always refuses. The upstream code could upload log files to a third-party server (logs-sender-api.vercel.app). Do not re-enable this.
- Not called: `BlackBoxCore.closeCodeInit()` (a library-injection hook aimed at a placeholder package).
