# problem2：校园日程助手

## 这道题要做什么

输入一个星期的英文缩写、一个年份和一个分数，输出三项判断结果：
1. 这一天是工作日、周末还是未知；
2. 这一年是不是闰年；
3. 这个分数对应的等级。

这题考查：`case` 与符号分派、`and` / `or` / `not` 逻辑组合、`cond` 多分支和取余运算。

## 输入格式

输入一行 3 项，用空格分隔：

```
day year score
```

- `day`：不带引号的英文缩写字面量，例如 `sat`；用 `(read)` 读入后是符号。
- `year`：正整数，`1 <= year <= 10000`。
- `score`：整数，`0 <= score <= 100`。

样例输入：

```
sat 2024 85
```

## 按什么规则计算

1. `day` 类型：
   - `mon`、`tue`、`wed`、`thu`、`fri`：`workday`
   - `sat`、`sun`：`weekend`
   - 其他任何符号：`unknown`
   - 要求使用 `case` 对星期进行分派。
2. `leap` 闰年判断：
   - 能被 400 整除，或者能被 4 整除但不能被 100 整除：`YES`
   - 否则：`NO`
   - 要求用 `and` / `or` / `not` 组合条件（可用 `(remainder year 4)`、`(zero? ...)` 或 `(= ... 0)` 判断整除）。
3. `grade` 成绩等级（用 `cond`）：
   - `score >= 90`：`A`
   - `score >= 80`：`B`
   - `score >= 70`：`C`
   - `score >= 60`：`D`
   - 否则：`F`

## 输出格式

输出 3 行：

```
day=类型
leap=YES或NO
grade=等级
```

## 样例

输入：

```
sat 2024 85
```

- `sat` 是周末；
- 2024 能被 4 整除且不能被 100 整除，是闰年；
- 85 分在 `[80, 90)` 范围内，是 `B`。

输出：

```
day=weekend
leap=YES
grade=B
```

## 输入输出怎么写

`(read)` 读到不带双引号的单词时得到的是**符号**，例如 `(read)` 读入 `sat` 得到符号 `sat`，正好可以直接作为 `case` 的 key：

```racket
#lang sicp

(define day (read))
(define year (read))
(define score (read))

(define day-type
  (case day
    ;; TODO：填写 mon/tue/wed/thu/fri、sat/sun 和 else 分支
    (else 'unknown)))

;; TODO：定义 leap 和 grade

(display "day=") (display day-type) (newline)
(display "leap=") (display leap) (newline)
(display "grade=") (display grade) (newline)
```

注意：`case` 的分支候选要写 `((mon tue wed thu fri) 'workday)` 这种形式，不是 `((?mon ...) ...)`，也不要给候选加单引号。

## 数据范围和工程要求

- 星期输入只可能是小写英文缩写或任意其他小写符号；年份和分数在给定范围内。
- `day` 必须用 `case` 分派；闰年必须体现「能被 400 整除，或能被 4 整除且不能被 100 整除」的逻辑；成绩必须用 `cond` 按从高到低的顺序判断。
- 输入保证合法，不需要额外校验。

## 完成后怎么提交和评测

在 `problem2/yourcode.rkt` 中完成（文件顶部保持 `#lang sicp`）。写完后在章节目录运行：

```bash
racket judge.rkt problem2
```
