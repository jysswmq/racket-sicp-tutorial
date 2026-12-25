# Racket / SICP 分类教程

按 C 语言的学习顺序（变量 → 输入输出 → 条件 → 函数 → 递归/循环 → 列表 → 高阶函数 → 赋值与状态 → 数据抽象）组织的 Scheme 入门教程。每章一个文件夹，文件夹和文件名全用英文，正文讲解用中文。

第 01–09 章是基础篇，第 10–11 章是进阶篇（流与惰性求值、迷你解释器）。第 01–11 章统一采用同一套模板：每章有 `content.md`（讲解）、`demo.rkt`（演示）、`judge.rkt`（本地评测器）和 3 道综合题 `problem1/`、`problem2/`、`problem3/`。每题包含 `problem&goal.md`（题面）和提交文件 `yourcode.rkt`，**各章不提供参考答案**；重点考察把本章与前面章节知识综合起来完成一个小型程序。

教程的演示程序、练习题和学生提交文件统一使用 `#lang sicp`，需要先安装 `sicp` 语言包（`raco pkg install sicp`）；评测器（各章 `judge.rkt`）用 `#lang racket` 编写。

> **第一次学？** 先按顺序学 01–09 章，再学 10–11 章。每章先看“本节目标”，再运行 `demo.rkt`，最后做题。遇到不认识的词，可以看仓库首页的[术语小抄](../README.md#术语小抄)。

## 环境准备

1. 从 <https://download.racket-lang.org/> 安装 Racket（建议 9.x 或更新版本），并确保 `racket` 和 `raco` 命令已加入 `PATH`。
2. 安装 `sicp` 包：

   ```bash
   raco pkg install sicp
   ```

3. 验证：

   ```bash
   racket --version
   ```

   如果提示找不到 `racket`，请把 Racket 安装目录加入 `PATH`，或在以下命令中使用 `racket` 可执行文件的完整路径。

## 下载单个章节

每个章节目录自包含，只需要该章文件夹即可学习和评测。可通过以下任一种方式获取：

- 在仓库 **Releases** 页面下载对应章节的 zip（如 `04-functions.zip`）；
- 在 GitHub **Actions → Package chapters → Run workflow** 手动运行后，从 Artifacts 下载 `sicp-tutorial-chapters`；
- 在仓库根目录运行 `racket scripts/package-chapters.rkt`，在 `dist/` 下取得单章 zip 或完整包；
- 直接复制仓库中的某个章节目录，或使用 Git sparse checkout。

更完整的下载说明见 [仓库首页的“下载对应章节”](../README.md#下载对应章节模块)。

## 学习路径

| 文件夹 | 对应 C 语言 | 对应 SICP | 重点内容 | 题目数（测试点） |
| --- | --- | --- | --- | --- |
| [`01-variables`](01-variables/content.md) | 变量、基本类型、算术运算 | 1.1.1 / 1.1.2 | `define`、前缀表达式、精确数与浮点数、常用算术与类型判断 | 3（18） |
| [`02-input-output`](02-input-output/content.md) | `printf` / `scanf`、字符串、字符 | 1.1.3 / 2.3.1 / 2.3.3 | `display`/`write`/`newline`、`read`、字符串与字符操作、文件读写 | 3（17） |
| [`03-conditionals`](03-conditionals/content.md) | `if` / `switch`、逻辑运算 | 1.1.6 / 1.1.7 | 真值规则（只有 `#f` 为假）、符号 `'a` 与 `case`、`if`、`cond`、`and`/`or`/`not` | 3（27） |
| [`04-functions`](04-functions/content.md) | 函数、局部变量、作用域 | 1.1.4 / 1.1.5 / 1.1.8 | `define` 与 `lambda`、`let`/`let*`、内部定义、词法作用域与遮蔽 | 3（27） |
| [`05-recursion`](05-recursion/content.md) | 循环（`for`/`while`）、递归 | 1.2 | 递归与尾递归、`let loop`、`do`、快速幂、gcd、Hanoi 塔 | 3（39） |
| [`06-lists`](06-lists/content.md) | 数组、链表、结构体嵌套 | 2.2 | `cons`/`car`/`cdr`、表与树、递归模板、内置表操作、`count-leaves` | 3（26） |
| [`07-higher-order`](07-higher-order/content.md) | 函数指针、`qsort` 回调 | 1.3 | 过程作为参数和返回值、闭包、`map`、自写 `filter`/`accumulate` | 3（31） |
| [`08-mutation`](08-mutation/content.md) | 全局/局部变量修改、数组原地修改、指针共享 | 3.1 / 3.3 | `set!`、闭包保存状态、消息传递、`set-car!`/`set-cdr!` 共享、向量原地修改 | 3（21） |
| [`09-data-abstraction`](09-data-abstraction/content.md) | `struct`、`typedef`、`enum` + `union` | 2.1 / 2.4.2 | 构造器/选择器、抽象屏障、有理数、点与线段、带标签数据、向量、数据即过程 | 3（20） |
| [`10-streams`](10-streams/content.md) | 没有直接对应（类似生成器/迭代器） | 3.5 | 延迟求值 `delay`/`force`、`cons-stream`、无穷流、筛法、记忆化 | 3（22） |
| [`11-interpreter`](11-interpreter/content.md) | 没有直接对应（类似小型脚本引擎） | 4.1 | 表即程序、环境、`let`、`lambda`、闭包、递归、迷你解释器 | 3（27） |

建议按编号顺序学：先学完 01–09 章基础篇，再挑战 10–11 章进阶篇，每章约 1 次课的时间：

1. 读讲解文件 `content.md`；
2. 跑 `demo.rkt` 看输出的场景演示，先预测再对照代码；
3. 读 `problemN/problem&goal.md`，在 `problemN/yourcode.rkt` 中完成程序，运行本章 `judge.rkt` 评测，直到 3 题全部 `AC`；
4. 卡住或做完后：通过评测器给出的失败测试点输入/期望/实际输出定位问题；同一道题通常有多种正确实现，不提供统一参考答案。

## 每个文件夹的文件

| 文件 / 目录 | 作用 |
| --- | --- |
| `content.md` | 本章知识讲解、语法速查、演示说明、题目清单和本地评测方法 |
| `demo.rkt` | 一个独立小场景的演示程序（如购物账单、名片、自动咖啡机、烘焙配方、折纸登珠峰、播放列表、成绩单、走廊电灯、商品与消息分派、数字流与素数流、迷你求值器），输出带标签的结果；场景和数据与讲解中的例子不重复 |
| `judge.rkt` | 每章独立的本地评测器：内置题面样例与隐藏测试点，支持 `AC` / `WA` / `RE` / `CE` / `TLE`；可评测全部题目、单题或任意提交文件；部分题目会检查源码中必须 `define` 的接口名或禁用的内置过程 |
| `problemN/problem&goal.md` | 第 N 道题的完整题面：背景、输入输出格式、样例、规则、工程要求、必做接口和数据范围 |
| `problemN/yourcode.rkt` | 提交文件（初始为打印 `TODO` 的占位程序） |

各章的 3 道题（由浅入深，强调综合运用和工程能力）：

- `01-variables`：文具采购结算、运动补给与时间换算、棋盘麦粒与类型判断；
- `02-input-output`：姓名与学号报告、票务小票与数字字符串、单词与字符体检；
- `03-conditionals`：坐标与门票分类器、校园日程助手、小蚂蚁的绕路（特殊路径检查器）；
- `04-functions`：工资单核算器、几何命令计算器、三科成绩报告；
- `05-recursion`：整数数位体检报告、进制转换与回文、数学工具箱；
- `06-lists`：班级成绩单分析、前缀表达式求值器、嵌套树统计；
- `07-higher-order`：成绩加分流水线、函数工厂与过程组合、通用排序与比较器；
- `08-mutation`：银行账户批处理、可变座位表指令系统、可变库存管理器；
- `09-data-abstraction`：有理数批处理计算器、带标签图形系统、复数批处理计算器；
- `10-streams`：偶数平方流、素数流、斐波那契流；
- `11-interpreter`：四则运算求值器、带变量与 `let` 的求值器、带函数的迷你解释器。

特殊评测：

- `03-conditionals` 的 problem3 使用特殊检查器：输出任意一条合法最短路径都算通过，会检查步数最少、路径长度、每一步合法性、不经过障碍以及最终到达终点。
- 部分题目（如 `07` 全部、`08` 的 problem1、`09` 全部、`10` 全部、`11` 全部）会检查题面列出的必做接口名，未定义时直接判 `CE`；`07` 的 problem3 禁止使用内置 `sort` / `list-sort`。

## 怎么运行

**DrRacket（推荐）**：打开某个 `.rkt` 文件，点右上角 **Run**（`Ctrl+R`）。

**命令行**（Git Bash / PowerShell 均可，若 `racket` 未在 `PATH` 中请替换为可执行文件完整路径）：

```bash
cd sicp-tutorial/04-functions
racket demo.rkt
```

### 章节题目与本地评测

在对应章节目录下运行（以 `04-functions` 为例，其余章节命令相同，只需替换目录名）：

```bash
cd sicp-tutorial/04-functions
racket judge.rkt                     # 评测本章全部题目
racket judge.rkt problem1            # 只评测 problem1/yourcode.rkt
racket judge.rkt problem1 某文件.rkt  # 评测指定文件
racket judge.rkt --help              # 查看用法
```

评测器按整个标准输出比较，结果包括 `AC`（通过）、`WA`（输出不一致）、`RE`（运行时错误）、`CE`（语法错误或未满足源码要求）、`TLE`（超过 3 秒）。全部题目 `AC` 时命令退出码为 0，否则为 1。

评测器的预期表现：

- `yourcode.rkt` 初始是占位程序，默认评测全部题目时不会通过，退出码为 1；没有接口检查的题会判 `WA`，缺少必做接口的题会直接判 `CE`，均不会崩溃或超时；
- 某道题全部测试点通过时显示 `结果：AC（k/k 测试点通过）`，本章全部题目通过时汇总显示 `总评：3 / 3 题全通过；测试点 k / k`，退出码为 0；
- 失败时显示对应测试点的输入、期望、实际输出，或 `RE` / `CE` / `TLE` 的原因，可按第一个失败的测试点逐步修正；
- `03-conditionals` 的 problem3 失败时显示路径检查说明（例如步数不对、路径经过障碍点等）。

## 关于 `#lang sicp` 和 `#lang racket`

- 本教程统一用 `#lang sicp`，因为目标是 SICP，且书里的写法（`cons`/`car`/`cdr`/`set!`/内部 `define` 等）在 sicp 方言下可直接运行。
- `#lang sicp` 比 `#lang racket` 精简：没有 `first`/`rest`/`empty?`/`displayln`/`when`/`filter` 等，对应写法分别是 `car`/`cdr`/`null?`/`display`+`newline`/`if`/自己写或用 `map`。`07-higher-order` 里就让你自己写 `filter` 和 `accumulate`。
- sicp 方言里只有 `#f` 是假，`0`、`'()`、`""`、`'a` 都是真（见 `03-conditionals`）。
- 顶层表达式（没有 `define` 包裹的表达式）会自动打印结果；在 `#lang racket` 里需要显式 `displayln` 才会输出。提交的题目程序应自己用 `display`/`newline` 控制输出，避免额外顶层表达式影响评测输出。
- 两个顶层 `define` 同名会覆盖；练习题里如果遇到名字冲突，检查是否重复定义了同名函数。
- `#lang sicp` 中同一函数体内的多个内部 `define` 按互相递归方式绑定，初始化表达式不能引用前面刚定义的内部 `define` 名字；有先后依赖的局部值请用 `let*`（见 `04-functions/content.md`）。
- 做 `10-streams` 时注意：`#lang sicp` 已经提供 `cons-stream`、`delay`、`force`、`stream-null?`、`the-empty-stream`，但**没有**提供 `stream-car` / `stream-cdr`，需要自己在程序里定义。
- 各章的 `judge.rkt` 是评测工具，用 `#lang racket` 编写；学生答案仍统一用 `#lang sicp`。

## 其他

- 最基础的 Racket 语法入门见[仓库首页](../README.md)的“附：Racket 新手入门”和根目录 `demo.rkt`（`#lang racket`）。
- 官方文档：<https://docs.racket-lang.org/>
