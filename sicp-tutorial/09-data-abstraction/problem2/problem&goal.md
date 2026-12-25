# problem2：带标签图形系统

## 这道题要做什么

请按 SICP 2.4.2 的「带标签数据」思路，用 `attach-tag` / `type-tag` / `contents` 构造并识别三种图形：正方形（`square`）、矩形（`rect`）和圆（`circle`）。上层函数通过标签分派统一计算面积和周长，并按输入顺序输出以及汇总。

约定 π 使用精确分数 `22/7`，全程使用精确有理数计算，不要使用浮点近似。

## 输入格式

输入如下（字段以空白分隔）：

```
n
<图形 1>
...
<图形 n>
```

- `n >= 0`：图形个数。
- 每个图形占一行，是以下三种之一：

```
square s
rect w h
circle r
```

- `s, w, h, r` 都是正整数（`>= 1`）。

## 按什么规则计算

对每种图形：

| 图形 | 标签 | 面积 | 周长 |
| --- | --- | --- | --- |
| `square s` | `square` | `s * s` | `4 * s` |
| `rect w h` | `rect` | `w * h` | `2 * (w + h)` |
| `circle r` | `circle` | `(22/7) * r * r` | `2 * (22/7) * r` |

说明：

- `22/7` 是精确有理数；`2 * (22/7) * r` 等价于 `(44/7) * r`。
- 所有结果都按精确有理数保存和相加，输出时用 Racket 的默认数字显示格式：整数直接显示（如 `9`、`12`），非整数显示为最简分数（如 `22/7`、`225/7`）。不要输出小数近似。

## 输出格式

- 对每个图形按输入顺序输出一行：

```
<标签> area=<面积> perimeter=<周长>
```

  例如 `square area=9 perimeter=12`、`circle area=22/7 perimeter=44/7`。标签直接输出符号名（不要带单引号）。

- 最后额外输出一行所有图形的合计：

```
TOTAL area=<面积之和> perimeter=<周长之和>
```

- `n = 0` 时不输出任何图形行，只输出 `TOTAL area=0 perimeter=0`。

## 样例

输入：

```
3
square 3
rect 4 5
circle 1
```

各图形：

- `square 3`：面积 `9`，周长 `12`
- `rect 4 5`：面积 `20`，周长 `18`
- `circle 1`：面积 `22/7`，周长 `44/7`

合计面积：`9 + 20 + 22/7 = 203/7 + 22/7 = 225/7`；
合计周长：`12 + 18 + 44/7 = 210/7 + 44/7 = 254/7`。

输出：

```
square area=9 perimeter=12
rect area=20 perimeter=18
circle area=22/7 perimeter=44/7
TOTAL area=225/7 perimeter=254/7
```

## 必须实现的函数与工程要求

请在源码中**必须** `define` 以下 8 个过程（名称完全一致，评测器会检查）：

- `(attach-tag tag data)`：把标签 `tag` 和内容 `data` 组合成一个带标签对象并返回。
- `(type-tag obj)`：返回带标签对象的标签。
- `(contents obj)`：返回带标签对象去掉标签后的内容。
- `(make-square s)`：返回标签为 `square` 的正方形对象。
- `(make-rect w h)`：返回标签为 `rect` 的矩形对象。
- `(make-circle r)`：返回标签为 `circle` 的圆对象。
- `(shape-area shape)`：根据标签分派并返回该图形的精确面积。
- `(shape-perimeter shape)`：根据标签分派并返回该图形的精确周长。

同时要求：

- 带标签对象的内部表示由你决定（常见做法是 `(cons tag data)`，但 `attach-tag` / `type-tag` / `contents` 要配套）；上层代码只能通过 `type-tag`、`contents`、`shape-area`、`shape-perimeter` 操作图形，不要绕过抽象屏障直接拆内部结构。
- `shape-area` / `shape-perimeter` 内部必须用 `cond`（或等价分派）检查 `type-tag`，分别处理三种标签；遇到未知标签应 `(error ...)`。
- 主程序逐行读取图形、构造对象、计算面积和周长并累加，不要把 `square` / `rect` / `circle` 的计算复制粘贴到顶层几个分支里。
- 建议把单图形计算、打印和汇总拆成辅助函数。

## 数据范围

- `0 <= n <= 100`
- `1 <= s, w, h, r <= 100`
- 结果使用精确有理数，不会溢出。

## 完成后怎么提交和评测

在 `problem2/yourcode.rkt` 中完成（保留 `#lang sicp`）。写完后在章节目录运行：

```bash
racket judge.rkt problem2
```
