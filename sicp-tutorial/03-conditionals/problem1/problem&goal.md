# problem1：坐标与门票分类器

## 这道题要做什么

游乐园的入口系统需要根据游客所在的位置判断他位于平面坐标的哪个象限（或哪条坐标轴上），并根据年龄判断适用的门票类别。

这题考查：`cond` 多分支、`and` / `or` 组合条件、边界情况（`0`）的处理。

## 输入格式

输入一行 3 个整数，用空格分隔：

```
x y age
```

- `x`、`y`：游客所在坐标，范围 `-1000 <= x, y <= 1000`。
- `age`：年龄，非负整数，范围 `0 <= age <= 150`。

## 按什么规则计算

1. 位置 `quadrant`：
   - `x > 0` 且 `y > 0`：`Q1`
   - `x < 0` 且 `y > 0`：`Q2`
   - `x < 0` 且 `y < 0`：`Q3`
   - `x > 0` 且 `y < 0`：`Q4`
   - `x = 0` 且 `y = 0`：`origin`
   - `x = 0` 且 `y != 0`：`y-axis`
   - `x != 0` 且 `y = 0`：`x-axis`
2. 门票类别 `ticket`：
   - `age < 6`：`free`
   - `6 <= age < 18`：`child`
   - `18 <= age < 65`：`adult`
   - `age >= 65`：`senior`

## 输出格式

输出 2 行：

```
quadrant=位置分类
ticket=门票类别
```

## 样例

输入：

```
3 4 15
```

输出：

```
quadrant=Q1
ticket=child
```

## 输入输出怎么写

`(read)` 读取数字，`(display x)` 输出，`(newline)` 换行。可以定义两个结果变量再统一输出：

```racket
#lang sicp

(define x (read))
(define y (read))
(define age (read))

(define quadrant
  (cond ;; TODO：按坐标情况填写分支
        (else 'unknown)))

(define ticket
  (cond ;; TODO：按年龄填写分支
        (else 'unknown)))

(display "quadrant=") (display quadrant) (newline)
(display "ticket=") (display ticket) (newline)
```

提示：分支结果可以直接用字符串（如 `"Q1"`）或符号（如 `'Q1`），`display` 都能输出 `Q1`。注意 `cond` 分支要按从具体到宽泛的顺序写，并把 `origin`、`x-axis`、`y-axis` 等边界情况提前判断清楚。

## 数据范围和工程要求

- 坐标和年龄都在上述范围内，输入合法。
- 必须使用 `cond`（或 `if` / `and` / `or` 组合）进行判断，不能用查表或写死输出。
- 所有 7 种位置情况都要被正确处理，特别是 `x = 0` 或 `y = 0` 的坐标轴与原点。

## 完成后怎么提交和评测

在 `problem1/yourcode.rkt` 中完成（文件顶部保持 `#lang sicp`）。写完后在章节目录运行：

```bash
racket judge.rkt problem1
```
