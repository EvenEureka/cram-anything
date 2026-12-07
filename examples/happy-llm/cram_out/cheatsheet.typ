#import "cram.typ": *
#show: cheatsheet.with(title: "Happy-LLM 第 1–4 章 · 期中小抄", cols: 4, paper: "a4", lang: "zh")

#topic[NLP 任务][
  - #term[NLP]：让计算机理解、解释、生成人类语言。难点：歧义、抽象概念、隐喻、讽刺。#src("L1 p2")
  - 发展：规则 → 统计 → 机器学习/深度学习。1950 图灵测试；2013 Word2Vec；2018 BERT。#src("L1 p3", "L1 p4")
  - #term[中文分词 CWS]：中文无空格，是首要步骤。#warn[分错会连带影响词性标注、实体识别、句法分析。] #src("L1 p5")
  - #term[子词切分]：解决罕见词、未见词。方法：BPE、WordPiece、Unigram、SentencePiece。例：unhappiness → un | happi | ness。#src("L1 p6")
  - #term[词性标注]：给每个词分配词性。模型：HMM、CRF、RNN、LSTM。#src("L1 p7")
  - #term[文本分类]：归入预定义类别（情感、垃圾邮件、新闻）。#src("L1 p8")
  - #term[实体识别 NER]：找出人名、地点、组织、日期、时间并分类。#src("L1 p9")
  - #term[关系抽取]：输出三元组（比尔·盖茨，创始人，微软公司）。#src("L1 p10")
  - #term[文本摘要]：抽取式选原文句子，准确但可能不流畅；生成式改写出新内容，更难，常用带注意力的 Seq2Seq。#src("L1 p11")
  - #term[机器翻译]：源语言 → 目标语言，Seq2Seq、Transformer。#src("L1 p12")
  - #term[自动问答]三类：检索式、知识库、社区问答。#src("L1 p13")
]

#topic[文本表示的演进][
  #table(columns: (auto, 1fr, 1fr), inset: 2pt, stroke: 0.3pt,
    [*方法*], [*做法*], [*缺陷*],
    [VSM], [维度 = 特征项，元素 = 权重（TF、TF-IDF），可用 SVD 优化], [稀疏、维数灾难、独立性假设丢掉词序和上下文],
    [N-gram], [马尔可夫假设：词概率只依赖前 N−1 个词；条件概率连乘得句子概率], [N 大时数据稀疏、参数剧增；忽略长距离依赖],
    [Word2Vec], [几百维稠密向量，语义近则距离近], [只用局部上下文],
    [ELMo], [双向 LSTM，首次引入预训练；静态 → 动态词向量，解决一词多义], [复杂度高、训练慢、耗资源],
  )
  #src("L1 p15", "L1 p16", "L1 p17", "L1 p18")
  - #example[VSM 稀疏率：词表 16384，一句 5 个词 → 约 99.97% 的元素为 0。#src("L1 p15")]
  - N = 1 / 2 / 3 分别叫 unigram / bigram / trigram。#src("L1 p16")
  - #term[CBOW]：上下文预测目标词，适合小数据集。#term[Skip-Gram]：目标词预测上下文，大语料更好。#src("L1 p17")
  - ELMo 两阶段：先预训练语言模型，再提取词向量补充下游任务。#src("L1 p18")
]

#topic[注意力机制][
  - RNN/LSTM 两大缺陷：依序计算，无法 GPU 并行；难以捕捉远距离关系。#src("L2 p1")
  - 三个变量：Query、Key、Value。用 Q 和 K 算权重，对 V 加权求和。#src("L2 p1")
  - $ "Attention"(Q, K, V) = "softmax"((Q K^T) / sqrt(d_k)) V $ #src("L2 p2")
  - 点积度量相似度，softmax 归一成和为 1 的分数。#warn[除以 $sqrt(d_k)$：$d_k$ 大时分数差异过大，梯度不稳定。] #src("L2 p2")
  - #term[自注意力]：Q、K、V 来自同一输入，分别乘 $W_q$、$W_k$、$W_v$；拟合每个 token 与其他所有 token 的关系。用于 Encoder。#src("L2 p4")
  - #term[掩码自注意力]：遮住未来 token，只用历史信息预测；让训练可以并行。#src("L2 p5")
  - #example[Mask：形状 (1, seq_len, seq_len) 的上三角矩阵，上三角为 −inf，其余为 0。加到分数上，softmax 后 −inf 变 0。#src("L2 p5")]
  - #term[多头注意力]：一次注意力只拟合一种关系，多头各拟合一种，拼接后过线性层：$"Concat"("head"_1, ..., "head"_h) W^O$。#src("L2 p6")
  - #warn[隐藏维度必须是头数的整数倍]，head_dim = dim / n_heads。#src("L2 p6")
]

#topic[Transformer 组件][
  - Seq2Seq：输入长 n、输出长 m，可不等长。文本分类 m = 1，词性标注 m = n。#src("L2 p8")
  - Encoder、Decoder 各 6 层；Encoder 顶层输出送进每一层 Decoder。#src("L2 p8")
  - #term[FNN]：两个线性层夹一个 ReLU，加 Dropout。#warn[Dropout 只在训练时开启。] #src("L2 p9")
  - #term[Layer Norm] 对 #term[Batch Norm]：公式相同，统计维度不同。BN 在 mini-batch 上统计，LN 在单个样本上统计。#src("L2 p10")
  - BN 的问题：小 batch 统计量不准；RNN 中各句分布不同；测试句更长时没有统计量；每步都要存统计量。#src("L2 p10")
  - #term[残差连接]：避免模型退化，底层信息直达高层。
    $x = x + "MHSA"("LN"(x))$，$"out" = x + "FNN"("LN"(x))$ #src("L2 p11")
  - #term[Encoder 层] = 多头自注意力 + FNN；Encoder 末尾再加一层 LayerNorm。#src("L2 p12")
  - #term[Decoder 层] = 掩码自注意力 + 多头注意力（Q 来自上一层，K、V 来自 Encoder 输出）+ FNN。#src("L2 p13")
  - #term[Embedding]：(vocab_size, embedding_dim) 的可训练查找表；输入 token 的 index，输出 (batch, seq_len, dim)。#src("L2 p14")
]

#topic[位置编码与完整模型][
  - 动机：注意力里各位置平等，“我喜欢你”和“你喜欢我”算出来一样。#src("L2 p15")
  - $ "PE"("pos", 2i) = sin("pos" \/ 10000^(2i \/ d_"model")) $
    $ "PE"("pos", 2i+1) = cos("pos" \/ 10000^(2i \/ d_"model")) $
    加到词向量上。#src("L2 p15")
  - 好处：能处理比训练集更长的句子；PE(pos + k) 可由 PE(pos) 线性表示，便于学相对位置。#src("L2 p15")
  - 完整结构：Embedding + 位置编码 → N 个 Encoder → N 个 Decoder（N = 6）→ 线性层 → Softmax。#src("L2 p16")
  - #warn[原论文配图是 Post-Norm，源码实际是 Pre-Norm。] 现在的 LLM 一般用 Pre-Norm，loss 更稳定。#src("L2 p16")
  - 初始化：正态分布，均值 0，标准差 0.02。损失：交叉熵。推理时只取最后一个位置的 logits。#src("L2 p16")
  - 后续路线：BERT 只用 Encoder，GPT 只用 Decoder。#src("L2 p7")
]

#topic[BERT（Encoder-only）][
  - 堆叠 Transformer Encoder，顶层加 prediction heads，面向 NLU。#src("L3 p2")
  - base：12 层 / 768 / 110M。large：24 层 / 1024 / 340M。#src("L3 p2")
  - WordPiece 分词；激活 GELU；最大上下文 512；句首 `<CLS>` 代表整句。#src("L3 p2")
  - #term[MLM]：选 15% 的 token，其中 80% 换成 MASK，10% 随机替换，10% 不变。#src("L3 p2")
  - #warn[10% 不变：消除预训练与微调不一致。10% 随机替换：迫使模型保留每个 token 的上下文表征。] #src("L3 p2")
  - #term[NSP]：判断两句是否连续，服务句级任务（问答匹配、自然语言推理）。#src("L3 p2")
  - 数据：BooksCorpus 800M + 维基 2500M，共 13GB、约 3.3B token。批大小 256，1M 步（40 epoch）。base 16 块 TPU、large 64 块，各 4 天。#src("L3 p2")
]

#topic[RoBERTa 与 ALBERT][
  #table(columns: (auto, 1fr, 1fr), inset: 2pt, stroke: 0.3pt,
    [], [*RoBERTa*], [*ALBERT*],
    [目标], [架构同 BERT-large，只改训练], [减参数，保能力],
    [NSP], [直接去掉，只用 MLM], [改成 SOP],
    [其他], [动态遮蔽；数据 160GB；批 8K；500K 步；全用 512 长度；BPE 词表 50K], [Embedding 分解；跨层参数共享],
  )
  #src("L3 p3", "L3 p4")
  - BERT 是静态遮蔽：数据只做四次随机 Mask。动态遮蔽只略优，但更高效。#src("L3 p3")
  - #term[Embedding 分解]：参数从 $V H$ 变为 $V E + E H$，E = 128。#src("L3 p4")
  - #example[V = 30K，H = 1024 → Embedding 约 30M；H 升到 2048 → 61M。分解后只随 E 增长。#src("L3 p4")]
  - #term[跨层共享]：只初始化一个 Encoder 层，前向时仍算 24 次。#src("L3 p4")
  - #warn[ALBERT 参数少但计算量没降，训练和推理都比 BERT 慢，所以没有取代 BERT。] #src("L3 p4")
  - #term[SOP]：正例是连续两句，负例是同两句颠倒顺序。NSP 的负例取自不同文档，太简单。效果：MLM + SOP > 仅 MLM > MLM + NSP。#src("L3 p4")
  - ALBERT-xlarge：24 层 / 2048，仅 59M，效果优于 BERT-large。#src("L3 p4")
]

#topic[T5（Encoder-Decoder）][
  - 所有任务统一成 text-to-text，靠任务前缀区分，如 `translate English to French:`。#src("L3 p6")
  - 用 RMSNorm 替代 LayerNorm，只有一个可学参数 γ。#src("L3 p6")
  - Decoder 比 Encoder 多一层 Encoder-Decoder Attention。#src("L3 p6")
  - 预训练：BERT 式 MLM，遮蔽 15%；数据集 C4，750GB。#src("L3 p6")
]

#topic[GPT、LLaMA、GLM（Decoder-only）][
  - GPT 预训练任务 #term[CLM]：根据上文预测下一个 token。#src("L3 p8")
  - #warn[CLM 与下游生成任务形式一致；MLM 与下游不一致。BERT 看双向，GPT 只看上文。] #src("L3 p8")
  - GPT 层：只留一个掩码自注意力；Pre-Norm；MLP 用两个一维卷积。#src("L3 p8")
  #table(columns: (auto, auto, auto, auto, 1fr), inset: 2pt, stroke: 0.3pt,
    [], [*层*], [*维度*], [*参数*], [*数据 / 要点*],
    [GPT-1], [12], [768], [0.12B], [5GB；预训练 + 微调],
    [GPT-2], [48], [1600], [1.5B], [40GB；zero-shot],
    [GPT-3], [96], [12288], [175B], [570GB；few-shot，稀疏注意力],
  )
  #src("L3 p8")
  - GPT-3 的 few-shot（上下文学习）：prompt 里给 3–5 个示例。训练用 1024 张 A100 约 1 个月。#src("L3 p8")
  - LLaMA-1：7B / 13B / 30B / 65B，超过 1T token。LLaMA-2：上下文 2048 → 4096，引入 GQA，2T token。LLaMA-3：8B / 70B，上下文 8K，词表 128K，超过 15T token。#src("L3 p9")
  - GLM 与 GPT 的三处不同：Post-Norm、单线性层输出、ReLU 换 GeLU。预训练是自回归空白填充：遮蔽连续一段 token，结合 MLM 和 CLM。#src("L3 p10")
  - #warn[只有第一代 ChatGLM 用 GLM 任务]，ChatGLM2 起回到 CLM，上下文 2K → 32K。#src("L3 p10")
]

#topic[LLM 的定义、能力、特点][
  - #term[LLM]：参数更多、语料更大的语言模型。通常数百亿参数以上、数 T token。广义范围 1.5B（Qwen）到 314B（Grok）。GPT-3 是开端。#src("L4 p2")
  - #term[涌现能力]：同架构同任务，小模型不明显、大模型突出。区分 LLM 与 PLM 最显著的特征。#src("L4 p3")
  - #term[上下文学习]：给指令或 1–5 个示例即可做任务，不更新参数。范式从预训练-微调转向 Prompt Engineering。#src("L4 p3")
  - #term[指令遵循]：指令微调后能执行没见过的指令。#src("L4 p3")
  - #term[逐步推理]：思维链 CoT 利用中间步骤。#src("L4 p3")
  - 特点：多语言（英文强于中文）；长文本（BERT、T5 为 512，LLM 为 4k / 8k / 32k）；多模态（加 Adapter 层和图像编码器，再做图文 SFT）。#src("L4 p4")
  - #warn[幻觉是固有缺陷：Prompt 限制和 RAG 只能减弱，不能根除。] #src("L4 p4")
]

#topic[训练三阶段][
  #table(columns: (auto, 1fr, 1fr, 1fr), inset: 2pt, stroke: 0.3pt,
    [], [*Pretrain*], [*SFT*], [*RLHF*],
    [数据], [海量无监督文本], [指令 / 输入 / 输出], [chosen / rejected 排序对],
    [目标], [CLM，获得知识], [CLM，激发能力、遵循指令], [对齐价值观：安全、有用、无害],
  )
  #src("L4 p6", "L4 p7", "L4 p8")
  - #term[Scaling Law] $C tilde 6 N D$：token 数应为参数量的 1.7 倍（175B 参数 → 300B token）。LLaMA 主张 20 倍。#src("L4 p6")
  - 算力：百亿级模型要 1024 张 A100 训一个多月；十亿级 256 张 A100 两三天。#src("L4 p6")
  - #term[数据并行]：模型单卡放得下，各卡跑不同批次，梯度汇总。#term[模型并行]：单卡放不下，按层拆分。#src("L4 p6")
  - #term[ZeRO]：ZeRO-1 分片 Adam 状态，ZeRO-2 再分片梯度，ZeRO-3 再分片参数。#warn[分得越多通信越多，GPU 利用率 ZeRO-1 最高、ZeRO-3 最低。] #src("L4 p6")
  - #example[1M 参数、混合精度：共占 16M，其中 Adam 状态 12M。#src("L4 p6")]
  - 数据质量比体量重要：SlimPajama-627B 优于 RedPajama-1T。处理三步：文档准备、语料过滤、去重。#src("L4 p6")
  - SFT 数据量：单任务 500–1000 条；通用需数 B token。input 部分不计 loss。#src("L4 p7")
  - 多轮对话能力全部来自 SFT。三种构造：只拟合最后一轮（丢信息）；N 轮拆成 N 个样本（重复计算）；一次预测每轮回复（最合理）。#src("L4 p7")
  - #term[RM]：LLM 加分类层，输出标量奖励。#warn[标注用排序而不是打分：标注者的价值观有差异。] #src("L4 p8")
  - #term[PPO] 四个模型：actor、ref 由 SFT 模型初始化；critic、reward 由 RM 初始化。只更新 actor 和 critic。7B 模型约需 240G 显存。#src("L4 p8")
  - #term[DPO]：转成监督学习，不需要 RM 和强化学习，只要两个 LLM。#src("L4 p8")
]
