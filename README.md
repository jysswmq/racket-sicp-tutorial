# Racket / SICP 中文分类教程

一套按 C 语言学习顺序编排的 Racket（`#lang sicp`）入门教程：从变量、输入输出、条件、函数出发，逐步学到递归、列表、高阶函数、赋值与状态、数据抽象，最后挑战流与迷你解释器两个进阶主题。

- **11 个章节**（9 章基础 + 2 章进阶），每章包含讲解 `content.md`、可运行演示 `demo.rkt`、免配置本地评测器 `judge.rkt`
- **33 道综合题**（每章 3 道），题目放在独立的 `problemN/` 目录中
- **275 个评测测试点**，支持 `AC` / `WA` / `RE` / `CE` / `TLE` 判定
- **不附参考答案**：每道题都有详细题面、样例、数据范围和工程要求；评测失败时会展示输入、期望输出与实际输出
- 每章目录自包含，可单独下载、单独学习

> 第一次学编程或第一次学 Racket？先按顺序学完 01–09 章，再挑战 10–11 章。每章开头的“本节目标”（10–11 章还有“先记住一句话”）会告诉你这一章只解决什么问题。

## 内容一览

| 章节 | 主题 | 题目（3 道） | 测试点 |
| --- | --- | --- | --- |
| [01 变量与基本类型](sicp-tutorial/01-variables/content.md) | 变量、基本类型、算术运算 | 文具采购结算、运动补给与时间换算、棋盘麦粒与类型判断 | 18 |
| [02 输入输出与字符串](sicp-tutorial/02-input-output/content.md) | `display`/`read`、字符串、字符 | 姓名与学号报告、票务小票与数字字符串、单词与字符体检 | 17 |
| [03 条件与判断](sicp-tutorial/03-conditionals/content.md) | `if`/`cond`/`case`、真值、符号 | 坐标与门票分类器、校园日程助手、小蚂蚁的绕路 | 27 |
| [04 函数（过程）](sicp-tutorial/04-functions/content.md) | `define`/`lambda`、`let`/`let*`、作用域 | 工资单核算器、几何命令计算器、三科成绩报告 | 27 |
| [05 递归与迭代](sicp-tutorial/05-recursion/content.md) | 尾递归、`named let`、`do`、快速幂 | 整数数位体检报告、进制转换与回文、数学工具箱 | 39 |
| [06 序对、表与树](sicp-tutorial/06-lists/content.md) | 表与树、递归模板、`count-leaves` | 班级成绩单分析、前缀表达式求值器、嵌套树统计 | 26 |
| [07 高阶函数](sicp-tutorial/07-higher-order/content.md) | 过程参数/返回值、闭包、`map` | 成绩加分流水线、函数工厂与过程组合、通用排序与比较器 | 31 |
| [08 赋值与局部状态](sicp-tutorial/08-mutation/content.md) | `set!`、闭包状态、共享序对、向量 | 银行账户批处理、可变座位表指令系统、可变库存管理器 | 21 |
| [09 数据抽象](sicp-tutorial/09-data-abstraction/content.md) | 构造器/选择器、标签数据、抽象屏障 | 有理数批处理计算器、带标签图形系统、复数批处理计算器 | 20 |
| [10 流与惰性求值](sicp-tutorial/10-streams/content.md) | 延迟求值、`cons-stream`、无穷序列、记忆化 | 偶数平方流、素数流、斐波那契流 | 22 |
| [11 迷你解释器](sicp-tutorial/11-interpreter/content.md) | 表达式求值、环境、`let`、闭包、递归 | 四则运算求值器、带变量与 `let` 的求值器、带函数的迷你解释器 | 27 |

**新手阅读建议：**

- 01–09 章是基础，建议按顺序学；10–11 章是进阶，第一次学可以先跳过，等学完第 09 章再回来。
- 每章先读“本节目标”，再跑 `demo.rkt`，最后做 `problemN`；卡住时看章末的“常见错误”，再对照失败测试点的输入、期望输出和自己的实际输出。
- 遇到不认识的词，可以先看[术语小抄](#术语小抄)：教程里的词都会配上大白话解释和例子。

完整说明、章节结构、评测器用法和 `#lang sicp` 注意事项见 **[sicp-tutorial/README.md](sicp-tutorial/README.md)**。

## 快速开始

### 1. 安装 Racket 与 `sicp` 包

1. 从 Racket 官网下载并安装 Racket（建议 9.x 或更新版本）：<https://download.racket-lang.org/>
2. 安装教程需要的 `sicp` 语言包：

   ```bash
   raco pkg install sicp
   ```

3. 确认命令行可以运行（如果安装时没有把 Racket 加入 `PATH`，请先把安装目录加入 `PATH`，或在下面的命令中使用 `racket` 可执行文件的完整路径）：

   ```bash
   racket --version
   ```

### 2. 获取教程并运行

把本仓库克隆或下载到本地后，在仓库根目录运行：

```bash
racket demo.rkt
```

然后进入任意章节，例如：

```bash
cd sicp-tutorial/04-functions
racket demo.rkt              # 运行本章演示程序
racket judge.rkt problem1    # 评测 problem1/yourcode.rkt
```

在编辑器方面，推荐使用 Racket 自带的 **DrRacket**：打开 `.rkt` 文件后点击右上角 **Run**（`Ctrl+R`）即可。

## 下载对应章节（模块）

每个章节目录是自包含的：只需要复制该章文件夹，并确保本机装好 Racket 和 `sicp` 包，不需要仓库其他章节的文件。

- **GitHub Releases（推荐）**：推送 `v*` 标签（如 `v1.0.0`）时，仓库的 GitHub Actions 会自动生成 11 个单章压缩包（`01-variables.zip` … `11-interpreter.zip`）和完整包 `sicp-tutorial-full.zip`，在仓库的 **Releases** 页面直接下载对应模块即可。
- **Actions 手动打包**：在 GitHub 仓库的 **Actions → Package chapters → Run workflow** 手动运行，完成后在该次运行的 Artifacts 中下载 `sicp-tutorial-chapters`。
- **本地打包**：在仓库根目录运行：

  ```bash
  racket scripts/package-chapters.rkt
  ```

  会在 `dist/` 下生成全部单章 zip 和完整包（`dist/` 已被 `.gitignore` 忽略，不会误提交）。
- **只拉取某一章（Git sparse checkout）**：把 `<仓库地址>` 换成你的仓库 Clone 地址：

  ```bash
  git clone --depth 1 --filter=blob:none --sparse <仓库地址>
  cd <仓库目录>
  git sparse-checkout set sicp-tutorial/04-functions
  ```

- **网页下载**：也可以直接在 GitHub 上打开目标章节目录，下载或复制其中的 `content.md`、`demo.rkt`、`judge.rkt` 和 `problemN/`。

> 完整包和单章包只包含教程文件，不包含任何个人备份或本地练习记录；`.gitignore` 已将本地备份、打包产物和编译缓存排除在版本控制之外。

## 推荐学习方式

1. 读本章 `content.md`，理解语法规则和示例；
2. 运行 `demo.rkt`，**先预测输出**，再对照代码；
3. 读 `problemN/problem&goal.md`，在 `problemN/yourcode.rkt` 中完成程序；
4. 在章节目录运行 `racket judge.rkt problemN`，根据失败测试点的输入、期望输出和实际输出逐步修正，直到 `AC`；
5. 同一道题通常有多种正确实现，本教程刻意不提供参考答案，鼓励自己调试和重构。

更详细的学习路线见 [sicp-tutorial/README.md](sicp-tutorial/README.md)。

## 仓库结构

```text
.
├── README.md                    # 项目首页（本文件）
├── LICENSE                      # MIT 许可证
├── demo.rkt                     # 最基础的 Racket 新手演示
├── .github/workflows/
│   └── package-chapters.yml     # 自动打包单章 zip / GitHub Release
├── scripts/
│   └── package-chapters.rkt     # 本地打包脚本
└── sicp-tutorial/
    ├── README.md                # 教程总说明
    ├── 01-variables/
    │   ├── content.md           # 本章讲解
    │   ├── demo.rkt             # 本章演示
    │   ├── judge.rkt            # 本章本地评测器
    │   ├── problem1/
    │   │   ├── problem&goal.md  # 题面
    │   │   └── yourcode.rkt     # 提交文件（占位）
    │   ├── problem2/
    │   └── problem3/
    ├── 02-input-output/
    ├── 03-conditionals/
    ├── 04-functions/
    ├── 05-recursion/
    ├── 06-lists/
    ├── 07-higher-order/
    ├── 08-mutation/
    ├── 09-data-abstraction/
    ├── 10-streams/              # 进阶：流与惰性求值
    └── 11-interpreter/          # 进阶：迷你解释器
```

## 新手怎么读这份教程

你不需要一次记住所有内容。建议按下面的顺序读每一章：

1. **看“本节目标”和“先记住一句话”**：先知道这一章要解决什么问题；
2. **读前面的讲解**：例子可以复制到 DrRacket 或命令行里亲手跑一遍；
3. **运行 `demo.rkt`**：先猜输出，再看结果；
4. **做 `problemN`**：读题 → 写 `yourcode.rkt` → 运行 `racket judge.rkt problemN`；
5. **失败时只看第一个失败的测试点**：对比输入、期望输出、实际输出，改完再跑。

### 术语小抄

| 词 | 用大白话理解 |
| --- | --- |
| 表达式 | 一段能算出结果的代码，比如 `(+ 1 2)` 算出 3 |
| 求值 | 把表达式算成结果的过程 |
| 谓词 | 返回 `#t`（真）或 `#f`（假）的函数，比如 `even?` |
| 递归 | 函数在解决小问题时调用自己 |
| 闭包 | 一个函数 + 它记住的外层变量 |
| 环境 | 一张“名字 → 值”的对照表，用来查变量当前的值 |
| 流 | 需要多少才算多少的“懒”序列，可以表示无穷多项 |
| 解释器 | 一个读入程序并算出结果的程序 |

## 评测说明

每章评测器用法相同（在章节目录运行）：

```bash
racket judge.rkt                     # 评测本章 3 道题
racket judge.rkt problem1            # 只评测 problem1/yourcode.rkt
racket judge.rkt problem1 某文件.rkt  # 评测指定提交文件
racket judge.rkt --help              # 查看用法
```

- `yourcode.rkt` 初始是打印 `TODO` 的占位程序，默认评测不会通过；没有接口检查的题会判 `WA`，缺少必做接口的题会直接判 `CE`，均不会崩溃或超时。
- 全部题目通过时汇总显示 `总评：3 / 3 题全通过；测试点 k / k`，命令退出码为 `0`。
- `03-conditionals` 的 problem3 使用特殊路径检查器，输出任意一条合法最短路径都算通过。
- `07-higher-order` 全部题目、`08-mutation` 的 problem1、`09-data-abstraction` 全部题目、`10-streams` 全部题目、`11-interpreter` 全部题目会检查题面列出的必做接口名；`07` 的 problem3 禁止使用内置 `sort` / `list-sort`。

## 关于 `#lang sicp`

本教程的学生代码统一使用 `#lang sicp`（评测器用 `#lang racket` 编写）。与 `#lang racket` 相比：

- 没有 `first`/`rest`/`empty?`/`displayln`/`when`/`filter` 等，对应写法是 `car`/`cdr`/`null?`/`display`+`newline`/`if`/自己实现；
- 只有 `#f` 是假，`0`、`""`、`'()`、`'a` 都是真；
- 顶层表达式会自动打印非空返回值，提交程序应使用 `display`/`newline` 控制输出；
- 同一函数体内的多个内部 `define` 按互相递归方式绑定，后一个初始化式不能引用前一个；有先后依赖的局部值请用 `let*`。

更多注意事项见 [sicp-tutorial/README.md](sicp-tutorial/README.md)。

## 附：Racket 新手入门

仓库根目录的 `demo.rkt` 是一个最小的 Racket 演示（`#lang racket`），适合第一次接触 Racket / Scheme 的读者。

**方式一：DrRacket（推荐新手）**

1. 打开 DrRacket。
2. `File -> Open` 选中 `demo.rkt`。
3. 点击右上角 **Run**（或按 `Ctrl+R`）。

下方交互窗口会输出：

```text
Hello, Racket!
49
15
```

**方式二：命令行**

```bash
racket demo.rkt
```

**方式三：交互式 REPL**

命令行运行 `racket` 会进入 REPL，可以逐行输入表达式立即看到结果（比如输入 `(+ 1 2)` 回车得到 `3`），输入 `(exit)` 或按 `Ctrl+D` 退出。

### 读懂 `demo.rkt`

```racket
#lang racket                    ; 声明本文件使用的语言，必须是第一行

(displayln "Hello, Racket!")    ; 打印一行文字

(define (square x)              ; 定义函数 square(x) = x * x
  (* x x))

(displayln (square 7))          ; 调用函数，输出 49

(define (sum-list lst)          ; 递归求列表元素之和
  (if (empty? lst)
      0
      (+ (first lst) (sum-list (rest lst)))))

(displayln (sum-list '(1 2 3 4 5)))   ; '(1 2 3 4 5) 是列表字面量，输出 15
```

Racket（以及 Scheme）的语法只有一条核心规则：**括号里的第一个东西是函数，后面是参数**，即前缀表达式。

| 习惯写法 | Racket 写法 |
| --- | --- |
| `2 + 3` | `(+ 2 3)` |
| `square(7)` | `(square 7)` |
| `if (x > 0) ...` | `(if (> x 0) ...)` |
| `x = 10` | `(define x 10)` |

新手最容易错的两件事：

1. **括号不能少也不能多**：每一个 `(` 都必须有一个对应的 `)`；
2. **函数名写在括号里面最前面**：`(square 7)`，不是 `square(7)`。

### 常见问题

- **提示 `racket` 不是内部或外部命令 / command not found**：把 Racket 安装目录加入 `PATH`，或者用完整路径运行 `racket`。
- **运行后没有输出 / 修改没生效**：确认在 DrRacket 里点的是 **Run** 而不是 Save；命令行则确认运行的是刚保存的文件。
- **`#lang sicp` 报找不到集合**：执行 `raco pkg install sicp` 安装 `sicp` 语言包。

更多 Racket 学习资料：

- 官方文档：<https://docs.racket-lang.org/>
- Racket 官方指南：<https://docs.racket-lang.org/guide/>
- SICP 官方页面：<https://mitpress.mit.edu/sites/default/files/sicp/index.html>

## 许可证

本项目采用 [MIT License](LICENSE)。
