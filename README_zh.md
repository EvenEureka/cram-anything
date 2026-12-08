<div align="center">

<p align="center"><img src="docs/img/banner_zh.png" alt="Cram-Anything" width="100%"></p>

<h1 align="center">Cram-Anything：住在你编程智能体里的备考老师</h1>

<p align="center">
  <a href="README.md"><img alt="English" height="34" src="https://img.shields.io/badge/English-CDCFD4"></a>&nbsp;
  <a href="README_zh.md"><img alt="简体中文" height="34" src="https://img.shields.io/badge/简体中文-BCDCF7"></a>
</p>

[![License](https://img.shields.io/badge/License-MIT-blue?style=flat-square)](LICENSE) [![Stars](https://img.shields.io/github/stars/EvenEureka/cram-anything?style=flat-square&color=f59e0b)](https://github.com/EvenEureka/cram-anything/stargazers) [![Claude Code](https://img.shields.io/badge/Claude_Code-skill-8b5cf6?style=flat-square)](skills/cram-anything/SKILL.md) [![Typst](https://img.shields.io/badge/排版-Typst-239dad?style=flat-square)](https://typst.app) [![No server](https://img.shields.io/badge/服务器-不需要-10b981?style=flat-square)](#-工作原理) [![No API key](https://img.shields.io/badge/额外_API_key-不需要-10b981?style=flat-square)](#-工作原理) [![Python](https://img.shields.io/badge/Python-3.9+-3776ab?style=flat-square&logo=python&logoColor=white)](requirements.txt)

[核心特性](#-核心特性) · [产出一览](#-产出一览) · [好玩的模式](#-好玩的模式) · [模拟口试](#-模拟口试) · [快速开始](#-快速开始) · [十句话](#-十句话十件事) · [工作原理](#-工作原理) · [示例](#-示例) · [路线图](#%EF%B8%8F-路线图)

</div>

<div align="center">
<img src="docs/img/hero_zh.png" alt="由 Happy-LLM 前四章生成的一页小抄、思维导图和模拟卷答案" width="900">

<sub>《Happy-LLM》前四章（约 10 万字）丢进去，拿到一张正好填满的 A4 小抄、一张思维导图和一套带答案的模拟卷。</sub>
</div>

---

### 📰 动态

- **2026-12-07** 🎤 v1.2：模拟口试，带追问和语音回答，分考试和练习两种模式。
- **2026-12-06** 🎮 v1.1：带战报的 Boss 战、临时抱佛脚模式、老师人设、小抄主题。
- **2026-12-06** 🎓 Cram-Anything 发布：一个技能做十件备考的事，附中英文示例。

## ✨ 核心特性

Cram-Anything 把你已经在用的编程智能体变成一位只读你自己课件的老师。

- **小抄正好填满允许的页数** — “一张 A4 正反面”就是两整页。构建脚本自动选出能放下的最大字号，并告诉智能体该删还是该加，直到最后一页填满。
- **每一行都标出处** — 每个知识块、每道题、每张卡片、每个导图节点都带 `[L3 p2]` 这样的标记。引用指向不存在的页码时，构建直接失败。
- **一个技能，十件事** — 小抄、模拟卷、闪卡、笔记、思维导图、复习计划、批改、错题本、抽问、讲解，共用同一份带页码的课件文字。
- **跟着错题走的闭环** — 每次作答都被批改并记录。最薄弱的页决定下一份重练卷考什么，做对的错题自动从错题本里划掉。
- **会听你说话的考官** — 带追问的模拟口试。可以用语音回答，语音在本机转写，成绩单按准确、深度、表达三项打分。
- **学起来有意思** — 带血量、连击和战报的 Boss 战；只剩几小时用的临时抱佛脚模式；从温柔到毒舌的六种老师人设。
- **整门课，不只是一章** — 16 讲、1427 页的课，通过分讲并行摘要压成两页小抄。
- **什么都不用部署** — 一个说明文件夹加六个小脚本。不需要服务器，不需要向量数据库，不需要额外的 API key：模型就是你正在用的那个智能体。

## 🎬 产出一览

<table>
  <tr>
    <td width="33%" align="center"><img src="docs/img/tile_cheatsheet_zh.png" alt="小抄"><br><b>📄 小抄</b><br><sub>正好填满考试允许的页数</sub></td>
    <td width="33%" align="center"><img src="docs/img/tile_exam_zh.png" alt="模拟卷答案"><br><b>📝 模拟卷和答案</b><br><sub>每个答案标出该回看哪一页</sub></td>
    <td width="33%" align="center"><img src="docs/img/tile_map_zh.png" alt="思维导图"><br><b>🧠 思维导图</b><br><sub>整门课一张图，可打印</sub></td>
  </tr>
  <tr>
    <td width="33%" align="center"><img src="docs/img/tile_notes_zh.png" alt="讲义笔记"><br><b>📒 讲义笔记</b><br><sub>每讲一节，每条要点带出处</sub></td>
    <td width="33%" align="center"><img src="docs/img/tile_plan_zh.png" alt="复习计划"><br><b>📅 复习计划</b><br><sub>按天排好，可导入日历</sub></td>
    <td width="33%" align="center"><img src="docs/img/tile_mistakes_zh.png" alt="错题本"><br><b>✅ 错题本</b><br><sub>错在哪，该回看哪</sub></td>
  </tr>
</table>

## 🎮 好玩的模式

<div align="center">
<img src="docs/img/demo_battle_zh.gif" alt="在 MIT 6.006 第 3 讲上的一场 Boss 战：命中、答错掉一颗心、拒绝“直接算我答对”、最后的战报卡" width="780">
<br><sub>在 Claude Code 里用 MIT 6.006 第 3 讲打的一场 Boss 战。对话有删减，分数是脚本当时打印的原数。</sub>
</div>

<table>
  <tr>
    <td width="33%" align="center"><img src="docs/img/tile_battle_zh.png" alt="⚔️ Boss 战"><br><b>⚔️ Boss 战</b><br><sub>每一讲是一个 Boss，打完得到一张可分享的战报</sub></td>
    <td width="33%" align="center"><img src="docs/img/tile_panic_zh.png" alt="🚨 临时抱佛脚"><br><b>🚨 临时抱佛脚</b><br><sub>只剩几小时：背什么、看什么、放弃什么</sub></td>
    <td width="33%" align="center"><img src="docs/img/tile_dark_zh.png" alt="🎨 主题"><br><b>🎨 主题</b><br><sub>经典、柔和、深色三种</sub></td>
  </tr>
</table>

| 你说 | 会发生什么 |
|---|---|
| “第 3、5 讲打 Boss 战” | 每一讲是一个 100 血的 Boss，你有五颗心。答对造成伤害，连对三题后触发暴击，答错掉一颗心。分数由脚本记，打完得到 `battle_card.png` 战报。 |
| “第 5 讲来一场模拟口试，我用语音回答” | 会追问的考官，分考试和练习两种模式。见[模拟口试](#-模拟口试)。 |
| “还有 90 分钟就考试了” | 一页纸分四个区：**现在背下来**、**看一眼**、**最后自测**，以及**放弃**：明确告诉你哪些内容别再纠结。 |
| “毒舌一点”“严格一点”“温柔一点” | 六种老师人设：严师、毒舌学长、温柔助教、苏格拉底、热血教练、杠精同学。事实和页码出处不变。 |
| “换深色主题”“加点口诀” | 小抄可用 `--theme dark` 或 `pastel`；记不住的清单配上口诀。 |

## 🎤 模拟口试

<div align="center">
<img src="docs/img/oral_zh.png" alt="左：考官问比较排序的下界，追问，并拒绝给提示。右：按准确、深度、表达三项打分的成绩单" width="900">
<br><sub>在 Claude Code 里用 MIT 6.006 第 5 讲做的一场模拟口试。对话有删减，分数是脚本当时记下的原数。</sub>
</div>

说一句 **“第 5 讲来一场模拟口试，十分钟，我用语音回答”**，智能体就当考官：问一题，然后针对你回答里最薄弱的地方追问，比如“为什么成立”“去掉这个假设会怎样”。

**两种模式。** 开考时选一种，考试中途说“我要即时反馈”也可以切换。

| 模式 | 考试过程中 | 适合 |
|---|---|---|
| **考试模式** | 不给提示，不说对错，反馈全部留到最后一题之后 | 模拟真实口试 |
| **练习模式** | 每题答完立刻给分数、正确要点和要重读的页码；可以要一次提示，但会限制该题的深度分 | 边考边学 |

**三种语音回答方式。** 都不需要 API key，语音不出本机。

| 方式 | 需要安装 | 额外得到 |
|---|---|---|
| 应用自带的听写（麦克风按钮；macOS 按两下 Fn；Windows 按 Win+H） | 不用装 | |
| `oral.py listen`：录到你停顿三秒为止，然后在本机转写 | `pip install faster-whisper sounddevice` | 语速、口头禅、长停顿 |
| 手机录一段语音备忘录：`oral.py listen --file answer.m4a` | `pip install faster-whisper` | 语速、口头禅、长停顿 |

**成绩单。** `oral_report.md` 给出总评，按准确、深度、表达三项各打 0 到 4 分，附每题的考官评语、你的语速和口头禅数据，以及要重读的页码。分数由脚本记录，每道题也会进错题本。

在一段 11 秒的英文录音上，转写一字不差，在 CPU 上用时 4.8 秒。真实麦克风和中文语音还没有测过。

## 🚀 快速开始

### 让智能体自己装

在放课件的文件夹里打开你的编程智能体（Claude Code、Codex 等），粘贴：

```text
下载 https://github.com/EvenEureka/cram-anything，安装 skills/cram-anything 这个技能。
然后用这个文件夹里的课件给我做小抄。考试允许带一张 A4 纸，正反面。
```

<details>
<summary><b>手动安装</b></summary>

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

```text
/cram-anything  期中考第 1–5 讲，允许带一张 A4 纸，正反面。
```

其他支持 `SKILL.md` 技能的智能体：把 `skills/cram-anything` 复制到它的技能目录。

</details>

<details>
<summary><b>环境要求与字体</b></summary>

- 用脚本录音回答是可选功能，需要 `pip install faster-whisper sounddevice`，语音在本机转写。
- Python 3.9 以上和上面三个包。不需要安装 LaTeX：排版用 [Typst](https://typst.app)，随 `pip install` 装好，一页小抄编译不到一秒。
- 支持的输入：PDF、PPTX、Markdown、纯文本。
- 中文课件使用你机器上的字体（苹方、微软雅黑、思源等）。要用没有装进系统的字体，把 `CRAM_FONTS` 指向字体所在文件夹。

</details>

## 💬 十句话，十件事

| | 你说 | 你得到 |
|---|---|---|
| 📄 | “做小抄，允许带一张 A4 正反面” | `cheatsheet.pdf`，字号是能放下的最大值 |
| 📝 | “出一套模拟卷” | `exam.pdf` 和 `exam_answers.pdf`，按这门课的风格出的新题 |
| 🃏 | “做闪卡” | `cards.tsv`，直接导入 Anki |
| 📒 | “整理这几讲的笔记” | `notes.md` 和 `notes.pdf` |
| 🧠 | “画个思维导图” | `map.pdf` |
| 📅 | “15 号考试，每天两小时，周六不行” | `plan.md` 和可导入日历的 `plan.ics` |
| ✅ | “帮我批改” | 得分、每讲的正确率和 `mistakes.md` |
| 🎯 | “针对错题再练” | `weak.pdf`：每道错题换数字再考一次 |
| 💬 | “抽问我” | 在对话里一题一题问，答错的隔几题换个问法再来 |
| 🧑‍🏫 | “讲讲第 5 讲”“这道题不会” | 用课件的记号讲解；作业只给下一步提示，不直接给答案 |

## 🔍 工作原理

<div align="center">
<img src="docs/img/pipeline_zh.png" alt="课件、extract.py、智能体、build.py、产出，以及记录错题的 track.py" width="900">
</div>

阅读、写作和讲解交给智能体。给每页打标记、数页数、核对引用、记账，这些不该交给智能体的事由六个小脚本来做。

<details>
<summary><b>每一行都标出处</b></summary>

`extract.py` 把课件的每一页写在一个标记下面：`=== L3 p2 ===` 就是第 3 讲第 2 页。此后智能体写的每一条内容都必须带这样的标记。`build.py` 逐项报告：

- `CITATIONS` — 每个标记都指向真实存在的页。
- `COVERAGE` — 哪些讲次完全没被覆盖。
- `FIT` — 小抄正好用满允许的页数，字号在 5.5 到 9 pt 之间取最大。
- `ANSWERS` — 每道题都有答案和该回看的页。

每一项都显示 `OK` 之前，智能体会一直修改。

</details>

<details>
<summary><b>不用向量数据库</b></summary>

回答“这个在课件哪一页”时，智能体运行 `search.py`，在带页码的文字上做本地关键词排序。

在一门 1427 页的课上，用 20 个故意换了说法的问题测试，其中 8 个是中文问题对英文课件：

| 搜索用的词 | 答案页进前 5 | 讲次进前 5 |
|---|---|---|
| 学生的原话 | 13 / 20 | 19 / 20 |
| 智能体写的三种说法 | 17 / 20 | 20 / 20 |

三个没中的都落在答案页前后一到三页。[测试题和细节](examples/cs329z/retrieval_eval)

</details>

<details>
<summary><b>大课程怎么处理</b></summary>

超过约 150 页时，智能体先为每一讲写一份摘要，能启动子任务时并行进行：每份几百字的考点，每条带页码。各种产出从摘要写起，需要原文时再打开对应的页。[16 讲的课是怎么做的](examples/cs329z)

</details>

## 🪶 选 Cram-Anything，还是完整的辅导应用？

[DeepTutor](https://github.com/HKUDS/DeepTutor) 是一套完整的学习工作台：桌面和网页应用、知识库、记忆、笔记本。Cram-Anything 是装进你手边那个智能体的一个技能文件夹。

| | Cram-Anything | 完整的辅导应用 |
|---|---|---|
| 运行在 | 编程智能体的对话框里 | 自己的桌面或网页应用里 |
| 安装 | 复制一个文件夹 | 安装后配置模型服务商 |
| 模型 | 智能体自带的 | 你接入的服务商和 key |
| 怎么找页 | 本地关键词检索 | 建好索引的知识库 |
| 产出 | 你文件夹里的文件：PDF、Anki、日历 | 一个可以长期回来用的工作台 |
| 最适合 | 一门课、一场考试、这一周 | 多门学科、长期学习 |

## 📚 示例

| 课程 | 材料 | 内容 |
|---|---|---|
| [Happy-LLM](examples/happy-llm) | 4 章 Markdown，中文 | 全部产出，外加一份错题重练卷 |
| [MIT 6.006](examples/mit6006) | 5 份讲义 PDF，英文 | 小抄、模拟卷、闪卡、笔记、思维导图、计划、错题本 |
| [Stanford CS 329Z](examples/cs329z) | 16 讲，1427 页 slides | 整门课的做法，以及检索测试 |

示例里的批改记录是模拟的作答，用来展示错题本。

## 🗺️ 路线图

- [x] 小抄、模拟卷、闪卡
- [x] 笔记、思维导图、复习计划
- [x] 批改、错题本、错题重练
- [x] Boss 战、临时抱佛脚、老师人设、主题
- [x] 模拟口试，支持语音回答
- [ ] 真题模式：从往年试卷学习出题风格
- [ ] 小抄上放图：从 slides 里裁出来
- [ ] 一条命令安装

## 🤝 分享你的课程

为一门课件公开的课做了小抄？新建 `examples/<学校>-<课程>/`，附一份写明来源和许可的 README，然后提交 PR。

## 🙏 致谢

排版用 [Typst](https://typst.app)，PDF 处理用 [PyMuPDF](https://pymupdf.readthedocs.io)。示例材料来自 [MIT OpenCourseWare](https://ocw.mit.edu) 和 [Datawhale Happy-LLM](https://github.com/datawhalechina/happy-llm)，均为 CC BY-NC-SA 4.0。分讲并行和一句话安装的做法参考了 [AutoPku](https://github.com/WindGraham/AutoPku)。

## 📄 许可

代码：MIT。示例产出遵循其来源材料的许可。

<div align="center">

如果 Cram-Anything 帮你撑过了考试周，点个 ⭐ 能让下一位同学找到它。

</div>
