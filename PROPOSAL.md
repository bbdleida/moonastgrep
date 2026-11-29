# MoonAstGrep 项目申报书

## 基本信息

MoonAstGrep 由 GitHub 用户 `bbdleida` 负责，采用 MIT 许可证。初验功能版本 `ba5c595` 包含 13 个独立提交。项目参考 ast-grep 的模式语义，用 MoonBit 独立实现匹配器。[公开仓库](https://github.com/bbdleida/moonastgrep)

## 项目简介与选题原因

批量迁移 API 前，经常要先查清一个调用出现在哪些文件、每处传了什么参数。MoonAstGrep 让开发者直接用目标语言写搜索模式。例如 `log($ARG)` 会找到对应的调用，并把实参、命中原文和位置一并返回。MoonBit 生态里，moongrep 面向 MoonBit 源码做结构搜索和污点分析，Tree-sitter 提供解析器和 S 表达式查询。MoonAstGrep 在这套解析器上实现了 JavaScript、TypeScript、Python、Go 和 Rust 的代码式模式搜索。[moongrep](https://mooncakes.io/docs/moonbit-community/moongrep) · [Tree-sitter](https://mooncakes.io/docs/moonbit-community/treesitter/)

仓库为五种语言各准备了一个可运行的搜索样例。以 JavaScript 为例，下面的命令在 `examples/javascript.js` 中找到一处调用 `log("JavaScript")`，命中的 UTF-8 字节范围是 `[25, 42)`，`ARG` 捕获到字符串字面量 `"JavaScript"`。

```sh
moon run --target js cmd/mag -- run -p 'log($ARG)' -l js --json examples/javascript.js
```

## 预期使用场景

- **迁移旧 API**。在 JS 和 TS 项目里用 `oldApi($A, $B)` 找出调用点，按文件核对实参。后续用捕获值生成新接口的替换预览。
- **检查团队约定**。搜索 `src/` 下的 `console.log($$$ARGS)`，定位留在业务代码里的调试输出。后续用 YAML 固化目录范围和规则，并将结果作为 SARIF 报告交给 CI。
- **辅助编程代理重构**。代理先读 `mag run --json` 返回的文件、字节范围和捕获值，把候选修改交给开发者审阅。

## 功能规划与边界

初验版已交付文件和目录搜索、单节点与多节点捕获、文本和 JSON 输出。终验计划支持基于节点类型、父子关系和组合条件的 YAML 规则，并在项目范围内执行规则扫描。重写模板用捕获值生成替换内容，应用前会检查重叠改动并给出差异预览。终验还将交付 SARIF 输出并发布到 `mooncakes.io`。规则匹配和重写以单个文件的语法树为单位，类型与符号解析由对应语言的工具链处理。

## 技术路线与验证方式

源码和模式用同一套 Tree-sitter 语法解析。匹配器先按节点类型筛选候选，再比较子树和叶子文本。同名变量要求语法结构相等，因此两处实参的空格不同也能匹配。`$$$ARGS` 从最短的候选序列开始尝试，后续节点匹配失败时再回溯，超过步数上限会报错。默认的 Smart 模式允许目标多出 `async` 这类匿名记号，Cst 模式会逐个比对。搜索结果按字节位置排序，嵌套调用可以各自命中。

初验测试覆盖五种语言、同名捕获、空参数列表、嵌套调用、非法模式和 UTF-8 字节范围。Linux、macOS 和 Windows 的 CI 均通过，Native 和 JS 每个平台各 25 项，Wasm-GC 每个平台 23 项。三平台也实跑了 Native CLI 并核对工作区格式与公开接口。终验计划以 ast-grep 0.51.3 为对照，验证至少 300 组搜索、规则和重写样例，目标一致率至少为 95%，并逐条记录差异原因。[初验 CI 记录](https://github.com/bbdleida/moonastgrep/actions/runs/46232482668)

## 参考来源与开源合规

- 代码式模式和元变量的行为参考 ast-grep（MIT）。[ast-grep](https://github.com/ast-grep/ast-grep)
- 解析运行时和五种语法模块来自 moonbit-community/treesitter（MIT）。语法模块保留上游许可证，固定版本记录在仓库中。示例和测试用例均为本项目编写。[运行时源码](https://github.com/moonbit-community/treesitter) · [语法模块来源](vendor/README.md)
