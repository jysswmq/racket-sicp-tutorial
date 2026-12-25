# problem2：票务小票与数字字符串

## 这道题要做什么

售票处需要打印一行小票文字，并把总价同时转换成十六进制字符串；另外，系统还会收到两个以字符串形式表示的数字，需要解析成数字后求和、再转回字符串。

这题考查：`string-append`、`number->string`（含进制参数）、`string->number` 以及数字与字符串的相互转换。

## 输入格式

输入一行 4 项，用空格分隔：

```
ticket-count ticket-price s1 s2
```

- `ticket-count`、`ticket-price`：非负整数，直接由 `(read)` 读成数字。
- `s1`、`s2`：带双引号的字符串，内容是可解析的十进制整数（可能是负数，如 `"42"`、`"-42"`）。

样例输入：

```
3 29 "140" "38"
```

## 按什么规则计算

1. `total = ticket-count × ticket-price`
2. `receipt`：`"TOTAL: "` 与 `total` 的十进制字符串拼接而成。
3. `hex-total`：`total` 的十六进制字符串（小写字母）。
4. `n1 = string->number(s1)`，`n2 = string->number(s2)`
5. `sum = n1 + n2`
6. `sum-text = number->string(sum)`（十进制字符串）
7. `n2-text = number->string(n2)`（十进制字符串）

## 输出格式

输出 7 行：

```
total=总价
receipt=TOTAL: 总价
hex-total=总价的十六进制字符串
n1=s1解析后的数字
n2-text=s2解析后的数字字符串
sum=两数之和
sum-text=和的十进制字符串
```

## 样例

输入：

```
3 29 "140" "38"
```

计算：`total = 3 × 29 = 87`，`87` 的十六进制是 `57`；`140 + 38 = 178`。

输出：

```
total=87
receipt=TOTAL: 87
hex-total=57
n1=140
n2-text=38
sum=178
sum-text=178
```

## 输入输出怎么写

- `(number->string 87 16)` 得到 `"57"`；不传进制参数时默认十进制。
- `(string->number "140")` 得到数字 `140`；`(string->number "-42")` 得到 `-42`。
- 小票行可以直接 `(display "receipt=TOTAL: ")` 后再 `(display total)`，或先用 `string-append` 拼出 `receipt` 再统一输出；两种写法都行。

```racket
#lang sicp

(define ticket-count (read))
(define ticket-price (read))
(define s1 (read))
(define s2 (read))

;; TODO：计算 total、receipt、hex-total、n1、n2、n2-text、sum、sum-text
```

## 数据范围和工程要求

- `0 <= ticket-count, ticket-price <= 1000000`，总价保证非负。
- `s1`、`s2` 保证是合法的十进制整数字符串，不需要处理解析失败的情况。
- `hex-total` 和 `sum-text` 必须是字符串类型，分别由 `number->string` 生成；`n2-text` 也必须由转换得到，不能直接把输入 `s2` 原样输出（当 `s2` 是 `"-42"` 时二者相同，但请通过数字转换得到）。
- 输入的顺序固定为计数、单价、`s1`、`s2`，注意不要读错。

## 完成后怎么提交和评测

在 `problem2/yourcode.rkt` 中完成（文件顶部保持 `#lang sicp`）。写完后在章节目录运行：

```bash
racket judge.rkt problem2
```
