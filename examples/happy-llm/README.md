# Happy-LLM 第 1–4 章（中文示例）

来源：[datawhalechina/happy-llm](https://github.com/datawhalechina/happy-llm) 的 `docs/chapter1` 到 `docs/chapter4`，四个 Markdown 文件，约 10 万字符。原作品采用 CC BY-NC-SA 4.0 许可，本目录下的产出沿用同一许可。

| 文件 | 内容 |
|---|---|
| [`cram_out/cheatsheet.pdf`](cram_out/cheatsheet.pdf) | 一张 A4 单面，11 个主题块，94 处引用，字号 8 pt |
| [`cram_out/exam.pdf`](cram_out/exam.pdf)、[`exam_answers.pdf`](cram_out/exam_answers.pdf) | 14 道题：5 道选择，9 道计算与简答 |
| [`cram_out/cards.tsv`](cram_out/cards.tsv) | 34 张 Anki 闪卡 |
| [`cram_out/digest/`](cram_out/digest) | 每章一份带出处的要点摘要 |
| [`cram_out/notes.pdf`](cram_out/notes.pdf)、[`notes.md`](cram_out/notes.md) | 讲义笔记，4 页，127 条带出处的要点 |
| [`cram_out/map.pdf`](cram_out/map.pdf) | 思维导图，48 个节点 |
| [`cram_out/plan.md`](cram_out/plan.md)、[`plan.ics`](cram_out/plan.ics) | 8 天复习计划，可导入日历 |
| [`cram_out/graded.tsv`](cram_out/graded.tsv)、[`mistakes.md`](cram_out/mistakes.md) | 一份**模拟的**学生作答的批改记录和错题本（14 题，5 题待重练） |
| [`cram_out/weak.pdf`](cram_out/weak.pdf)、[`weak_answers.pdf`](cram_out/weak_answers.pdf) | 针对这 5 道错题的重练卷 |

Markdown 没有页码，所以每个小节算一“页”：`[L3 p4]` 是第三章的第 4 个小节（3.1.3 ALBERT）。小节标题列在 `cram_out/sources/manifest.json` 的 `sections` 字段里。文件名里的“第三章”会被识别成 `L3`。

复现：

```bash
python skills/cram-anything/scripts/extract.py <四个章节文件所在目录> --out cram_out
```

```bash
python skills/cram-anything/scripts/build.py cheatsheet cram_out/cheatsheet.typ --pages 1
```

好玩的模式：`cram_out/battle_card.png` 是一场**模拟**的 Boss 战的战报（对战状态在 `battle.json`）；`cram_out/panic.pdf` 是“考前一小时”小抄；`sheet_dark.pdf` 和 `sheet_pastel.pdf` 是同一张小抄的深色和柔和主题。
