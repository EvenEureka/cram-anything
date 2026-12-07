# 口试成绩单

**成绩: 中等 (71%)** · 2 题 · L5 · 1 / 10 分钟

| 评分项 | 平均 | 看什么 |
|---|---|---|
| 准确 | 3.0 / 4 | 答案和课件是否一致 |
| 深度 | 2.5 / 4 | 追问之后还站不站得住 |
| 表达 | 3.0 / 4 | 有没有条理、术语对不对、是否切题 |

## 逐题

| # | 问题 | 准确 | 深度 | 表达 | 页码 | 考官评语 |
|---|---|---|---|---|---|---|
| 1 | Derive the Omega(n log n) comparison sort lower bound via decision tree | 3 | 2 | 3 | [L5 p2] | Got decision tree, n! leaves, height >= log L. Could not show log(n!) = Omega(n log n) (n! >= (n/2)^(n/2)); did not answer why binary tree/constant branching matters. |
| 2 | Explain counting sort, what it adds over direct access array sort, and why stability matters for radix sort | 3 | 3 | 3 | [L5 p3] | Chains for duplicates + stability correct; stability keeps earlier (least significant) digit sorts intact, correct. Did not say sort order is least to most significant digit, nor complexity n+u, nor why direct access sort fails on duplicates (overwrite). |

## 正式考试前重读

- [L5 p2] — Derive the Omega(n log n) comparison sort lower bound via decision tree
