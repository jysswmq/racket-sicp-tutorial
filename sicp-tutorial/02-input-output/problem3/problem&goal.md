# problem3：单词与字符体检

## 这道题要做什么

输入一个英文单词，输出它的长度、首尾字符、首字母的大写形式、首字母的下一个字母，以及首尾字符的 ASCII 编码。

这题考查：从字符串中取字符、`char->integer`、`integer->char`、`char-upcase`，以及用 `display` 正确输出字符。

## 输入格式

输入一行 1 个带双引号的字符串 `word`：

```
"racket"
```

- `word` 只含英文字母，长度在 `1` 到 `20` 之间。
- 测试数据保证首字符在 `a` 到 `y` 之间（小写），因此「下一个字母」仍然是合法的小写字母。

## 按什么规则计算

1. `length`：单词长度。
2. `first`：首字符 `(string-ref word 0)`。
3. `last`：末字符 `(string-ref word (- (string-length word) 1))`。
4. `upper-first`：首字符的大写形式 `(char-upcase first)`。
5. `next-first`：首字符的下一个字母，即 `(integer->char (+ 1 (char->integer first)))`。
6. `first-code`：首字符的编码 `(char->integer first)`。
7. `last-code`：末字符的编码 `(char->integer last)`。

## 输出格式

输出 7 行：

```
length=单词长度
first=首字符
last=末字符
upper-first=首字符大写
next-first=首字符下一个字母
first-code=首字符ASCII码
last-code=末字符ASCII码
```

输出字符时请用 `display`，它会直接显示字符本身（如 `r`），不要输出 `#\r`。

## 样例

输入：

```
"racket"
```

`r` 的 ASCII 码是 `114`，`t` 的 ASCII 码是 `116`；`r` 的大写是 `R`，下一个字母是 `s`。

输出：

```
length=6
first=r
last=t
upper-first=R
next-first=s
first-code=114
last-code=116
```

## 输入输出怎么写

```racket
#lang sicp

(define word (read))

(define length (string-length word))
(define first (string-ref word 0))
(define last (string-ref word (- length 1)))

;; TODO：计算 upper-first、next-first、first-code、last-code

(display "length=") (display length) (newline)
(display "first=") (display first) (newline)
(display "last=") (display last) (newline)
(display "upper-first=") (display upper-first) (newline)
(display "next-first=") (display next-first) (newline)
(display "first-code=") (display first-code) (newline)
(display "last-code=") (display last-code) (newline)
```

注意：`(string-ref word 0)` 返回的是**字符**，不是字符串；`char-upcase`、`integer->char` 的结果也都是字符，直接用 `display` 输出即可。

## 数据范围和工程要求

- 单词长度 `1 <= length <= 20`，只含英文字母；首字符保证是 `a`–`y` 的小写字母。
- 7 个结果都要先用 `define` 命名，再统一输出。
- `last` 的下标要用 `(- (string-length word) 1)` 计算，不能假设单词长度固定。
- 必须实际使用字符转换函数，不能把输出字符或编码写死。

## 完成后怎么提交和评测

在 `problem3/yourcode.rkt` 中完成（文件顶部保持 `#lang sicp`）。写完后在章节目录运行：

```bash
racket judge.rkt problem3
```
