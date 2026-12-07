#import "cram-notes.typ": *
#show: notes.with(title: "Happy-LLM 第 1–4 章 · 讲义笔记", lang: "zh")


= 第一章 NLP 基础概念

- NLP：让计算机理解、解释、生成人类语言；难点为歧义、抽象概念、隐喻、讽刺。#src("L1 p2");
- 发展：规则→统计→机器学习/深度学习；1950图灵测试；1980年代统计模型取代手写规则。#src("L1 p3");
- 1970s后分符号主义（形式语言、生成语法）与统计方法两阵营。#src("L1 p4");
- 2013 Word2Vec开创词向量；2018 BERT引领预训练模型。#src("L1 p4");
- 中文分词CWS：中文无空格，是首要步骤；分错影响词性标注、实体识别、句法分析。#src("L1 p5");
- 子词切分：解决罕见词/未见词稀疏；方法BPE、WordPiece、Unigram、SentencePiece；unhappiness→un|happi|ness。#src("L1 p6");
- 词性标注：为每词分配词性标签；模型HMM、CRF、RNN、LSTM。#src("L1 p7");
- 文本分类：文本归入预定义类别（情感分析、垃圾邮件、新闻分类）。#src("L1 p8");
- 实体识别NER：识别人名、地点、组织、日期、时间并分类。#src("L1 p9");
- 关系抽取：识别实体间关系，输出三元组（比尔·盖茨，创始人，微软公司）。#src("L1 p10");
- 摘要：抽取式选原文句子，准确但可能不流畅；生成式改写生成新内容，更难，常用基于注意力的Seq2Seq。#src("L1 p11");
- 机器翻译MT：源语言→目标语言，模型有Seq2Seq、Transformer。#src("L1 p12");
- 自动问答三类：检索式、知识库、社区问答。#src("L1 p13");
- 文本表示：把文本数字化为向量/矩阵，须保留语义并兼顾计算与存储效率。#src("L1 p14");
- VSM：Salton提出；维度为特征项，元素为权重（TF、TF-IDF）；可用SVD优化。#src("L1 p15");
- VSM缺陷：数据稀疏、维数灾难、独立性假设忽略词序与上下文；例：词表16384、5词句稀疏率约99.97%。#src("L1 p15");
- N-gram：基于马尔可夫假设，词概率仅依赖前N-1个词；N=1/2/3为unigram/bigram/trigram；条件概率链式相乘得句子概率。#src("L1 p16");
- N-gram缺点：N大时数据稀疏、参数剧增、泛化下降；忽略长距离依赖。#src("L1 p16");
- Word2Vec：Mikolov 2013，低维（几百维）稠密词向量，语义近则距离近。#src("L1 p17");
- CBOW：上下文预测目标词，适合小数据集；Skip-Gram：目标词预测上下文，大语料更好。#src("L1 p17");
- Word2Vec局限：只用局部上下文，无法捕捉长距离依赖。#src("L1 p17");
- ELMo：首次引入预训练思想，双向LSTM，静态→动态词向量，解决一词多义；两阶段：预训练语言模型，再提取词向量补充下游任务。#src("L1 p18");
- ELMo缺点：复杂度高、训练时间长、计算资源消耗大。#src("L1 p18");

= 第二章 Transformer 架构

- RNN/LSTM两大缺陷：依序计算限制GPU并行，计算时间成本高；难以捕捉长序列中远距离的相关关系，LSTM门机制仅部分优化 #src("L2 p1");
- 注意力三个核心变量：Query查询值、Key键值、Value真值；用Query与Key算权重，再对Value加权求和 #src("L2 p1");
- Key与Query相关性越高，权重越大；用点积度量相似度，再经softmax转成和为1的注意力分数 #src("L2 p2");
- 核心公式 softmax(QK^T/sqrt(d\_k))V；d\_k较大时softmax容易受影响、差异过大、梯度不稳定，故除以sqrt(d\_k) #src("L2 p2");
- 自注意力：Q、K、V由同一输入分别乘Wq、Wk、Wv得到，拟合每个token对其他所有token的关系，用于Encoder #src("L2 p4");
- 经典注意力中，Decoder的Q来自Decoder输入，K、V来自Encoder输出 #src("L2 p4");
- 掩码自注意力：遮蔽未来token，让模型只能用历史信息预测；使训练并行，避免逐步串行 #src("L2 p5");
- Mask是与序列等长的上三角矩阵，上三角为-inf，其余为0，维度(1,seq\_len,seq\_len)；与分数相加再softmax，-inf变为0 #src("L2 p5");
- 多头注意力：一次计算只拟合一种关系，多头各拟合不同关系，拼接后经线性层输出；Concat(head\_1..head\_h)W^O #src("L2 p6");
- 实现用三个组合矩阵代替n组参数矩阵；隐藏维度必须是头数整数倍，head\_dim=dim/n\_heads #src("L2 p6");
- Transformer的Encoder和Decoder各由6个Layer组成；Encoder最顶层输出送给每一层Decoder Layer #src("L2 p8");
- 后续模型改进Encoder-Decoder：BERT只用Encoder，GPT只用Decoder #src("L2 p7");
- Seq2Seq输入长n、输出长m且可不等长；文本分类m=1，词性标注m=n #src("L2 p8");
- 前馈神经网络：两个线性层中间加ReLU，另加Dropout防过拟合；Dropout只在训练时开启，推理关闭 #src("L2 p9");
- Layer Norm与Batch Norm公式相同，只是统计维度不同：BN在mini-batch上统计，LN在单个样本上统计 #src("L2 p10");
- Batch Norm缺陷：小batch统计量不准；RNN不同句子分布不同；测试句更长时缺少统计量；每步都要保存统计量，耗时 #src("L2 p10");
- 归一化动机：下层参数更新使上层输入分布变化，而需要预测的条件分布不变，造成误差 #src("L2 p10");
- 残差连接避免模型退化，让底层信息直达高层，高层专注残差学习；x=x+MHSA(LN(x))，output=x+FNN(LN(x)) #src("L2 p11");
- Encoder Layer由一个多头自注意力加一个FNN组成，Encoder末尾再加一层LayerNorm #src("L2 p12");
- Decoder Layer含三部分：掩码自注意力、多头注意力（Q来自前一层输出，K、V来自Encoder输出）、FNN #src("L2 p13");
- Embedding是(vocab\_size,embedding\_dim)的可训练查找表，输入为token的index，输出(batch\_size,seq\_len,embedding\_dim) #src("L2 p14");
- 位置编码动机：注意力中各位置平等，“我喜欢你”与“你喜欢我”看起来完全相同 #src("L2 p15");
- 正余弦位置编码：PE(pos,2i)=sin(pos/10000^(2i/d\_model))，PE(pos,2i+1)=cos(同)，加到词向量上 #src("L2 p15");
- 好处：能处理比训练集更长的句子；PE(pos+k)可由PE(pos)线性算出，便于相对位置 #src("L2 p15");
- theta\_i=10000^(-2i/d)使内积随|m-n|增大趋于零；base取10000来自实验结果 #src("L2 p15");
- 原论文图是Post-Norm，源码实为Pre-Norm；现在LLM一般采用Pre-Norm，可使loss更稳定 #src("L2 p16");
- 完整结构：Embedding加位置编码，进入N个Encoder和N个Decoder（原模型N=6），最后线性层加Softmax #src("L2 p16");
- 权重初始化为正态分布，均值0、标准差0.02；损失用交叉熵；推理时只取最后一个位置的logits #src("L2 p16");

= 第三章 预训练语言模型


- BERT：Encoder-only，堆叠 Transformer Encoder，顶层加 prediction\_heads，面向 NLU。#src("L3 p2");
- BERT base：12 层、隐藏维 768、110M；large：24 层、1024、340M。#src("L3 p2");
- BERT 用 WordPiece 分词；激活函数 GELU；最大上下文 512。#src("L3 p2");
- 位置编码：原始 BERT 用绝对位置编码，改进版用可训练的相对位置编码。#src("L3 p2");
- BERT 预训练任务：MLM + NSP。MLM 选 15% token：80% 换 MASK，10% 随机替换，10% 不变。#src("L3 p2");
- 10% 不变用于消除预训练与微调不一致；10% 随机替换迫使模型保留上下文表征。#src("L3 p2");
- NSP 判断两句是否连续，服务句级任务（问答匹配、自然语言推理）。#src("L3 p2");
- BERT 数据：800M BooksCorpus + 2500M 维基，13GB，约 3.3B token；批大小 256，训练 1M 步（40 epoch）。#src("L3 p2");
- BERT 训练：90% 数据用 128 长度，10% 用 512；base 用 16 块 TPU、large 用 64 块，均 4 天。#src("L3 p2");
- BERT 微调：句首加 #raw("<CLS>"); 代表整句；改分类头即可适配分类任务。#src("L3 p2");
- RoBERTa：架构与 BERT-large 完全一致，改训练方式。#src("L3 p3");
- RoBERTa 优化一：去掉 NSP，仅用 MLM；单文档 MLM 组微调最优。#src("L3 p3");
- RoBERTa 改静态遮蔽为动态遮蔽（训练时遮蔽）；BERT 的数据只做四次随机 Mask；动态仅略优，但更高效。#src("L3 p3");
- RoBERTa 优化二：数据 160GB（十倍于 BERT），批大小 8K，训练 500K 步（约 66 epoch），全部用 512 长度。#src("L3 p3");
- RoBERTa 优化三：BPE 词表 50K（BERT 为 30K）；用 1024 块 V100 训练一天。#src("L3 p3");
- ALBERT 目标：减参数而保能力。三项优化：Embedding 分解、跨层共享、SOP。#src("L3 p4");
- Embedding 分解：参数由 V\*H 变为 V\*E+E\*H，E=128，附加 128\*1024 线性矩阵。#src("L3 p4");
- BERT-large 词表 30K、H=1024，Embedding 约 30M；H 升到 2048 则膨胀到 61M。#src("L3 p4");
- 跨层参数共享：只初始化一个 Encoder 层，仍计算 24 次。#src("L3 p4");
- ALBERT-xlarge：24 层、隐藏维 2048，仅 59M，效果优于 334M 的 BERT。#src("L3 p4");
- ALBERT 缺陷：计算量未降，训练推理比 BERT 更慢，所以未取代 BERT。#src("L3 p4");
- SOP：正例为连续两句，负例为同两句颠倒顺序；NSP 负例取自不同文档，过于简单。#src("L3 p4");
- 效果排序：MLM+SOP 优于仅 MLM，更优于 MLM+NSP。#src("L3 p4");
- 对比：RoBERTa 直接去掉 NSP，ALBERT 改造 NSP 为 SOP。#src("L3 p4");
- T5：Encoder-Decoder，所有任务统一为 text-to-text，加任务前缀（如 "translate English to French: "）。#src("L3 p6");
- T5 用 RMSNorm 替代 LayerNorm，只有一个可学参数 γ；Decoder 多一层 Encoder-Decoder Attention。#src("L3 p6");
- T5 预训练：BERT-style MLM，遮蔽 15% token；数据集 C4，750GB；也尝试多任务混合预训练。#src("L3 p6");
- GPT：Decoder-only，预训练任务 CLM；最早明确提出预训练-微调；位置编码用 Sinusoidal，BERT 用可训练编码。#src("L3 p8");
- GPT 层结构：只保留一个掩码自注意力，LayerNorm 前置（Pre-Norm），MLP 用两个一维卷积。#src("L3 p8");
- GPT-1：12 层、注意力维 768、0.12B（1.17 亿）、5GB BooksCorpus，规模与 BERT-base 相当但效果不及。#src("L3 p8");
- GPT-2：48 层、隐藏维 1600、1.5B、40GB WebText；Post-Norm 改 Pre-Norm；目标 zero-shot。#src("L3 p8");
- GPT-3：96 层、注意力维 12288、175B；采样 45T、清洗后 570GB；稀疏注意力；需 1024 张 A100 训练 1 个月。#src("L3 p8");
- GPT-3 提出 few-shot（上下文学习），prompt 中给 3\~5 个示例。#src("L3 p8");
- LLaMA：Decoder-only。LLaMA-1（2023.2）：7B/13B/30B/65B，超过 1T token，65B 用 2048 张 A100 训练近 21 天。#src("L3 p9");
- LLaMA-2：7B/13B/34B/70B，2T token，上下文 2048→4096，引入 GQA。#src("L3 p9");
- LLaMA-3：8B/70B，上下文 8K，词表 128K，超过 15T token（LLaMA-2 的 7 倍多）。#src("L3 p9");
- GLM：Decoder-only，较 GPT 三处差异：Post-Norm、单线性层输出、ReLU 换 GeLUs。#src("L3 p10");
- GLM 预训练：自回归空白填充，遮蔽连续 token，结合 MLM 与 CLM。#src("L3 p10");
- ChatGLM-6B：1T 语料、上下文 2K，仅第一代用 GLM 任务；ChatGLM2 起回归 CLM，用 MQA，上下文 32K。#src("L3 p10");
- ChatGLM3：架构与二代相同，增益来自数据、训练步数与策略。GLM-4-9B：1T token，上下文 8K，超过 Llama-3-8B。#src("L3 p10");
- 陷阱：Post-Norm 抗数值错误，但大模型多用 Pre-Norm。#src("L3 p10");
- 陷阱：表中 GPT-1 的 Hidden\_size 为 3072，正文隐藏维为 768。#src("L3 p8");
- 陷阱：同一 BERT-large，参数量一处写 340M，ALBERT 节写 334M。#src("L3 p4");
- 对比：BERT 用 MLM 理解双向语义，GPT 用 CLM 只看上文；CLM 预训练与下游任务直接一致，MLM 不一致。#src("L3 p8");
- 对比：RoBERTa 数据 160GB 对 BERT 13GB；批大小 8K 对 256。#src("L3 p3");

= 第四章 大语言模型


- LLM：参数更多、语料更大的语言模型；通常数百亿+参数、数T token、多卡分布式预训练；广义含1.5B（Qwen）至314B（Grok）；关键是有涌现能力 #src("L4 p2");
- GPT-3（175B）为LLM开端；ChatGPT（2022.11）经Pretrain、SFT、RLHF三阶段 #src("L4 p2");
- 涌现：同架构同任务，小模型不明显、大模型突出；区分LLM与PLM最显著特征 #src("L4 p3");
- 上下文学习：GPT-3首引入；给指令或示例即可做任务，无需更新参数 #src("L4 p3");
- PLM微调要10G+显存、1k\~数十k人工标注；LLM给1\~5示例即可，范式转向Prompt Engineering #src("L4 p3");
- 指令遵循：指令微调后能执行未见过的指令 #src("L4 p3");
- 逐步推理：思维链CoT利用中间步骤；推测来自代码训练 #src("L4 p3");
- LLM时代前主流为预训练-微调（BERT）；LLM起转向Prompt范式 #src("L4 p1");
- 多语言：英文强于中文；针对中文优化的模型中文更好 #src("L4 p4");
- 长文本：BERT、T5为512；LLM训练4k/8k/32k，RoPE或AliBi可外推，InternLM 32k训练→200k #src("L4 p4");
- 多模态：加Adapter层与图像编码器，再图文SFT #src("L4 p4");
- 应用例：Copilot基于GPT-4，用指令遵循与逐步推理辅助写代码 #src("L4 p3");
- 幻觉：杜撰虚假信息，固有缺陷；Prompt限制、RAG只能减弱不能根除 #src("L4 p4");
- Pretrain：无监督文本、随机初始化、CLM预测下一token；与PLM差在体量 #src("L4 p6");
- BERT-base 12层/768/12头/110M；BERT-large 24层/1024/16头/340M；3B token、64块TPU训4天 #src("L4 p6");
- GPT-3：96层/12288/96头/175B/300B token；Qwen-1.8B：24层/2048/16头/2.2T；LLaMA-7B：32层/4096/32头/1T #src("L4 p6");
- Scaling Law C\~6ND：token应为参数1.7倍（175B→300B）；LLaMA提20倍（→3.5T） #src("L4 p6");
- 算力：百亿级需1024张A100一个多月；十亿级256张A100两三天 #src("L4 p6");
- 数据并行：模型单卡放得下，各卡不同批数据，梯度汇总，参数一致；模型并行：单卡放不下，按层拆分 #src("L4 p6");
- ZeRO：1M参数混合精度占16M，Adam占12M；ZeRO-1分片Adam，-2加梯度，-3加参数；通信增多，利用率ZeRO-1最高、-3最低；Deepspeed最常用 #src("L4 p6");
- LLaMA配比：CommonCrawl 67%、C4 15%、Github/Wikipedia/Books各4.5%、ArXiv 2.5%、StackExchange 2%；配比是核心秘籍；中文开源仅SkyPile 150B、yayi2 100B #src("L4 p6");
- 数据处理：文档准备、语料过滤、去重；质量比体量重要；SlimPajama-627B优于RedPajama-1T #src("L4 p6");
- SFT：预训练给知识，SFT激发；做指令微调，不再逐任务微调（PLM需逐任务） #src("L4 p7");
- SFT数据：单任务500\~1000条；通用需数B token；InstructGPT中文本生成占45.6%；人工标注贵，Alpaca由ChatGPT生成 #src("L4 p7");
- 格式含instruction/input/output；仍是CLM，input不计loss #src("L4 p7");
- 多轮对话能力全来自SFT；三种构造：只拟合最后回复（丢信息）、N轮拆N样本（重复计算）、预测每轮回复（最合理） #src("L4 p7");
- RLHF：SFT对齐指令，RLHF对齐价值观（安全、有用、无害）；被视为ChatGPT相对GPT-3的最核心突破 #src("L4 p8");
- RM：LLM加分类层输出标量；用chosen/rejected排名而非标量（标注者价值观有差异）；OpenAI为175B LLM配6B RM #src("L4 p8");
- PPO四模型：actor、ref（SFT初始化）；critic、reward（RM初始化）；actor、critic更新，ref、reward不更新以防偏离；7B约240G（4张80G A100） #src("L4 p8");
- RM可用SFT后的LM或从头训练，孰优尚无定论；PPO成熟、成本较低，最适合RLHF #src("L4 p8");
- DPO：转为监督学习，无需RM与强化学习，仅需两个LLM #src("L4 p8");

