# problem3：可变库存管理器

## 这道题要做什么

商店里有若干商品，每件商品有名称、单价和库存。请用**可变序对**（`list` 创建的记录 + `set-car!` / `set-cdr!`）维护商品，并批量处理销售、补货、改价、查询和总值统计。

这题对应 SICP 3.3 的「共享和可变数据」：商品记录本身放在表中，更新价格或库存时直接修改已有记录，而不是重新构造整张表。

## 输入格式

输入如下（字段以空白分隔）：

```
n
name1 price1 stock1
name2 price2 stock2
...
namen pricen stockn
q
<指令 1>
...
<指令 q>
```

- `n >= 1`：商品种类数。
- 每个 `name` 是一个不带引号的英文单词（`read` 读入后是符号），各商品名称唯一。
- `price` 和 `stock` 是非负整数。
- `q >= 0`：指令条数。

接下来 `q` 条指令，每条指令占一行：

```
sale name qty
restock name qty
set-price name newprice
query name
total
```

- 指令中出现的 `name` 保证是已有商品。
- `qty >= 0`，`newprice >= 0`。

## 指令说明

1. `sale name qty`
   - 如果 `qty <= 当前库存`：库存减少 `qty`（`qty = 0` 也算成功），价格不变。
     - 输出：`OK <name> price=<当前单价> stock=<新库存>`
   - 如果 `qty > 当前库存`：库存不足，**库存和价格都不变**。
     - 输出：`NO-STOCK <name> stock=<当前库存>`

2. `restock name qty`
   - 库存增加 `qty`，价格不变。
   - 输出：`OK <name> price=<当前单价> stock=<新库存>`

3. `set-price name newprice`
   - 把该商品单价改为 `newprice`，库存不变。
   - 输出：`OK <name> price=<新单价> stock=<当前库存>`

4. `query name`
   - 不改变状态。
   - 输出：`ITEM <name> price=<当前单价> stock=<当前库存>`

5. `total`
   - 不改变状态；计算所有商品的 `单价 × 库存` 之和。
   - 输出：`TOTAL <总值>`

`q = 0` 时不输出任何内容。

## 输出格式

每条指令输出一行（`total` 输出一行，`sale` 失败时输出 `NO-STOCK` 行），商品名直接输出（不要带单引号），数值直接输出整数。

## 样例

输入：

```
3
apple 3 20
milk 12 5
bread 5 10
7
sale apple 6
sale milk 7
restock milk 4
set-price apple 4
query apple
sale bread 10
total
```

过程：

- `apple` 卖 6 个后库存 14；
- `milk` 库存只有 5，卖 7 个失败；
- `milk` 补货 4 个后库存 9；
- `apple` 改价为 4；
- 查询 `apple`：价格 4、库存 14；
- `bread` 卖 10 个后库存 0；
- 总值 = `4*14 + 12*9 + 5*0 = 56 + 108 + 0 = 164`。

输出：

```
OK apple price=3 stock=14
NO-STOCK milk stock=5
OK milk price=12 stock=9
OK apple price=4 stock=14
ITEM apple price=4 stock=14
OK bread price=5 stock=0
TOTAL 164
```

## 工程要求

- 每个商品必须表示为可变记录，建议结构为 `(list name price stock)`（即一个三格表，价格和库存能被原地修改）。
- 更新价格或库存时，使用 `set-car!` / `set-cdr!` 修改已有商品记录（例如修改价格的格子、库存的格子），不要通过重建整张商品表来「假装」修改。
- 建议分别写 `make-item`、`find-item`（按名称查找）、`item-total`（单个商品价值）、`total-value`（所有商品总值）等辅助函数，以及读取并逐条处理指令的递归/循环过程。
- 不需要定义固定的接口函数名，但代码应能通过 `judge.rkt` 的隐藏测试。

## 数据范围

- `1 <= n <= 50`，`0 <= q <= 100`
- `price, stock, qty, newprice` 为非负整数，总价值在整数范围内。

## 完成后怎么提交和评测

在 `problem3/yourcode.rkt` 中完成（保留 `#lang sicp`）。写完后在章节目录运行：

```bash
racket judge.rkt problem3
```
