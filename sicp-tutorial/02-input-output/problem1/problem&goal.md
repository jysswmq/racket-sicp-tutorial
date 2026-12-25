# problem1：姓名与学号报告

## 这道题要做什么

学校系统录入了学生的英文名、英文姓和学号，需要生成一份简短的文本报告：按「姓, 名」格式拼出正式姓名，并从学号中拆出年份和编号。

这题考查：`string-append`、`string-length`、`substring`、`string-ref` 以及字符串和字符的输出方式。

## 输入格式

输入一行 3 个字符串，用空格分隔（按 Racket 字符串字面量给出，带双引号）：

```
"名" "姓" "学号"
```

- 名、姓只含英文字母，不含空格。
- 学号固定为 9 个字符：第 0 位是 1 个大写字母，第 1–4 位是 4 位年份，第 5–8 位是 4 位编号（如 `"S20260427"` 表示年份 `2026`、编号 `0427`）。

## 按什么规则计算

1. `formal`：正式姓名，格式为 `"姓, 名"`（姓 + 英文逗号 + 一个空格 + 名）。
2. `id-length`：学号长度。
3. `year`：学号第 1–4 位（`substring` 取 `[1, 5)`）。
4. `serial`：学号第 5–8 位（`substring` 取 `[5, 9)`）。
5. `last-char`：学号最后一个字符（用 `string-ref` 取最后一个下标）。

## 输出格式

输出 5 行：

```
formal=正式姓名
id-length=学号长度
year=年份
serial=编号
last-char=学号末字符
```

输出字符时请用 `display`，它会直接显示字符本身（例如 `7`），不要输出 `#\7`。

## 样例

输入：

```
"Ada" "Lovelace" "S20260427"
```

输出：

```
formal=Lovelace, Ada
id-length=9
year=2026
serial=0427
last-char=7
```

## 输入输出怎么写

`(read)` 遇到带双引号的记号会读成字符串，例如 `(read)` 读入 `"Ada"` 得到字符串 `"Ada"`。输出多段内容时用多次 `display`，最后用 `newline` 换行：

```racket
#lang sicp

(define first-name (read))
(define last-name (read))
(define student-id (read))

;; TODO：用字符串函数算出 formal、id-length、year、serial、last-char

(display "formal=") (display formal) (newline)
(display "id-length=") (display id-length) (newline)
(display "year=") (display year) (newline)
(display "serial=") (display serial) (newline)
(display "last-char=") (display last-char) (newline)
```

提示：`(substring student-id 1 5)` 取到下标 1、2、3、4 的字符；最后一个字符的下标是 `(- (string-length student-id) 1)`。

## 数据范围和工程要求

- 名和姓长度在 `1` 到 `20` 之间；学号长度保证为 `9`，格式见输入格式。
- 请用 `define` 保存每个结果再输出，不要把所有表达式直接写进 `display`。
- 输出中 `formal` 与 `last-char` 必须分别通过字符串拼接和 `string-ref` 得到。

## 完成后怎么提交和评测

在 `problem1/yourcode.rkt` 中完成（文件顶部保持 `#lang sicp`）。写完后在章节目录运行：

```bash
racket judge.rkt problem1
```
