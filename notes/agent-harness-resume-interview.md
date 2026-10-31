# Agent Harness 项目简历包装与面试问答

项目：复现并验证 `shareAI-lab/learn-claude-code`

用途：简历项目描述、AI Agent / Python / LLM 应用开发方向面试准备。

## 先说结论

这个项目不要包装成“我从零原创开发了 Claude Code”。更稳、更可信的说法是：

我基于开源项目 `shareAI-lab/learn-claude-code`，完整复现并验证了 Claude Code 风格 Agent Harness 的核心机制，从最小 agent loop 到 s20 综合 agent，覆盖工具调用、权限控制、hooks、Todo、Subagent、Skill Loading、上下文压缩、记忆、错误恢复、任务系统、后台任务、定时调度、多 Agent 协作、Git worktree 隔离和 MCP 动态工具接入。复现过程中我不是只跑通 demo，而是逐章设计静态验证和真实 API 验证，记录教学版限制，并修复了多个边界问题。

一句话定位：

这是一个“AI Agent 运行时 / Harness 工程”复现与验证项目，重点不是训练模型，而是给模型提供可控的工具、上下文、权限、记忆和协作环境。

## 项目技术栈

- 语言：Python
- 模型调用：Anthropic SDK 兼容接口
- 模型服务：SiliconFlow，使用 Anthropic 兼容 messages API
- 本地环境：Windows + WSL2 Ubuntu
- 依赖：`anthropic`、`python-dotenv`、`pyyaml`
- 工程机制：agent loop、tool dispatch、permission pipeline、hooks、context compact、task graph、background thread、cron、multi-agent mailbox、Git worktree、MCP mock tools
- 验证方式：启动退出测试、静态函数验证、真实 API 验证、回归测试、`py_compile`、`git diff --check`

## 你在项目里真正做了什么

- 搭建 Windows 与 WSL2 双环境，解决 Python 版本、虚拟环境、WSL `ensurepip`、SiliconFlow 兼容接口等工程环境问题。
- 从 s01 到 s20 逐章复现和验证，确认每章新增的 harness 机制真实生效。
- 对关键章节设计受控真实 API 测试，不只是输入 `q` 看程序能不能启动。
- 对长任务、后台任务、多 Agent、worktree、MCP 等复杂机制做了静态验证与 live 验证。
- 发现并修复 s08 主动 compact 后 `tool_use/tool_result` 配对错误。
- 发现并修复 s11 fallback model 日志切换但真实请求仍用主模型的问题。
- 在后续总审计中修复 s12 dict-shaped text 输出 fallback、s17 翻译文档同步漂移、根 README 链接漂移等问题。
- 遵守 API key 安全要求，没有打印真实 key；清理临时文件时避免批量递归删除。

## 面试官可能会问的问题与推荐回答

### 1. 你这个项目到底是做什么的？

答：

这是一个 Claude Code 风格 Agent Harness 的复现与验证项目。普通大模型 API 调用通常只是一次问答，而 Agent Harness 是把模型放进一个可执行环境里，让它能循环决策、调用工具、读取结果、继续行动，同时受到权限、上下文、记忆、任务系统和协作机制的约束。

我做的不是简单跑 demo，而是从 s01 到 s20 逐章验证每个机制：工具调用、权限、hooks、Todo、Subagent、Skill Loading、上下文压缩、记忆、错误恢复、任务图、后台任务、cron、多 Agent、worktree 隔离、MCP 插件，最后在 s20 里整合到一个完整 loop。

### 2. 什么是 Agent Harness？

答：

Agent Harness 可以理解为大模型外面的“运行环境”。模型负责推理和决策，Harness 负责给它工具、上下文、权限边界和外部系统接口。

比如模型想读取文件，本身不能直接访问文件系统，必须通过 harness 暴露的 `read_file` 工具；模型想执行命令，也必须经过权限检查和 shell 工具。这样模型有行动能力，但行动被系统约束和记录。

### 3. 这个项目和普通 ChatBot 有什么区别？

答：

普通 ChatBot 主要输出文本；这个项目里的 Agent 能真正调用工具并根据工具结果继续推理。例如它可以读取 README、写文件、执行 shell、创建任务、启动子 Agent、连接 MCP 工具等。

核心区别是：ChatBot 是“回答问题”，Agent Harness 是“让模型在一个受控环境中完成任务”。

### 4. 最小 Agent Loop 是怎么工作的？

答：

核心流程是：

1. 用户输入进入 `messages`。
2. 程序调用模型，并把工具列表一起发给模型。
3. 如果模型返回 `tool_use`，程序执行对应工具。
4. 把执行结果作为 `tool_result` 追加回 `messages`。
5. 再调用模型，让模型根据结果决定下一步。
6. 如果模型不再调用工具，就输出最终回答并停止。

所以 Agent 的基本形态就是一个 `while True` 循环，复杂能力都挂在这个循环周围。

### 5. 你怎么证明 s01 不是只会输出文字？

答：

s01 真实验证中，模型主动调用了 `bash` 工具查看当前目录。第一次它用了偏 Linux 的命令，在 Windows 下失败；随后它根据错误反馈改用 Windows 命令并成功输出目录。

这说明 agent loop 的闭环是有效的：模型不只是生成文本，而是能调用工具、观察失败结果、调整动作。

### 6. Tool Use 的设计重点是什么？

答：

重点是工具分发和工具描述。s02 把多个工具注册到 `TOOL_HANDLERS`，模型只需要知道工具 schema，主循环不需要为每个工具写分支。

这体现了一个重要设计：新增工具时应该新增 handler 和 schema，而不是改 agent loop。这样 loop 保持稳定，能力通过工具池扩展。

### 7. 权限控制解决什么问题？

答：

权限控制解决“模型有行动能力以后，如何防止危险操作”的问题。比如只读命令可以直接放行，疑似删除文件的命令需要用户确认，`sudo` 这类高风险命令直接拒绝。

我在 s03 验证了三类结果：安全操作直接允许、潜在破坏操作询问用户、硬拒绝命令直接阻止。

### 8. Hooks 的作用是什么？

答：

Hooks 是扩展点。s04 把权限检查、日志、大输出检查、Stop 统计等逻辑从主循环里拆出来，挂到 `UserPromptSubmit`、`PreToolUse`、`PostToolUse`、`Stop` 这些事件上。

好处是主循环不用越来越臃肿，新增审计、通知、权限策略时只需要注册新的 hook。

### 9. TodoWrite 有什么价值？

答：

TodoWrite 不增加文件读写能力，它增加的是任务规划能力。模型在多步任务中很容易漂移，TodoWrite 让模型显式维护当前步骤、待办步骤和已完成步骤。

我在 s05 做过真实多轮 API 测试，模型先创建 3 个 Todo，再按 `in_progress` 到 `completed` 的状态变化完成任务，证明它能在多轮工具调用中维护计划。

### 10. TodoWrite 和 Task System 有什么区别？

答：

TodoWrite 是当前会话内的轻量计划，保存在进程内存里，程序退出就没了。Task System 是文件持久化任务系统，任务写入 `.tasks/*.json`，支持依赖、领取、完成，更适合跨会话和多 Agent 协作。

可以理解为：TodoWrite 管“我这一轮该怎么做”，Task System 管“这个大目标拆成哪些可持久追踪的任务”。

### 11. Subagent 解决什么问题？

答：

Subagent 主要解决上下文污染问题。父 Agent 可以把复杂调查交给子 Agent，子 Agent 使用自己的全新 `messages[]`，中间工具结果不会塞进父 Agent 的上下文，最后只把摘要返回给父 Agent。

这适合代码审查、资料搜索、局部调查这类中间过程很长但最终只需要结论的任务。

### 12. Skill Loading 为什么要按需加载？

答：

如果把所有技能全文都塞进 system prompt，会浪费大量 token，还会干扰模型注意力。s07 的设计是启动时只加载技能目录和简介，模型需要时再调用 `load_skill(name)` 读取完整内容。

这样既保留可发现性，又控制上下文成本。

### 13. Context Compact 为什么必要？

答：

Agent 长时间运行时，消息历史和工具结果会越来越大，最终超过模型上下文限制。s08 用多层压缩策略解决这个问题，包括裁剪中间历史、压缩旧工具结果、把大结果落盘、必要时让 LLM 总结旧历史。

关键不是“少发点内容”这么简单，而是要保护 `tool_use/tool_result` 协议配对，不能出现孤立工具结果。

### 14. 你在 s08 修了什么 bug？

答：

我发现主动调用 `compact` 后，原来的 assistant `tool_use` 会被摘要替换掉，但代码后面还追加了对应的 `tool_result`，导致下一轮消息里出现孤立 `tool_result`，违反消息协议。

我把逻辑改成压缩后重新追加一组配对的 `compact tool_use` 和 `compact tool_result`，并用回归测试验证不再出现 orphan tool result。

面试追问时可以补一句：

这个问题说明做 Agent Harness 不能只看功能结果，还要严格维护模型 API 的消息协议。

### 15. Memory 和 Context 有什么区别？

答：

Context 是当前会话的短期历史，会随着压缩或会话结束丢失；Memory 是持久化记忆，可以写入 `.memory` 文件，让新会话也能加载相关信息。

s09 里 memory 有选择、提取、整合三个子系统。它解决的是“哪些信息值得跨会话保留”的问题。

### 16. System Prompt 动态组装有什么意义？

答：

如果 system prompt 写死，随着工具、技能、记忆、MCP 状态增加，会变得越来越大、越来越难维护。s10 把 system prompt 拆成 identity、tools、workspace、memory 等 section，运行时按上下文动态组装。

这是一种工程化 prompt 管理方式，不是把所有规则堆在一个字符串里。

### 17. Error Recovery 处理哪些错误？

答：

s11 处理了常见 LLM 调用错误：429 限流、529 服务繁忙、输出被截断、prompt too long 等。对应策略包括指数退避、fallback model、提高 `max_tokens`、continuation prompt、reactive compact。

它体现的是生产系统思维：API 调用失败不是立刻结束，而是根据错误类型选择恢复路径。

### 18. 你在 s11 修了什么 bug？

答：

我发现 fallback model 的日志显示切换了，但真实请求仍然使用主模型。根因是 lambda 默认参数提前捕获了旧的 `state.current_model`，后续重试时状态更新没有生效。

我改成请求发生时再读取 `state.current_model`，回归测试确认第 4 次请求确实使用 fallback model。

### 19. Background Tasks 解决什么问题？

答：

它解决慢操作阻塞主循环的问题。比如长时间 shell 命令可以放到后台线程执行，主 Agent 先继续工作，后台任务完成后通过 `<task_notification>` 注入结果。

这让 Agent 不必卡在一个慢命令上，适合构建、测试、长查询这类耗时操作。

### 20. Cron Scheduler 有什么意义？

答：

Cron 让 Agent 不只响应当前用户输入，还能按时间触发任务。比如定时检查状态、定时执行维护操作、定时汇总结果。

教学版实现比较简化，但它展示了 Agent 从“被动响应”走向“长期运行”的基础机制。

### 21. 多 Agent 协作的核心是什么？

答：

s15 引入 Lead Agent 和 teammate。Lead 可以创建任务、发送消息、启动 teammate；teammate 通过 mailbox 收发消息，执行自己的任务。

核心是把复杂目标拆成多个角色或执行单元，并通过明确通信机制协作，而不是让一个 Agent 把所有中间过程都塞进同一个上下文。

### 22. Team Protocols 为什么重要？

答：

如果多 Agent 只是随便聊天，很容易出现信息不完整、计划不清楚、任务状态不一致。s16 引入固定请求-回复格式、计划审批、shutdown handshake 等协议，让 teammate 之间的沟通可预期。

简单说，多 Agent 不只是“多开几个模型”，还要有通信协议。

### 23. Autonomous Agents 解决什么问题？

答：

s17 让 teammate 能自己查看任务板、自己认领任务，而不是 Lead 一个个手动分配。这更接近真实团队协作：任务系统提供共享状态，Agent 自己根据状态决定是否行动。

我也能说出它的限制：教学版任务领取没有完整锁机制，多 Agent 同时看到 pending task 时仍可能有竞态。

### 24. Git worktree 隔离为什么重要？

答：

多 Agent 同时改同一个工作目录，很容易互相覆盖文件。s18 用 Git worktree 给不同任务绑定不同工作目录，让 Alice 和 Bob 各自在自己的目录里改同名文件，不影响根目录和对方目录。

我做过真实验证：Alice 和 Bob 都写 `shared.txt`，但内容分别留在各自 worktree 中，根目录没有被污染。

### 25. MCP Plugin 解决什么问题？

答：

MCP 解决外部工具动态接入问题。没有 MCP 时，每个工具都要写死在源码里；有了 MCP，Agent 可以连接外部 server，发现工具，并把它们以 `mcp__server__tool` 的命名加入工具池，避免不同 server 的工具重名。

s19 用 mock MCP server 验证了连接 docs/deploy server、动态生成工具、调用 MCP handler、拒绝 destructive 工具等路径。

### 26. s20 Comprehensive 的意义是什么？

答：

s20 不是新发明一个机制，而是把前 19 章的机制整合回同一个 agent loop。工具、权限、hooks、todo、skill、memory、compact、error recovery、background、cron、team、worktree、MCP 都挂在同一个循环周围。

这说明真实 Agent 的复杂性主要来自 harness，而核心决策循环仍然很简单。

### 27. 你怎么证明你不是照着教程跑了一遍？

答：

我不只是运行示例，而是逐章做了验证记录。简单章节做真实 API 验证，复杂章节同时做静态验证和受控 live 验证。过程中我发现并修复了具体 bug，比如 s08 的 tool_use/tool_result 配对问题、s11 fallback model 捕获旧模型名问题，以及后续审计中发现的 s12/s17/README 同步问题。

另外，我处理了 Windows/WSL/Python/SiliconFlow 兼容接口等真实工程环境问题，这些都不是单纯照教程能跳过的。

### 28. 这个项目最难的地方是什么？

答：

最难的是验证机制真的生效，而不是看起来能跑。比如上下文压缩要验证消息协议不破坏；错误恢复要验证 fallback 真的切换；多 Agent 要验证任务领取、消息通信和 shutdown；worktree 要验证同名文件真的隔离；MCP 要验证动态工具池真的更新。

对 Agent 项目来说，“能回复”不等于“机制正确”。

### 29. 这个项目有什么局限？

答：

它是教学版，不是生产级系统。比如 MCP 是 mock server，没有真实 stdio/HTTP/SSE transport 和 OAuth；任务领取没有完整文件锁或事务；worktree 隔离不等于自动 merge/review；权限系统也只是简化规则。

如果要生产化，需要补充审计日志、权限审批、并发控制、监控告警、真实 MCP transport、异常恢复和代码合并流程。

### 30. 如果继续改进，你会做什么？

答：

我会优先做四件事：

1. 给任务领取和 worktree binding 加锁或事务，降低竞态。
2. 接入真实 MCP server 和权限审批系统，而不是 mock server。
3. 建立更完整的自动化测试矩阵，覆盖 API 消息协议、工具权限和多 Agent 协作。
4. 增加审计日志和可观测性，让每次工具调用、权限判断、恢复路径都有记录。

### 31. 为什么说“模型负责智能，Harness 负责环境”？

答：

因为 harness 本身不产生推理能力，它只是把工具、上下文和规则提供给模型。模型决定下一步做什么，harness 决定这个动作能不能执行、怎么执行、结果怎么反馈。

这个项目最核心的收获就是：Agent 工程不是把 prompt 写得更玄，而是把模型能行动的环境设计好。

### 32. 你在真实 API 测试中如何控制风险？

答：

我会限制 prompt 范围、限制模型请求超时时间，避免无边界循环；对于会写文件、删文件、启动后台线程或多 Agent 的章节，会设计明确的 proof 文件和清理策略；涉及 API key 时不打印真实 key。

另外，删除临时文件时遵守单个明确路径删除，避免递归或批量删除误删项目内容。

### 33. 面试官如果问“这是不是只是调用大模型 API”，怎么答？

答：

不是。调用大模型 API 只是其中一层。这个项目真正做的是模型外面的运行时工程：工具 schema 和 handler、消息协议、权限边界、上下文压缩、长期记忆、任务持久化、后台执行、多 Agent 通信、worktree 隔离、MCP 动态工具接入。

如果只是 API 调用，不会涉及工具结果配对、任务依赖、权限管线、fallback model、MCP 工具池这些问题。

### 34. 面试官如果追问“你最有含金量的贡献是什么”，怎么答？

答：

我会说三点：

第一，我完整跑通并验证了 s01-s20，不只是看代码。

第二，我能解释每个机制解决的具体工程问题，比如上下文压缩、错误恢复、多 Agent 协作和 worktree 隔离。

第三，我发现并修复了真实边界问题，尤其是 s08 compact 后的消息协议问题和 s11 fallback model 实际未切换问题，这说明我有调试和验证能力。

### 35. 面试官如果问“你从这个项目学到了什么”，怎么答？

答：

我最大的收获是理解了 AI Agent 不是一个神奇 prompt，而是一套系统工程。模型提供推理能力，但要让它可靠地完成任务，需要工具、权限、上下文、记忆、任务状态、错误恢复、协作协议和外部工具接入。

这个项目让我从代码层面理解了 Claude Code 这类 coding agent 背后的 harness 设计。

## 简历项目描述

### 项目名称

Claude Code 风格 Agent Harness 复现与机制验证

### 简历版项目描述

基于开源项目 `shareAI-lab/learn-claude-code`，完整复现并验证 Claude Code 风格 Agent Harness。项目使用 Python、WSL2、Anthropic SDK 兼容接口和 SiliconFlow 模型服务，从最小 agent loop 出发，逐步验证工具调用、权限控制、hooks、Todo 规划、Subagent 上下文隔离、Skill Loading、上下文压缩、长期记忆、错误恢复、任务系统、后台任务、Cron 调度、多 Agent 协作、Git worktree 隔离和 MCP 动态工具接入，最终完成 s01-s20 综合 harness 验证。复现过程中设计静态与真实 API 测试，记录教学版限制，并修复上下文压缩消息配对、fallback model 重试等边界问题。

### 简历 Bullet 版本

- 复现并验证 Claude Code 风格 Agent Harness，基于 Python、WSL2、Anthropic SDK 兼容接口和 SiliconFlow，完成 s01-s20 全流程环境搭建、真实 API 验证和复盘记录。
- 实现并验证 Agent 工具调用闭环，覆盖 `bash`、文件读写、Todo、Subagent、Skill Loading、Memory、Context Compact、Task System、Background Tasks、Cron、MCP 动态工具等核心机制。
- 设计受控测试用例验证权限管线、长上下文压缩、错误恢复、多 Agent mailbox 协作、Git worktree 文件隔离和 MCP 工具池动态扩展等关键能力。
- 发现并修复 s08 主动 compact 后 `tool_use/tool_result` 配对错误，以及 s11 fallback model 重试时模型名被提前捕获的问题，并补充回归验证。
- 处理 Windows/WSL/Python 虚拟环境/SiliconFlow Anthropic 兼容接口等工程环境问题，形成可复用复现流程和工作日志。

### 更短的简历 Bullet 版本

- 复现 Claude Code 风格 Agent Harness，完成 s01-s20 全流程验证，覆盖工具调用、权限、hooks、上下文压缩、记忆、任务系统、多 Agent、worktree 隔离与 MCP 动态工具接入。
- 基于 Python + WSL2 + Anthropic SDK 兼容接口设计静态与真实 API 验证，修复 compact 消息配对和 fallback model 重试等边界问题，沉淀完整复现与调试记录。

## 面试时的项目讲述模板

可以按这个顺序说：

1. 背景：我想系统理解 Claude Code 这类 coding agent 的底层机制，所以复现了 `learn-claude-code`。
2. 核心：我理解到 Agent 的核心不是 prompt，而是 model + harness。模型负责决策，harness 提供工具、权限、上下文和环境。
3. 工作量：我完成了 s01-s20，从最小 loop 到综合 agent，每章都验证新增机制。
4. 难点：难点在于验证机制真的正确，比如上下文压缩不能破坏 `tool_use/tool_result` 配对，fallback model 要真的切换，多 Agent 要真的隔离工作目录。
5. 结果：项目跑通后，我不仅理解了 Agent Harness 的设计，还修复了几个边界 bug，并形成了可复用的复现文档。

## 不建议在简历里这样写

不要写：

- “独立开发 Claude Code”
- “从零训练 AI Agent”
- “实现生产级 MCP 平台”
- “实现完整商用多 Agent 系统”

更建议写：

- “复现并验证 Claude Code 风格 Agent Harness”
- “完成 s01-s20 核心机制验证”
- “修复复现过程中的消息协议和错误恢复边界问题”
- “理解并实践 Agent Harness 工程设计”

## 面试回答总原则

- 不要只说“我跑通了项目”，要说“我验证了每个机制解决什么问题”。
- 不要把教学版包装成生产级，要主动说清楚限制。
- 一定要强调你做过真实验证和 bugfix，这是区分“看教程”和“做工程”的关键。
- 遇到不会的底层细节，可以诚实说“教学版这里做了简化，生产系统还需要补充 X”。
- 面试官越追问，你越要回到主线：模型负责推理，Harness 负责让推理可行动、可控制、可恢复、可协作。
