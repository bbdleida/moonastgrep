# MoonAstGrep 项目申报书

## 基本信息

MoonAstGrep 由 GitHub 用户 `bbdleida` 负责，采用 MIT 许可证。匹配器用 MoonBit 独立实现，初验功能对应提交 `ba5c595`。[项目仓库](https://github.com/bbdleida/moonastgrep)

## 项目简介与选题原因

批量换一个旧接口时，通常得先知道哪些文件用了它、每处传了什么参数。我想把搜索条件写得跟平时读的代码一样。比如写 `log($ARG)`，就能找到这类调用，再从 `$ARG` 里拿到传进去的参数。

现有的 moongrep 面向 MoonBit 源码，Tree-sitter 也提供了 S 表达式查询。MoonAstGrep 用 MoonBit 社区的 Tree-sitter 解析源码，在上面实现了一层直接用目标语言代码写模式的搜索。目前支持 JavaScript、TypeScript、Python、Go 和 Rust。[moongrep](https://mooncakes.io/docs/moonbit-community/moongrep) [Tree-sitter](https://mooncakes.io/docs/moonbit-community/treesitter/)

第一次在新环境里运行，先用 `moon update` 下载包索引。下面的命令在 JavaScript 示例里找到一处 `log("JavaScript")`。JSON 里能看到原始调用、UTF-8 字节范围 `[25, 42)`，以及 `ARG` 捕获到的字符串字面量 `"JavaScript"`。我也用同一个模式跑了另外四种语言的示例，每个文件都找到了一处调用。

```sh
moon run --target js cmd/mag -- run -p 'log($ARG)' -l js --json examples/javascript.js
```

## 预期使用场景

迁移接口时，可以先用 `oldApi($A, $B)` 查出 JS 和 TS 项目里的调用，再按文件核对两个参数。排查漏删的调试代码时，可以在 `src/` 下搜 `console.log($$$ARGS)`，参数有几个都能查。

如果重构由编程代理协助，可以让它读取 `mag run --json` 给出的文件和字节范围，定位候选改动，再由开发者确认。终验做完规则和报告后，团队也可以把这类检查写进 YAML，让 CI 定期执行。

## 功能规划与边界

初验版能搜单个文件或整个目录，能捕获一个节点，也能捕获一组节点。人在终端里看结果可以选文本，脚本或其他工具读取时可以选 JSON。

终验计划先让 YAML 规则能按节点类型、父子关系和组合条件扫描项目。然后加上重写模板，用捕获到的代码生成替换内容。应用前先检查改动范围是否重叠，再给出差异预览。还会增加 SARIF 报告，完成后发布到 `mooncakes.io`。

规则和重写以单个文件的语法树为单位。要判断一个名字在其他文件里指向哪个符号，或查一个表达式的类型，仍要用对应语言的工具链。

## 技术路线与验证方式

源码和搜索模式都交给同一套 Tree-sitter 语法解析。匹配器先按节点类型找候选，再比较子树和叶子文本。比如 `same($A, $A)` 里的两个 `$A` 要匹配同样的结构，只有空格不同也能匹配。`$$$ARGS` 会先试最短的一组参数，后面的模式接不上就回退再试。回溯有步数上限，超限会报错。默认的 Smart 模式允许代码多出 `async` 这样的匿名记号，切到 Cst 模式会逐个比较记号。结果按字节位置排序，内外两层调用可以分别命中。

测试会检查空参数能否匹配、嵌套调用会不会漏掉、非法模式能否报错，以及遇到中文等多字节字符时，按返回的字节范围还能不能切回原文。我在 Windows 上复跑了测试，Native 和 JS 各通过 25 项，Wasm-GC 通过 23 项。Native 和 JS 的命令行示例也返回了相同的 JSON。初验提交在 Linux、macOS 和 Windows 上的 CI 均通过，里面也有 Native 示例、格式和公开接口的检查记录。[初验 CI 记录](https://github.com/bbdleida/moonastgrep/actions/runs/46232482668)

终验会用 ast-grep 0.51.3 跑同一批样例，逐条比对搜索、规则和重写结果。计划至少验证 300 组，目标一致率为 95% 以上。对不一致的样例，会记录具体差在哪一步。

## 参考来源与开源合规

- 模式语法和元变量的行为参考 ast-grep（MIT），匹配器由项目自行编写。[ast-grep](https://github.com/ast-grep/ast-grep)
- 解析运行时和五种语法模块来自 moonbit-community/treesitter（MIT）。引入的语法模块保留了上游许可证，版本记录在仓库中。示例和测试用例由项目自行编写。[运行时源码](https://github.com/moonbit-community/treesitter) [语法模块来源](vendor/README.md)
