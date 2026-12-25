# 02 输入输出与字符串

> 对应 C 语言：`printf` / `scanf`、`<string.h>` 字符串函数
> 对应 SICP：1.1 表达式、2.3.2 符号求导（字符串与符号的基础）

## 先记住一句话

程序要和人交流：`read` 把数据读进来，`display` 把结果写出去；字符串就是双引号里的一串字符。

## 本节目标

- 会用 `display` / `write` / `newline` 输出
- 会用 `read` / `read-char` 从键盘读输入
- 掌握常用字符串函数
- 了解最简单的文件读写

## 1. 输出：`display`、`write`、`newline`

| 函数 | 作用 |
| --- | --- |
| `(display x)` | 给人看：字符串不带引号，字符直接显示 |
| `(write x)` | 给程序看：字符串带引号，字符显示为 `#\a` |
| `(write-char c)` | 输出一个字符本身 |
| `(newline)` | 输出换行 |

`display` 和 `write` 的区别：

| 值 | `display` 输出 | `write` 输出 |
| --- | --- | --- |
| `"hi"` | `hi` | `"hi"` |
| `#\a` | `a` | `#\a` |
| `(list 1 2)` | `(1 2)` | `(1 2)` |
| `#t` | `#t` | `#t` |

要点：

- **`display` 一次只能输出一个对象**（它的第二个参数是端口，不是第二段文字）。要输出多段内容，用多次 `display`，或用 `string-append` 先拼成一个字符串。
- 没有 `printf` 的 `%d` 占位符，拼接字符串用 `string-append` + `number->string`。
- `newline` 输出一个换行符，忘记它会发现所有输出挤在一行。
- 只有顶层表达式会自动打印结果；函数/`begin` 内部的表达式要自己 `display`。

## 2. 输入：`read` 与 `read-char`

- `(read)` 读入**一个 S 表达式数据**，不会求值：输入 `42` 得数字 `42`；输入 `(1 2 3)` 得表；输入 `hello` 得符号；输入 `"hi"` 得字符串。
- `(read-char)` 读入一个字符（如 `#\a`）；`(peek-char)` 偷看下一个字符但不消费它。
- `(eof-object? x)` 判断是不是读到了文件末尾。
- 在 DrRacket 里点 Run 后，交互区会出现输入提示；命令行运行时直接在终端输入后回车。
- 脚本里的 `(read)` 没有输入时会一直等待，所以演示程序里没有调用它，可以自己新建文件或进 REPL 试。

## 3. 字符串操作速查

| 表达式 | 结果 | 说明 |
| --- | --- | --- |
| `(string-append "Hello, " "Racket!")` | `"Hello, Racket!"` | 拼接 |
| `(string-length "racket")` | `6` | 长度 |
| `(string-ref "racket" 0)` | `#\r` | 取第 i 个字符（**返回字符**），下标从 0 开始 |
| `(substring "racket" 1 4)` | `"ack"` | 子串，**左闭右开** `[1, 4)` |
| `(string=? "abc" "abc")` | `#t` | 相等比较 |
| `(string<? "apple" "banana")` | `#t` | 字典序比较，还有 `string>?` `string<=?` `string>=?` |
| `(number->string 42)` | `"42"` | 数字转字符串 |
| `(number->string 255 16)` | `"ff"` | 十六进制（第二个参数是进制） |
| `(string->number "42")` | `42` | 字符串转数字；无法解析返回 `#f` |
| `(string->number "ff" 16)` | `255` | 按指定进制解析 |
| `(string->symbol "abc")` | `abc` | 字符串转符号 |
| `(symbol->string 'abc)` | `"abc"` | 符号转字符串 |

> `string->list`、`list->string`、`reverse` 涉及第 06 章的表操作，本章不要求；本章题目只用上面的字符串和字符函数。

## 4. 字符

字符以 `#\` 开头：`#\a`、`#\A`、`#\5`、`#\space`、`#\#`。常用函数：

| 表达式 | 结果 | 说明 |
| --- | --- | --- |
| `(char->integer #\a)` | `97` | ASCII 码 |
| `(integer->char 98)` | `#\b` | 码转字符 |
| `(char-upcase #\a)` | `#\A` | 转大写 |
| `(char=? #\a #\a)` | `#t` | 字符比较 |

## 5. 文件读写（进阶，先了解）

```racket
;; 写文件：把“要做的事”包在一个 lambda 里，结束后自动关闭文件
(with-output-to-file "data.txt"
  (lambda ()
    (display "hello file")
    (newline)
    (display 42)))

;; 读文件：同样用 lambda 包住读取动作
(with-input-from-file "data.txt"
  (lambda ()
    (display (read))       ; hello    （符号）
    (newline)
    (display (read))       ; 42
    (newline)))
```

也有手动开关门的写法：`open-output-file` / `close-output-port`、`open-input-file` / `close-input-port`，记得成对使用。

## 6. 演示与题目

- **`demo.rkt`**：一个「名片 + 票务小工具」场景，演示各种输出、字符串转换和字符操作（不调用 `(read)`，不会卡住）。先预测输出再运行。
- **`problem1/`**：姓名与学号报告——读入姓名和学号字符串，用 `string-append` / `substring` / `string-ref` 输出全名、长度、年份、编号和末字符。
- **`problem2/`**：票务小票与数字字符串——拼接小票文字、把总价转成十六进制字符串，并把数字字符串解析成数字求和。
- **`problem3/`**：单词与字符体检——读取一个单词，输出长度、首尾字符、大写形式、下一个字母和字符编码。

每道题的题面在 `problemN/problem&goal.md`，你在 `problemN/yourcode.rkt` 中写程序；`judge.rkt` 用题面样例和隐藏测试点评测，不提供参考答案。

题目中的字符串输入按 Racket 字符串字面量给出（带双引号，如 `"Ada"`），`(read)` 读入后直接就是字符串；单词/字符题也通过单词字符串配合 `string-ref` 取出字符。输出字符时用 `display`（字符直接显示，不带 `#\`）。

### 本地评测

在本章目录下运行（Git Bash）：

```bash
racket judge.rkt                 # 评测全部题目
racket judge.rkt problem1        # 只评测 problem1/yourcode.rkt
racket judge.rkt problem1 某文件.rkt  # 评测指定文件
racket judge.rkt --help          # 查看用法
```

评测结果包括 `AC`（通过）、`WA`（输出不一致）、`RE`（运行时错误）、`CE`（语法错误或未满足代码要求）、`TLE`（超过 3 秒）。全部题目 `AC` 时命令退出码为 0。

## C 语言对照

| C | Racket |
| --- | --- |
| `printf("Hello\n");` | `(display "Hello") (newline)` |
| `printf("x = %d\n", x);` | `(display (string-append "x = " (number->string x))) (newline)` |
| `scanf("%d", &x);` | `(define x (read))` |
| `getchar()` | `(read-char)` |
| `strlen(s)` | `(string-length s)` |
| `strcat(a, b)` | `(string-append a b)` |
| `strcmp(a, b) == 0` | `(string=? a b)` |
| `sprintf(buf, "%d", n)` | `(number->string n)` |

## 常见错误

1. **`(display "a" "b")` 报错**：`display` 的第二个参数是端口而不是第二段文字。应该写 `(display "a") (display "b")`。
2. **输出全挤在一行**：忘了 `newline`。
3. **`(string-ref "abc" 0)` 得到 `#\a` 而不是 `"a"`**：它返回的是单个字符；要字符串用 `(substring "abc" 0 1)`。
4. **`substring` 多取/少取一个字符**：结束下标**不包含**在内，`(substring "abc" 0 2)` 是 `"ab"`。
5. **`(read)` 让程序“卡住”**：它在等你输入，不是死循环；在 DrRacket 交互区输入并回车即可。
6. **`(string->number "abc")` 得到 `#f`**：解析失败返回 `#f`，用之前记得判断。

## 题目清单

| 题号 | 任务 | 考察点 |
| --- | --- | --- |
| [problem1](problem1/problem&goal.md) | 姓名与学号报告 | `string-append`、`substring`、`string-ref`、`string-length` |
| [problem2](problem2/problem&goal.md) | 票务小票与数字字符串 | 数字/字符串互转、进制、字符串拼接 |
| [problem3](problem3/problem&goal.md) | 单词与字符体检 | 字符提取、`char->integer`、`integer->char`、`char-upcase` |
