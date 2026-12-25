# problem2：运动补给与时间换算

## 这道题要做什么

运动结束后，需要把总运动时间换算成「时 / 分 / 秒」，同时计算补给饮料的总体积：每瓶饮料恰好 `3/4` 升，需要分别给出**精确数**结果和**浮点数**结果进行对比。

这题考查：`quotient` / `remainder` 的整除拆分、精确除法 `/` 与浮点数的区别、`define` 组织中间结果。

## 输入格式

输入一行 2 个非负整数，用空格分隔：

```
total-seconds bottles
```

- `total-seconds`：总运动秒数
- `bottles`：饮料瓶数（至少 1 瓶）

## 按什么规则计算

1. 时间换算：
   - `hours = total-seconds ÷ 3600 的整数商`
   - 剩下的秒数 `rest = total-seconds mod 3600`
   - `minutes = rest ÷ 60 的整数商`
   - `seconds = rest mod 60`
2. 精确体积：`exact-volume = bottles × 3/4`，必须用精确数计算（例如 7 瓶得到 `21/4`，显示为 `21/4`）。
3. 浮点体积：`float-volume = bottles × 0.75`，必须用浮点数计算（例如 4 瓶得到 `3.0`，显示为 `3.0`）。

## 输出格式

输出 5 行：

```
hours=小时
minutes=分钟
seconds=秒
exact-volume=精确体积
float-volume=浮点体积
```

## 样例

输入：

```
3725 7
```

`3725 = 1 × 3600 + 125`，`125 = 2 × 60 + 5`；`7 × 3/4 = 21/4`；`7 × 0.75 = 5.25`。

输出：

```
hours=1
minutes=2
seconds=5
exact-volume=21/4
float-volume=5.25
```

## 输入输出怎么写

`(read)` 读入一个数字，`(display x)` 输出 `x`，`(newline)` 换行。本题可直接使用下面的框架：

```racket
#lang sicp

(define total-seconds (read))
(define bottles (read))

;; TODO：用 quotient / remainder 算出 hours、minutes、seconds
;; TODO：分别用精确数和浮点数算出两个体积

(display "hours=") (display hours) (newline)
(display "minutes=") (display minutes) (newline)
(display "seconds=") (display seconds) (newline)
(display "exact-volume=") (display exact-volume) (newline)
(display "float-volume=") (display float-volume) (newline)
```

提示：`(/ (* bottles 3) 4)` 得到精确数，而 `(* bottles 0.75)` 得到浮点数（例如 `(display 3.0)` 输出 `3.0`，`(display 0.75)` 输出 `0.75`）。

## 数据范围和工程要求

- `0 <= total-seconds <= 10^9`，`1 <= bottles <= 1000`。
- 请用 `define` 保存每一步的中间结果（如剩余秒数、精确体积等），不要把全部算式堆在同一行。
- 输出中的 `exact-volume` 和 `float-volume` 必须分别用精确数、浮点数计算，不能互相替代。

## 完成后怎么提交和评测

在 `problem2/yourcode.rkt` 中完成（文件顶部保持 `#lang sicp`）。写完后在章节目录运行：

```bash
racket judge.rkt problem2
```
