# problem1：文具采购结算

## 这道题要做什么

班级采购文具：买若干支铅笔和若干本笔记本，付款后需要算出总价和找零。

这题考查：`define` 命名、前缀算术表达式、复合算式的组合，以及固定格式输出。

## 输入格式

输入一行 5 个非负整数，用空格分隔：

```
pencil-count pencil-price notebook-count notebook-price paid
```

- `pencil-count`：铅笔数量
- `pencil-price`：铅笔单价
- `notebook-count`：笔记本数量
- `notebook-price`：笔记本单价
- `paid`：付款金额

## 按什么规则计算

1. 总价 `total = pencil-count × pencil-price + notebook-count × notebook-price`
2. 找零 `change = paid - total`

题目保证 `paid >= total`。

## 输出格式

输出 2 行：

```
total=总价
change=找零
```

## 样例

输入：

```
7 2 3 15 100
```

计算：铅笔 `7 × 2 = 14`，笔记本 `3 × 15 = 45`，总价 `59`，找零 `100 - 59 = 41`。

输出：

```
total=59
change=41
```

## 输入输出怎么写

第 02 章会系统讲输入输出，本题直接给出所需模板：`(read)` 从标准输入读入一个数字，`(display x)` 输出 `x`，`(newline)` 换行。

```racket
#lang sicp

(define pencil-count (read))
(define pencil-price (read))
(define notebook-count (read))
(define notebook-price (read))
(define paid (read))

(define total 0)    ; TODO：改成正确算式
(define change 0)   ; TODO：改成正确算式

(display "total=")
(display total)
(newline)

(display "change=")
(display change)
(newline)
```

## 数据范围和工程要求

- 所有输入都是非负整数；商品数量和单价不超过 `10^9`。
- 请用 `define` 给总价、找零等结果命名后再输出，不要把整个计算直接塞进 `display`。
- 输入保证合法，不需要额外校验。

## 完成后怎么提交和评测

在 `problem1/yourcode.rkt` 中完成（文件顶部保持 `#lang sicp`）。写完后在章节目录运行：

```bash
racket judge.rkt problem1
```
