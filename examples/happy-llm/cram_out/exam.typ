#import "cram-exam.typ": *
#show: exam.with(title: "模拟卷", course: "Happy-LLM 第 1–4 章", minutes: 60, paper: "a4", lang: "zh")

#section[一、单项选择（每题 3 分）]

#question(points: 3, src: "L2 p10", answer: [*B。* 两者公式相同，区别只在统计维度：BN 跨样本统计，LN 在单个样本内统计。])[
  Layer Norm 与 Batch Norm 的区别是：
  #choices[Layer Norm 没有可学习参数][Layer Norm 在单个样本上计算统计量，Batch Norm 在 mini-batch 上计算][Layer Norm 只能用在 Decoder][Layer Norm 的计算公式与 Batch Norm 不同]
]

#question(points: 3, src: "L3 p4", answer: [*C。* SOP 的负例是把同一对连续句子颠倒顺序。A 是 NSP 的负例构造方式，被认为过于简单。])[
  ALBERT 的 SOP 任务中，负例是怎样构造的？
  #choices[从另一篇文档随机抽一句接在后面][把第二句中 15% 的 token 遮蔽][把两个连续句子的顺序颠倒][把第二句翻译成另一种语言]
]

#question(points: 3, src: "L2 p16", answer: [*A。* 原论文配图画的是 Post-Norm，但发布的源码实际是 Pre-Norm；现在的 LLM 一般采用 Pre-Norm，loss 更稳定。])[
  关于 Transformer 中 LayerNorm 的位置，下列说法正确的是：
  #choices[论文配图是 Post-Norm，源码是 Pre-Norm][论文配图和源码都是 Pre-Norm][现在的 LLM 一般采用 Post-Norm][Pre-Norm 会让 loss 更不稳定]
]

#question(points: 3, src: "L4 p4", answer: [*D。* 幻觉是 LLM 的固有缺陷，Prompt 限制和 RAG 只能减弱，不能根除。])[
  关于 LLM 的幻觉，下列说法正确的是：
  #choices[RAG 可以彻底消除幻觉][幻觉只出现在中文任务中][在 Prompt 中加限制即可根除幻觉][幻觉是固有缺陷，现有方法只能减弱]
]

#question(points: 3, src: "L3 p8", answer: [*B。* CLM 根据上文预测下一个 token，与下游生成任务的形式一致；MLM 的预训练形式与下游任务不一致。])[
  与 MLM 相比，CLM 作为预训练任务的特点是：
  #choices[能同时看到上文和下文][与下游生成任务的形式一致][需要额外的 NSP 任务配合][只能用于 Encoder-only 模型]
]

#section[二、计算与简答]

#question(points: 8, src: "L1 p15", space: 2.5cm, answer: [
  非零元素 8 个，零元素 50000 − 8 = 49992 个。稀疏率 = 49992 / 50000 = 99.984%。
  这说明向量空间模型的数据稀疏和维数灾难问题：向量维度等于词表大小，绝大多数位置为 0。另外它假设各特征项相互独立，丢掉了词序和上下文。
])[
  词表大小为 50000。用向量空间模型把一句由 8 个不同的词组成的话表示成一个向量。这个向量的稀疏率是多少？它反映了向量空间模型的什么缺陷？再写出一个与稀疏无关的缺陷。
]

#question(points: 10, src: "L2 p5", space: 3.5cm, answer: [
  $ mat(0, -oo, -oo; 0, 0, -oo; 0, 0, 0) $
  上三角（不含对角线）为 −inf，其余为 0。把它加到注意力分数上再做 softmax，−inf 的位置权重变为 0，所以第 i 个 token 只能注意到第 1 到 i 个 token。
  作用：模型只能用历史信息预测下一个 token；并且一个序列的所有位置可以在一次前向中并行训练，不必逐步串行。
])[
  序列长度为 3。写出掩码自注意力使用的 3 × 3 掩码矩阵，说明它怎样作用到注意力分数上，以及它带来的两个好处。
]

#question(points: 8, src: "L2 p6", space: 2.5cm, answer: [
  (a) head_dim = 1024 / 16 = 64。
  (b) 不行。隐藏维度必须是头数的整数倍，512 / 6 不是整数。
  (c) 一次注意力计算只能拟合一种相关关系，多个头分别拟合不同的关系，拼接后经线性层输出。
])[
  (a) 隐藏维度 1024、16 个注意力头，每个头的维度是多少？
  (b) 隐藏维度 512 能否使用 6 个头？为什么？
  (c) 为什么要用多个头，而不是一个头？
]

#question(points: 10, src: "L3 p2", space: 3cm, answer: [
  选中 2000 × 15% = 300 个 token。其中换成 MASK 的 300 × 80% = 240 个，随机替换 30 个，保持不变 30 个。
  保持不变：微调时输入里没有 MASK，这部分用来消除预训练与微调的不一致。
  随机替换：模型不知道哪个 token 被换过，被迫为每个 token 都保留上下文表征。
])[
  用 BERT 的 MLM 策略处理一段 2000 个 token 的文本。被选中的 token 有多少个？其中换成 MASK、随机替换、保持不变的各有多少个？后两种处理各自的目的是什么？
]

#question(points: 10, src: "L3 p4", space: 3cm, answer: [
  分解前：$V H = 50000 times 2048 = 102.4"M"$。
  分解后：$V E + E H = 50000 times 128 + 128 times 2048 = 6.4"M" + 0.26"M" approx 6.66"M"$。
  代价不在这一步：ALBERT 的跨层参数共享只初始化一个 Encoder 层，但前向时仍要逐层计算，计算量没有下降，训练和推理都比 BERT 慢。
])[
  词表大小 V = 50000，隐藏维度 H = 2048。按 ALBERT 的 Embedding 分解（E = 128），分解前后 Embedding 部分的参数量各是多少？ALBERT 参数量很小，为什么没有取代 BERT？
]

#question(points: 8, src: "L4 p6", space: 2.5cm, answer: [
  按 1.7 倍：7B × 1.7 = 11.9B token。按 LLaMA 的 20 倍：7B × 20 = 140B token。
  数据质量比体量更重要：经过过滤和去重的 SlimPajama-627B 训练效果优于 RedPajama-1T。
])[
  根据 Scaling Law 得出的经验比例，预训练一个 7B 参数的模型需要多少 token？按 LLaMA 提出的比例又是多少？举一个例子说明“数据越多越好”并不成立。
]

#question(points: 10, src: "L4 p6", space: 3cm, answer: [
  1M 参数在混合精度下占 16M，其中 Adam 状态 12M。按同样比例，2M 参数占 32M，其中 Adam 状态 24M。
  ZeRO-1 只分片 Adam 状态；ZeRO-2 再分片梯度；ZeRO-3 再分片模型参数。
  分片越多，卡间通信越多，GPU 利用率越低：ZeRO-1 最高，ZeRO-3 最低。
])[
  一个 2M 参数的模型做混合精度训练，模型状态大约占多少存储，其中 Adam 状态占多少？ZeRO-1、ZeRO-2、ZeRO-3 分别对什么做分片？三者的 GPU 利用率如何排序？
]

#question(points: 9, src: "L4 p7", space: 3cm, answer: [
  (1) 只拟合最后一轮回复：前面几轮的回复没有被学习，丢失信息。
  (2) 把 N 轮对话拆成 N 个样本：前面的轮次被重复计算。
  (3) 一次输入整段对话，对每一轮的回复都计算 loss：最合理，CLM 的单向注意力保证每轮回复只看到它之前的内容。
])[
  LLM 的多轮对话能力来自 SFT。写出构造多轮对话训练样本的三种方式，并说明前两种各有什么问题。
]

#question(points: 9, src: "L4 p8", space: 3cm, answer: [
  四个模型：Actor、Ref 由 SFT 后的 LLM 初始化；Critic、Reward 由奖励模型 RM 初始化。
  训练中只更新 Actor 和 Critic。Ref 和 Reward 保持不变，用来限制更新后的模型不要偏离原模型太远。
  DPO 把 RLHF 转成监督学习，不需要训练 RM，也不需要强化学习，只用两个 LLM。
])[
  PPO 训练要同时加载哪四个模型？它们各由什么初始化？哪些参与参数更新？DPO 相比 PPO 省掉了什么？
]
