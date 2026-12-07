#import "cram-exam.typ": *
#show: exam.with(title: "错题重练", course: "Happy-LLM 第 1–4 章 · 针对 5 道未掌握的题", minutes: 25, paper: "a4", lang: "zh")

#question(points: 5, src: "L3 p4", space: 2cm, answer: [
  $V E + E H = 30000 times 256 + 256 times 1024 = 7.68"M" + 0.26"M" approx 7.94"M"$。 \
  两项都要算：$V E$ 是词表到低维向量的查找表，$E H$ 是把低维向量升到隐藏维度的线性矩阵。上次漏掉的是后一项。
])[
  词表 V = 30000，隐藏维度 H = 1024，Embedding 分解维度取 E = 256。分解后 Embedding 部分的参数量是多少？两项各对应什么？
]

#question(points: 5, src: "L4 p6", space: 2cm, answer: [
  要分片的是模型参数，对应 ZeRO-3。 \
  顺序是逐级叠加：ZeRO-1 分片 Adam 状态，ZeRO-2 再加梯度，ZeRO-3 再加模型参数。分得越多通信越多，所以 ZeRO-3 的 GPU 利用率最低。
])[
  训练时希望连模型参数本身也分片到各张卡上，应该用 ZeRO 的哪一级？这一级的 GPU 利用率在三级中排第几？
]

#question(points: 5, src: "L3 p2", space: 2cm, answer: [
  (a) 保持不变的那 10%。微调时输入里没有 MASK，这部分让模型在预训练时也见到未被遮蔽的输入。 \
  (b) 随机替换的那 10%。模型不知道哪个 token 被换过，只能为每个 token 都保留上下文表征。
])[
  BERT 的 MLM 对选中的 token 有三种处理。(a) 哪一种是为了消除预训练与微调的不一致？(b) 哪一种是为了迫使模型保留每个 token 的上下文表征？
]

#question(points: 5, src: "L2 p5", space: 2cm, answer: [
  不需要。掩码让第 i 个位置只能看到前 i 个 token，所以一次前向就能同时得到全部 5 个位置的预测，训练可以并行。 \
  这是掩码自注意力除“只用历史信息”之外的第二个好处。
])[
  用掩码自注意力训练一个长度为 5 的序列，需要像 RNN 那样做 5 次串行的前向计算吗？为什么？
]

#question(points: 5, src: "L4 p8", space: 2cm, answer: [
  更新：Actor、Critic。不更新：Ref、Reward。 \
  Ref 和 Reward 保持原参数，用来限制模型的更新不要偏离原模型太远，以免丢掉 Pretrain 和 SFT 赋予的能力。
])[
  PPO 的四个模型里，哪两个参与参数更新，哪两个不更新？不更新的两个起什么作用？
]
