# problem2：几何命令计算器

## 这道题要做什么

请实现一个小型几何计算器：程序先读入一个**命令符号**，再根据命令读入相应参数，调用辅助函数完成计算并输出结果。

这题考查：命令分派、辅助函数组织、`let` 绑定中间结果以及整数运算。

## 输入格式

输入为一行，第一个记号是命令符号，后面是参数。支持 4 种命令：

| 命令 | 参数 | 说明 |
| --- | --- | --- |
| `rect w h` | 两个正整数 | 矩形宽 `w`、高 `h` |
| `box a b c` | 三个正整数 | 长方体三条棱长 |
| `tri a b c` | 三个正整数 | 三角形三边长（保证能构成非退化三角形） |
| `points x1 y1 x2 y2` | 四个整数 | 平面上两点坐标 |

## 按什么规则计算和输出

不同命令输出不同内容，但都严格按下面的行数和格式：

### `rect w h`

```
area=w*h
perimeter=2*(w+h)
```

### `box a b c`

```
surface=2*(a*b+b*c+c*a)
volume=a*b*c
```

### `tri a b c`

```
perimeter=a+b+c
kind=equilateral|isosceles|scalene
```

- 三边全相等：`equilateral`
- 恰有两边相等：`isosceles`
- 三边互不相等：`scalene`

注意：先判断三边全相等，否则等边会被误判为等腰。

### `points x1 y1 x2 y2`

设 `dx = x2 - x1`，`dy = y2 - y1`：

```
manhattan=|dx|+|dy|
distance2=dx*dx+dy*dy
axis=yes|no
```

- 当 `dx = 0` 或 `dy = 0` 时 `axis=yes`（两点在同一条水平线或竖直线上，两点重合也算 `yes`）；否则 `axis=no`。

## 样例

输入：

```
points 0 0 3 4
```

输出：

```
manhattan=7
distance2=25
axis=no
```

另一个样例：

输入：

```
tri 5 5 8
```

输出：

```
perimeter=18
kind=isosceles
```

## 数据范围和工程要求

- 坐标在 `-1000000` 到 `1000000` 之间；几何长度和体积保证在整数范围内（Racket 整数不会溢出）。
- 请为不同命令拆出辅助函数（例如计算距离平方、分类三角形），主流程用命令分派选择分支。
- 输入保证命令和参数合法，不需要处理未知命令。

## 完成后怎么提交和评测

在 `problem2/yourcode.rkt` 中完成（文件顶部保持 `#lang sicp`）。写完后在章节目录运行：

```bash
racket judge.rkt problem2
```
