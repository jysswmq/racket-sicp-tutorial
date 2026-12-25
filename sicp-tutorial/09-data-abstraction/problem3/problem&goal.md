# problem3：复数批处理计算器

## 背景与目标

请按 SICP 2.1.1 的数据抽象思路实现直角坐标形式的复数 `a + b i`：用构造器 `make-complex` 和选择器 `real-part` / `imag-part` 对外提供接口，再基于这些接口实现复数的加、减、乘和共轭，最后批量处理若干条指令。

重点：构造器/选择器配套、抽象屏障、以及运算函数只通过接口操作复数对象。

## 输入格式

输入如下（字段以空白分隔）：

```
n
<指令 1>
...
<指令 n>
```

- `n >= 0`：指令条数。
- 每条指令是以下四种之一：

```
add a b c d
sub a b c d
mul a b c d
conj a b
```

其中 `a, b, c, d` 都是整数。`a b` 表示复数 `a + b i`，`c d` 表示复数 `c + d i`。

## 计算规则

设 `z1 = a + b i`，`z2 = c + d i`：

- `add a b c d`：`z1 + z2 = (a + c) + (b + d) i`
- `sub a b c d`：`z1 - z2 = (a - c) + (b - d) i`
- `mul a b c d`：`z1 * z2 = (a*c - b*d) + (a*d + b*c) i`
- `conj a b`：`z1` 的共轭 `= a - b i`

所有结果仍用直角坐标形式表示，实部和虚部都是整数。

## 输出格式

每条指令输出一行：

```
real=<实部> imag=<虚部>
```

- 实部和虚部直接输出整数，负数带负号。
- 即使实部或虚部为 0 也要完整输出，例如 `real=0 imag=0`。
- `n = 0` 时不输出任何内容。

## 样例

输入：

```
4
add 1 2 3 4
sub 1 2 3 4
mul 1 2 3 4
conj 5 -3
```

计算：

- `(1+2i)+(3+4i) = 4+6i`
- `(1+2i)-(3+4i) = -2-2i`
- `(1+2i)*(3+4i) = (3-8) + (4+6)i = -5+10i`
- `5-3i` 的共轭是 `5+3i`

输出：

```
real=4 imag=6
real=-2 imag=-2
real=-5 imag=10
real=5 imag=3
```

## 工程要求与必做接口

请在源码中**必须** `define` 以下 7 个过程（名称完全一致，评测器会检查）：

- `(make-complex r i)`：构造并返回实部为 `r`、虚部为 `i` 的复数对象。
- `(real-part z)`、`(imag-part z)`：分别返回复数 `z` 的实部和虚部。
- `(add-complex z1 z2)`、`(sub-complex z1 z2)`、`(mul-complex z1 z2)`：接收两个复数对象，返回新的复数对象。
- `(conjugate z)`：返回 `z` 的共轭复数对象（实部不变，虚部取反）。

同时要求：

- 遵循**抽象屏障**：复数的内部表示由你决定（例如 `(cons r i)`、两元素表 `(list r i)`、向量或过程表示均可），但只有 `make-complex` / `real-part` / `imag-part` 可以接触内部表示；`add-complex` 等运算必须通过选择器和构造器实现，不要绕过接口直接取内部字段。
- `add-complex`、`sub-complex`、`mul-complex`、`conjugate` 不能假定实部/虚部是某个固定的全局变量。
- 主程序逐条读取指令并调用对应的复数运算，输出时通过 `real-part` / `imag-part` 取结果，不要把运算公式和打印逻辑全写在顶层一个 `cond` 里。
- 建议把「读取并执行一条指令」「打印一个复数」拆成辅助函数。

## 数据范围

- `0 <= n <= 100`
- 输入的 `a, b, c, d` 满足 `-100000 <= 值 <= 100000`。
- 结果在整数范围内（Racket 整数不会溢出）。

## 提交位置

在 `problem3/yourcode.rkt` 中完成（保留 `#lang sicp`）。写完后在章节目录运行：

```bash
racket judge.rkt problem3
```
