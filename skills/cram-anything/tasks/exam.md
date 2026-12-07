# Mock exam and answer key

Write `cram_out/exam.typ`. Match the real exam's format if the materials
include past papers or a syllabus; otherwise use roughly one third recall
(multiple choice), two thirds problems that apply a method.

```typst
#import "cram-exam.typ": *
#show: exam.with(title: "Mock Exam", course: "Course name", minutes: 60)

#section[Part A. Multiple choice]
#question(points: 3, src: "L2 p4", answer: [*C.* One sentence saying why.])[
  Question text?
  #choices[first][second][third][fourth]
]

#section[Part B. Problems]
#question(points: 8, src: ("L3 p4", "L3 p5"), space: 3cm, answer: [Full worked solution.])[
  Problem text.
]
```

- Every question needs `answer:` and `src:`. The source tells the student what
  to reread after getting it wrong.
- Change the numbers and the setting of lecture examples. A question copied
  from the slides tests memory of the slide.
- Wrong options in multiple choice are the mistakes students really make.
- Solve each problem yourself before writing its answer.
- For materials in Chinese pass `lang: "zh"`: the fixed labels (points,
  answer, review) switch to Chinese.

```bash
python SKILL/scripts/build.py exam cram_out/exam.typ
```

The Typst traps in `SKILL.md` apply here too. After the student sits the exam,
go to `tasks/grade.md`.
