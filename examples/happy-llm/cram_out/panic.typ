#import "cram-panic.typ": *
#show: panic.with(title: "Happy-LLM 第 1–4 章 · 考前一小时", minutes: 60, lang: "zh")

#must(minutes: 35)[
  - *注意力公式*：$"softmax"((Q K^T) / sqrt(d_k)) V$。除以 $sqrt(d_k)$ 是因为 $d_k$ 大时分数差异过大、梯度不稳定。#src("L2 p2")
  - *掩码自注意力*：上三角为 −inf、其余为 0 的矩阵加到分数上。两个作用：只看历史；训练可并行。#src("L2 p5")
  - *多头*：隐藏维度必须是头数的整数倍，head_dim = dim / n_heads。#src("L2 p6")
  - *Decoder 层三部分*：掩码自注意力 → 多头注意力（Q 来自上一层，K、V 来自 Encoder）→ FNN。#src("L2 p13")
  - *MLM*：选 15%，其中 80% 换 MASK、10% 随机替换、10% 不变。不变是为了和微调一致；随机替换是逼模型保留每个 token 的表征。#src("L3 p2")
  #mnemonic[“八一一”：八成遮、一成换、一成留。#src("L3 p2")]
  - *三个模型一句话*：RoBERTa 去掉 NSP、加数据；ALBERT 减参数（Embedding 分解 + 跨层共享）、NSP 改 SOP；T5 把一切变成 text-to-text。#src("L3 p3", "L3 p4", "L3 p6")
  - *Embedding 分解*：$V H$ 变 $V E + E H$。#warn[两项都要算。] #src("L3 p4")
  - *训练三阶段*：Pretrain 给知识（CLM）→ SFT 学会听指令（仍是 CLM，input 不计 loss）→ RLHF 对齐价值观。#src("L4 p6", "L4 p7", "L4 p8")
  - *PPO*：四个模型，只更新 Actor 和 Critic。#src("L4 p8")
  - *ZeRO*：1 分片 Adam 状态，2 加梯度，3 加参数；利用率 1 最高、3 最低。#src("L4 p6")
  #mnemonic[ZeRO 分片顺序“优、梯、参”：优化器、梯度、参数。#src("L4 p6")]
]

#skim(minutes: 15)[
  - Layer Norm 在单个样本上统计，Batch Norm 在 mini-batch 上统计。#src("L2 p10")
  - 论文配图是 Post-Norm，源码是 Pre-Norm；现在的 LLM 用 Pre-Norm。#src("L2 p16")
  - 位置编码的动机：不加位置，“我喜欢你”和“你喜欢我”一样。#src("L2 p15")
  - BERT base 12 层 / 768 / 110M；large 24 层 / 1024 / 340M。#src("L3 p2")
  - GPT-1 / 2 / 3 参数量：0.12B / 1.5B / 175B。#src("L3 p8")
  - CLM 与下游生成任务形式一致，MLM 不一致。#src("L3 p8")
  - LLM 四种能力：涌现、上下文学习、指令遵循、逐步推理。#src("L4 p3")
  - 幻觉只能减弱，不能根除。#src("L4 p4")
  - Scaling Law：token 数约为参数量的 1.7 倍。#src("L4 p6")
  - VSM 稀疏、N-gram 忽略长距离、Word2Vec 只看局部、ELMo 解决一词多义。#src("L1 p15", "L1 p16", "L1 p17", "L1 p18")
  - DPO：不需要奖励模型和强化学习。#src("L4 p8")
]

#skip[
  - 正余弦位置编码的推导和性质证明。#src("L2 p15")
  - 各模型的训练数据量、硬件和训练天数。#src("L3 p2", "L3 p3", "L3 p8", "L3 p9")
  - LLaMA 和 GLM 各代的版本细节。#src("L3 p9", "L3 p10")
  - NLP 各任务的定义：靠常识能答。#src("L1 p5")
  - 代码实现细节。#src("L2 p3")
]

#check(minutes: 10)[
  盖住箭头右边，先自己答。
  - 注意力分数除以什么？为什么？ → $sqrt(d_k)$；$d_k$ 大时梯度不稳定。#src("L2 p2")
  - 掩码矩阵哪里是 −inf？ → 上三角，不含对角线。#src("L2 p5")
  - 隐藏维度 512 能用 6 个头吗？ → 不能，512 / 6 不是整数。#src("L2 p6")
  - 2000 个 token 做 MLM，换成 MASK 的有几个？ → 2000 × 15% × 80% = 240。#src("L3 p2")
  - SOP 的负例怎么来？ → 同两句颠倒顺序。#src("L3 p4")
  - ALBERT 为什么没取代 BERT？ → 参数少了，计算量没少，更慢。#src("L3 p4")
  - V = 30K、E = 128、H = 1024，分解后多少参数？ → 30K × 128 + 128 × 1024 ≈ 3.97M。#src("L3 p4")
  - SFT 里哪部分不计 loss？ → input。#src("L4 p7")
  - 多轮对话样本哪种构造最合理？ → 一次预测每一轮的回复。#src("L4 p7")
  - PPO 不更新哪两个模型？为什么？ → Ref 和 Reward；防止偏离原模型。#src("L4 p8")
  - ZeRO 哪一级 GPU 利用率最低？ → ZeRO-3，分片最多、通信最多。#src("L4 p6")
  - 7B 模型按 1.7 倍要多少 token？ → 11.9B。#src("L4 p6")
]
