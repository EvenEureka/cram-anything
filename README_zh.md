<div align="center">

# Cram-Anything

### 把课件丢进来：小抄、模拟卷、笔记、思维导图、复习计划、错题本，一个技能全包。

给 Claude Code 等编程智能体用的技能（skill）。

[English](README.md) · 简体中文

<img src="docs/img/cheatsheet_zh.png" width="92%" alt="由 Happy-LLM 前四章生成的一页小抄">

<sub>《Happy-LLM》前四章（约 10 万字）→ 一张 A4。11 个主题块，94 处出处引用，字号自动选到刚好填满。</sub>

</div>

## 它能帮你做什么

一个只读你自己课件的辅导老师，从开学用到考前一晚。

| | 你说 | 你得到 |
|---|---|---|
| 📄 | “做小抄，允许带一张 A4” | **小抄** `cheatsheet.pdf`：正好填满允许的页数，字号自动选到能放下的最大值 |
| 📝 | “出一套模拟卷” | **模拟卷和答案** `exam.pdf` `exam_answers.pdf`：按这门课的风格出新题，每个答案标出该回看哪一页 |
| 🃏 | “做闪卡” | **闪卡** `cards.tsv`：直接导入 Anki |
| 📒 | “整理笔记” | **讲义笔记** `notes.md` `notes.pdf`：每讲一节，每条要点带出处 |
| 🧠 | “画思维导图” | **思维导图** `map.pdf`：整门课一张图，矢量，可打印 |
| 📅 | “15 号考试，每天两小时” | **复习计划** `plan.md` `plan.ics`：按天排好，可导入日历 |
| ✅ | “帮我批改” | **批改 + 错题本** `mistakes.md`：记下每道题错在哪，按讲次统计正确率 |
| 🎯 | “针对错题再练” | **错题重练卷** `weak.pdf`：每道错题换数字再考一次，做对的从错题本里划掉 |
| 💬 | “抽问我” | 在对话里一题一题问，答错的隔几题换个问法再来 |
| 🧑‍🏫 | “讲讲第 5 讲”“这道题不会” | 用课件的记号讲解，讲一段问一句；作业只给下一步提示，不直接给答案 |

**每一行都有出处。** 每个知识块、每道题、每张卡片、每个导图节点都带 `[L3 p2]` 这样的标记：第 3 讲第 2 页。引用指向不存在的页码时构建会失败，完全没覆盖到的讲次也会被列出来。

<div align="center">
<img src="docs/img/map_zh.png" width="80%" alt="由 Happy-LLM 前四章生成的思维导图">
</div>

## 快速开始

直接告诉你的编程智能体（Claude Code、Codex 等）：

```
下载 https://github.com/EvenEureka/cram-anything，安装这个 skill，然后用这个文件夹里的课件给我做小抄。考试允许带一张 A4 纸，正反面。
```

或者手动安装：

```bash
git clone https://github.com/EvenEureka/cram-anything
```

```bash
cp -r cram-anything/skills/cram-anything ~/.claude/skills/
```

```bash
pip install typst pymupdf python-pptx
```

然后在放课件的文件夹里打开 Claude Code，输入：

```
/cram-anything  期中考第 1–5 讲，允许带一张 A4 纸，正反面。
```

不需要安装 LaTeX。排版用 [Typst](https://typst.app)，随 `pip install` 装好，一页小抄编译不到一秒。中文课件直接使用系统自带字体。

## 工作流程

```
你的 PDF / PPTX / 笔记
        │  extract.py      每一页打上标记  === L3 p2 ===
        ▼
   智能体通读全部材料，写出小抄、试卷、笔记、导图、计划
        │  build.py        引用 · 覆盖 · 版面 · 答案 逐项检查
        ▼
   有一项没过 → 智能体修改并重新构建
        ▼
   PDF、Anki 卡片、日历文件
        │  track.py        记录每次作答，汇总薄弱页
        ▼
   错题本 → 重练卷 → 调整后的复习计划
```

阅读、写作和讲解交给智能体，数页数、核对引用和记账交给三个小脚本。不需要服务器，不需要额外的 API key。

## 不用向量数据库

回答“这个在课件哪一页”时，智能体在带页码的文字上做本地关键词检索。在一门 1427 页的课上，用 20 个故意换了说法的问题测试（其中 8 个是中文问题对英文课件），答案页进入前 5 的有 17 个，讲次找对的有 20 个。[详情](examples/cs329z/retrieval_eval)

## 示例

- [`examples/happy-llm`](examples/happy-llm)：Datawhale《Happy-LLM》第 1–4 章的全部十种产出（中文，CC BY-NC-SA 4.0）。
- [`examples/mit6006`](examples/mit6006)：MIT 6.006 第 1–5 讲的完整产出（讲义版权归 MIT OpenCourseWare，CC BY-NC-SA 4.0）。
- [`examples/cs329z`](examples/cs329z)：Stanford CS 329Z 整门课 16 讲、1427 页 slides 的做法说明。

## 分享你的课程

为一门课件公开的课做了小抄？新建 `examples/<学校>-<课程>/`，附一份写明来源和许可的 README，然后提交 PR。

## 许可

代码：MIT。示例产出遵循其来源材料的许可。
