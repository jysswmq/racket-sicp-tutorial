# problem1：成绩加分流水线

## 这道题要做什么

一次考试后，老师想给不及格（`< 60`）的同学统一加分，然后统计原始及格人数、加分后及格人数、加分后总分、偶数成绩人数和最高分。

请用高阶函数把这件事组织成一条清晰的数据流水线：用 `map` 变换成绩，用自己写的 `my-filter` 筛选，用自己写的 `my-accumulate` 折叠统计。

## 输入格式

输入两行（字段以空白分隔）：

```
n bonus
score1 score2 ... scoren
```

- `n >= 1`
- `bonus >= 0`
- 每个 `score` 是 `0` 到 `100` 之间的整数。

## 按什么规则计算

对每个原始成绩 `s`，定义加分后成绩 `boosted(s)`：

- 如果 `s < 60`：`boosted(s) = min(100, s + bonus)`
- 如果 `s >= 60`：`boosted(s) = s`（已经及格的不加分）

基于原始成绩表和加分后成绩表，计算：

1. `count`：原始成绩个数 `n`。
2. `raw-pass`：原始成绩中 `>= 60` 的个数。
3. `boosted-pass`：加分后成绩中 `>= 60` 的个数。
4. `boosted-total`：加分后成绩之和。
5. `even-count`：加分后成绩中偶数的个数（包括 `0`）。
6. `highest`：加分后成绩中的最大值。

## 输出格式

输出 6 行：

```
count=数值
raw-pass=数值
boosted-pass=数值
boosted-total=数值
even-count=数值
highest=数值
```

## 样例

输入：

```
5 10
55 60 45 80 95
```

加分后成绩为 `(65 60 55 80 95)`。

输出：

```
count=5
raw-pass=3
boosted-pass=4
boosted-total=355
even-count=2
highest=95
```

## 必须实现的函数与工程要求

请在源码中**必须** `define` 以下两个高阶函数（名称完全一致，评测器会检查）：

- `(my-filter pred lst)`：返回只保留满足 `(pred x)` 的元素的新表，顺序不变。
- `(my-accumulate op initial lst)`：右折叠，满足
  `(my-accumulate op initial '(x1 x2 ... xn)) = (op x1 (op x2 (... (op xn initial))))`，空表返回 `initial`。

同时要求：

- 用内置 `map` 对原始成绩表生成加分后的表；
- 用 `my-filter` 完成及格/偶数筛选；
- 用 `my-accumulate` 完成计数、求和和求最大值等折叠统计。
- 可以额外定义 `boost-score`、`max-of` 等辅助函数，但不要把全部逻辑塞进一个 `let` 或一个函数里。

## 完成后怎么提交和评测

在 `problem1/yourcode.rkt` 中完成（保留 `#lang sicp`）。写完后在章节目录运行：

```bash
racket judge.rkt problem1
```
