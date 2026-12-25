# 09 数据抽象（结构体的对应物）

> 对应 C 语言：`struct`、`typedef`、带标签的联合体（`enum` + `union`）
> 对应 SICP：2.1 数据抽象导引、2.4 抽象数据的多重表示（2.4.2 带标签数据）

## 先记住一句话

数据抽象就是“对外只给几个接口函数，内部怎么存可以随便换”；上层代码只调用接口，不关心内部细节。

## 本节目标

- 理解**数据抽象**：构造器 + 选择器 + 抽象屏障
- 用序对、向量等实现有理数、点、线段等「记录」
- 了解带标签数据（和 C 的 `enum` + `union` 对应的思想）
- 知道「换内部表示不用改上层代码」是什么意思

## 1. 数据抽象：构造器、选择器与抽象屏障

一个「新数据类型」对外只暴露两组函数：

- **构造器**（constructor）：把若干字段打包成一个对象；
- **选择器**（selector）：从对象里取出某个字段。

所有使用这个类型的上层函数**只调用构造器和选择器**，不直接 `car`/`cdr`/`vector-ref` 内部的序对或向量。这条约定就是**抽象屏障**：底层表示怎么改，上层代码一行都不用动。

`demo.rkt` 里的「商品记录」就是这个模式：`make-product` 负责打包名称、单价、库存；`product-name` / `product-price` / `product-stock` 负责取字段；`product-value` 只调用选择器算「单价 × 库存」，完全不管商品内部是用表还是向量存的。想换内部表示，只改构造器和选择器，`product-value` 不受影响。

**有理数接口**（SICP 2.1.1，problem1 会要求你实现）：对外提供构造器 `make-rat` 和选择器 `numer`、`denom`。约定：

- `make-rat n d` 返回**规范化**的有理数：用最大公约数约分；若分母为负，把负号移到分子上，**分母恒为正**；`d = 0` 属于非法输入，应该用 `error` 报错。
- `numer` / `denom` 分别取出约分、统一符号后的分子和分母。
- 有理数的减、乘、除（`sub-rat`、`mul-rat`、`div-rat`）只能通过 `numer` / `denom` / `make-rat` 来操作有理数，不能直接拆内部序对。

例：`(make-rat 6 8)` 的分子分母应是 3 和 4；`(make-rat 6 -8)` 应是 -3 和 4；`(make-rat 0 5)` 应是 0 和 1。

## 2. 用序对做记录：点与线段

**点**的接口：`make-point`、`point-x`、`point-y`。
**线段**的接口：`make-segment`、`segment-start`、`segment-end`。

基于选择器写的上层函数（problem1~problem3 都会用到这类分层写法）：

- `midpoint`：取出两端点，各坐标取平均，用 `make-point` 造出新点；
- `segment-length`：取出两端点，按勾股定理求距离 `sqrt(dx² + dy²)`。

**抽象屏障的威力**：点的内部表示完全可以换。`demo.rkt` 里额外演示了用向量存点的另一种表示；只要构造器和选择器接口齐全，上层的几何计算不关心内部是序对还是向量。

## 3. 带标签数据（SICP 2.4.2）

一个「消息」或「图形」可能有多种类型，需要统一的函数按类型分派。做法是给数据**贴标签**：

- 接口：`attach-tag`（把标签和数据粘在一起）、`type-tag`（取标签）、`contents`（取去掉标签的内容）。
- 各类型有自己的构造器：例如圆的标签 `'circle`，矩形 `'rect`，正方形 `'square`；消息的标签可以是 `'text`、`'photo` 等。
- 统一的处理函数用 `cond` 检查 `(type-tag x)`：命中某标签就取 `(contents x)` 按该类型解释；都不匹配时用 `(error "unknown ..." (type-tag x))` 报错。

`demo.rkt` 里 `make-text-message` / `make-photo` 配合 `message-info` 按标签生成描述字符串；problem2 会让你用同样的思路实现 `make-square` / `make-rect` / `make-circle` 以及统一的面积、周长函数，并约定用 `22/7` 作为精确的 π 近似值。

C 里的对应物是「枚举标签 + 联合体 + switch」：

```c
enum Kind { CIRCLE, RECT };
struct Shape { enum Kind kind; union { ... } data; };
switch (s.kind) { case CIRCLE: ...; case RECT: ...; }
```

## 4. 向量：按下标访问的定长「记录」

`vector` 在 08 章见过，这里作为「数组 / 定长记录」的基础：

| 表达式 | 说明 |
| --- | --- |
| `(vector a b c)` | 用元素构造向量 |
| `(make-vector n init)` | 长度 n、初值全为 init |
| `(vector-length v)` | 长度 |
| `(vector-ref v i)` | 取下标 i 的元素，O(1) |
| `(vector-set! v i x)` | 原地修改下标 i 的元素 |
| `(vector->list v)` | 转成表 |

`demo.rkt` 用向量做仓库货架；数据抽象题也可以根据需要在内部使用向量或序对，只要不把内部表示暴露给上层。

## 5. 进阶：数据可以用过程表示（SICP 2.1.3）

不定义任何序对，只用 `lambda` 也能实现和 `cons` 一样的东西：构造函数返回一个**过程**，过程内部「记住」了两个部分，并能按调用者发出的请求回答要哪一半；选择器则负责向这个对象发出请求、取出对应部分。

对使用者来说，这样实现的 `my-cons` / `my-car` / `my-cdr` 与内置的 `cons` / `car` / `cdr` 行为一样。这说明：**真正重要的不是数据长什么样，而是构造器和选择器的约定**。具体用什么协议（请求参数怎么约定）由你设计；本章题目中的复数、有理数、图形都可以按这种思路理解。

## 6. 演示与题目

- **`demo.rkt`**：一个「商品记录 + 消息分派 + 仓库向量」场景——用构造器/选择器管理商品并算库存价值；给文本/图片消息贴标签并按标签分派；用向量模拟货架。先预测输出再运行。
- **`problem1/`**：有理数批处理计算器——按 `make-rat` / `numer` / `denom` 接口实现规范化有理数，批量完成加、减、乘、除、比较与约分，并处理非法分母。
- **`problem2/`**：带标签图形系统——用 `attach-tag` / `type-tag` / `contents` 区分正方形、矩形和圆（π 取 `22/7`），统一计算面积、周长和合计。
- **`problem3/`**：复数批处理计算器——用 `make-complex` / `real-part` / `imag-part` 实现复数抽象，批量完成加、减、乘和共轭。

每道题的题面在 `problemN/problem&goal.md`，你在 `problemN/yourcode.rkt` 中写程序；`judge.rkt` 用题面样例和隐藏测试点评测，不提供参考答案。每题都要求 `define` 题面列出的接口函数（名称完全一致），评测器会检查。

### 本地评测

在本章目录下运行（Git Bash）：

```bash
racket judge.rkt                  # 评测全部题目
racket judge.rkt problem1         # 只评测 problem1/yourcode.rkt
racket judge.rkt problem1 某文件.rkt   # 评测指定文件
racket judge.rkt --help           # 查看用法
```

评测结果包括 `AC`（通过）、`WA`（输出不一致）、`RE`（运行时错误）、`CE`（语法错误或未满足代码要求）、`TLE`（超过 3 秒）。全部题目 `AC` 时命令退出码为 0。

## 题目清单

| 题号 | 任务 | 考察点 |
| --- | --- | --- |
| [problem1](problem1/problem&goal.md) | 有理数批处理计算器 | 构造器/选择器、约分与符号规范化、批量命令、错误处理 |
| [problem2](problem2/problem&goal.md) | 带标签图形系统 | 标签分派、抽象屏障、精确分数、跨图形汇总 |
| [problem3](problem3/problem&goal.md) | 复数批处理计算器 | 复数抽象接口、构造器/选择器、批量运算与格式化 |

## C 语言对照

| C | Racket |
| --- | --- |
| `struct Point { int x, y; };` | `make-point`（构造器）+ `point-x` / `point-y`（选择器） |
| `p.x` 直接访问成员 | 必须通过选择器 `(point-x p)`，不能假设内部是 car/cdr |
| `typedef` 起别名、隐藏实现 | 抽象屏障：上层只用接口函数，底层表示随便换 |
| `enum Kind` + `union` + `switch` | 带标签数据 `attach-tag` + `type-tag` + `cond` 分派 |
| `int a[3] = {10, 20, 30};` | `(vector 10 20 30)`，`a[i]` ↔ `(vector-ref v i)` |
| `a[i] = 99;` | `(vector-set! v i 99)` |

## 常见错误

1. **绕过抽象屏障直接 `car` 数据**：比如在有理数运算里直接写 `(car r)` 而不是 `(numer r)`。今天能用，一旦内部表示换了（比如改向量）就全崩。
2. **构造器和选择器不配套**：`make-rat` 存的是 `(cons d n)`，`numer` 却取 `car`，数据全反了。改实现时构造器和选择器要一起改。
3. **`make-rat` 不约分、不统一符号**：`(make-rat 2 4)` 和 `(make-rat 1 2)` 内部长得不一样；规范化后分子分母一致，比较、运算都省心。
4. **分母为 0**：`(make-rat 1 0)` 没有检查；好的构造器会 `(error ...)` 挡掉非法数据。
5. **`gcd` 参数为负**：`(gcd -6 4)` 的结果用之前先 `(abs ...)` 取绝对值。
6. **带标签数据忘了 `else` 分支**：遇到未知标签返回空值而不是报错，应该用 `(error "unknown ..." ...)` 尽早暴露问题。
7. **`yourcode.rkt` 的占位程序忘了替换**：题面配套的占位文件里只有打印 `TODO` 的代码，写好后要整体替换，并确保构造器和选择器配套。
