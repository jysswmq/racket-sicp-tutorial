# problem3：棋盘麦粒与类型判断

## 这道题要做什么

传说中的棋盘麦粒问题：棋盘第 1 格放 1 粒麦子，之后每一格都是前一格的 2 倍。请计算：
- 第 `n` 格放多少粒麦子；
- 前 `n` 格一共多少粒麦子。

同时，程序里还定义了两个固定值 `price = 3/4` 和 `label = "apple"`，请用类型谓词输出它们的类型判断结果。

这题考查：`expt`、Racket 任意精度大整数、精确数，以及 `number?` / `integer?` / `exact?` / `string?` / `symbol?` 等谓词。

## 输入格式

输入一行 1 个整数 `n`，满足 `1 <= n <= 64`。

## 按什么规则计算

1. 第 `n` 格的麦粒数 `last = 2^(n-1)`（第 1 格是 `2^0 = 1`）。
2. 前 `n` 格的总麦粒数 `total = 2^n - 1`。
3. 在程序中固定定义：
   - `(define price 3/4)`
   - `(define label "apple")`
4. 用谓词判断下面 5 项并输出结果（`#t` 或 `#f`）：
   - `price-is-number`：`(number? price)`
   - `price-is-integer`：`(integer? price)`
   - `price-is-exact`：`(exact? price)`
   - `label-is-string`：`(string? label)`
   - `label-is-symbol`：`(symbol? label)`

## 输出格式

输出 7 行：

```
last=第n格麦粒数
total=前n格麦粒总数
price-is-number=布尔值
price-is-integer=布尔值
price-is-exact=布尔值
label-is-string=布尔值
label-is-symbol=布尔值
```

## 样例

输入：

```
64
```

`2^63 = 9223372036854775808`，`2^64 - 1 = 18446744073709551615`。

输出：

```
last=9223372036854775808
total=18446744073709551615
price-is-number=#t
price-is-integer=#f
price-is-exact=#t
label-is-string=#t
label-is-symbol=#f
```

## 输入输出怎么写

`(read)` 读入一个数字，`(display x)` 输出 `x`，`(newline)` 换行；`display` 输出布尔值时会直接显示 `#t` 或 `#f`。

```racket
#lang sicp

(define n (read))
(define price 3/4)
(define label "apple")

;; TODO：计算 last（第 n 格）和 total（前 n 格）
;; TODO：用谓词计算 5 个布尔结果，例如 (define price-is-number (number? price))

(display "last=") (display last) (newline)
(display "total=") (display total) (newline)
(display "price-is-number=") (display price-is-number) (newline)
(display "price-is-integer=") (display price-is-integer) (newline)
(display "price-is-exact=") (display price-is-exact) (newline)
(display "label-is-string=") (display label-is-string) (newline)
(display "label-is-symbol=") (display label-is-symbol) (newline)
```

注意：Racket 整数没有固定上限，`(expt 2 63)` 不会溢出，不要用浮点数近似。

## 数据范围和工程要求

- `1 <= n <= 64`，结果最大到 `2^64 - 1`，必须使用精确整数计算。
- 5 个判断结果必须先 `define` 成有名字的变量，再统一输出。
- 必须实际使用谓词函数计算结果，不能直接把 `#t` / `#f` 写死。

## 完成后怎么提交和评测

在 `problem3/yourcode.rkt` 中完成（文件顶部保持 `#lang sicp`）。写完后在章节目录运行：

```bash
racket judge.rkt problem3
```
