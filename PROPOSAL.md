# MoonAstGrep 初验申报草稿

- **项目与仓库** — MoonAstGrep，MIT 许可。[bbdleida/moonastgrep](https://github.com/bbdleida/moonastgrep)
- **已有基础** — 输入一段目标语言代码作为模式，搜索 JavaScript、TypeScript、Python、Go 或 Rust 的语法树，输出命中位置、源码和捕获结果。示例使用 `log($ARG)` 搜索五种语言中的调用。
- **应用场景** — 批量迁移 API 前先找全调用点。在 CI 中识别团队约定的写法。让编程代理获取可复核的结构化匹配结果，用于后续重构。
- **实现路线** — 用纯 MoonBit Tree-sitter 解析源码和模式，按 UTF-8 字节范围提取文本。同名变量按语法结构比较。多节点变量按左侧最短优先回溯，并限制作业步数。
- **后续目标** — 增加 YAML 规则、可预览的批量重写和 SARIF 报告。库的核心仍在 Native、JS 与 Wasm-GC 上验证。
- **来源与范围** — 参考 [ast-grep](https://github.com/ast-grep/ast-grep) 的模式语义，独立实现匹配器。使用 [moonbit-community/treesitter](https://github.com/moonbit-community/treesitter) 和上游 MIT 语法模块。
- **验证与文档** — README 提供 CLI 命令、五语言示例及可执行 API 文档测试。三平台 CI 配置运行三个后端的检查和测试。
