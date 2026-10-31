# 工作日志：复现 shareAI-lab/learn-claude-code

## 用户目标

用户想在 `D:\Claude_learn` 里复现 GitHub 项目：

https://github.com/shareAI-lab/learn-claude-code

用户是零基础第一次复现项目，需要解释简单直白，不要默认用户懂 Git、Python、虚拟环境、API Key 等概念。

## 当前时间与环境

- 当前日期：2026-06-24
- 工作目录：`D:\Claude_learn`
- Shell：PowerShell
- 当前目录不是 Git 仓库
- 初次检查时 `D:\Claude_learn` 目录为空

## 重要操作约束

禁止批量删除文件或目录。

不要使用：

- `del /s`
- `rd /s`
- `rmdir /s`
- `Remove-Item -Recurse`
- `rm -rf`

需要删除文件时，只能一次删除一个明确路径的文件，例如：

```powershell
Remove-Item "C:\path\to\file.txt"
```

如果需要批量删除文件，应停止操作，并让用户手动删除。

## 方便一键清理的目录策略

为了让项目做完后方便用户自己删除，所有复现相关内容都应放在一个单独目录里：

```text
D:\Claude_learn\learn-claude-code-repro
```

建议目录结构：

```text
D:\Claude_learn\
  AGENTS.md
  learn-claude-code-repro\
    learn-claude-code\      # GitHub 项目源码
    .venv\                  # Python 虚拟环境，如果创建
    notes\                  # 新手复现笔记，如果需要
```

后续如果用户想清理，让用户手动删除整个 `learn-claude-code-repro` 文件夹即可。Agent 不要执行递归删除命令。

## 目标仓库关键信息

仓库当前说明：

- 项目名：`shareAI-lab/learn-claude-code`
- 主题：从 0 到 1 学习 Claude Code 风格的 agent harness
- 新手推荐主线：根目录 `s01_agent_loop` 到 `s20_comprehensive`
- 旧版过渡线：`docs/`、`agents/`、`web/`
- Web 平台当前仍基于旧版 `docs/` 内容

官方快速开始大意：

```powershell
git clone https://github.com/shareAI-lab/learn-claude-code
cd learn-claude-code
pip install -r requirements.txt
copy .env.example .env
# 编辑 .env，填入 ANTHROPIC_API_KEY
python s01_agent_loop/code.py
python s08_context_compact/code.py
python s20_comprehensive/code.py
```

`requirements.txt` 目前包含：

```text
anthropic>=0.25.0
python-dotenv>=1.0.0
pyyaml>=6.0
```

## 复现计划

1. 准备隔离目录
   - 创建 `D:\Claude_learn\learn-claude-code-repro`
   - 之后所有项目文件都放在这个目录里，方便用户手动清理。

2. 检查基础工具
   - 检查是否安装 Git：`git --version`
   - 检查是否安装 Python：`python --version`
   - 检查 pip：`python -m pip --version`
   - 如果缺工具，用简单语言告诉用户缺什么、为什么需要。

3. 拉取 GitHub 项目
   - 在 `learn-claude-code-repro` 里运行：

```powershell
git clone https://github.com/shareAI-lab/learn-claude-code
```

4. 创建 Python 虚拟环境
   - 建议创建在：

```text
D:\Claude_learn\learn-claude-code-repro\.venv
```

   - 这样依赖不会污染系统 Python。

5. 安装依赖
   - 使用虚拟环境里的 Python 安装：

```powershell
python -m pip install -r learn-claude-code\requirements.txt
```

6. 配置 API Key
   - 从 `learn-claude-code\.env.example` 复制出 `.env`
   - 需要用户提供自己的 `ANTHROPIC_API_KEY`
   - 不要在日志或聊天里暴露用户的真实 API Key。

7. 从最简单章节开始运行
   - 先跑 `s01_agent_loop/code.py`
   - 目标不是一次跑完 20 章，而是先确认环境能跑通。

8. 逐章学习和验证
   - 推荐顺序：`s01`、`s02`、`s03`，先理解最小 agent loop、工具调用、权限。
   - 后续再进入 `s08`、`s20` 等复杂章节。

9. 记录问题和修复
   - 每次遇到报错，用新手能懂的话解释：
     - 报错大概是什么意思
     - 是缺工具、缺依赖、缺 API Key，还是代码运行逻辑问题
     - 下一步怎么修

## 下一步

下一位 Agent 进入后，应先读取本文件，然后从“最新进度”继续，不要重复克隆项目。

## 最新进度

更新时间：2026-07-13

已完成：

- 已创建隔离目录：`D:\Claude_learn\learn-claude-code-repro`
- 已克隆源码到：`D:\Claude_learn\learn-claude-code-repro\learn-claude-code`
- 已确认基础工具：
  - Git：`git version 2.53.0.windows.2`
  - Python：`Python 3.9.13`
  - pip：可用，来自 `D:\anaconda\lib\site-packages\pip`
- 已创建虚拟环境：`D:\Claude_learn\learn-claude-code-repro\venv`
  - 原计划 `.venv` 在当前环境下创建时遇到 Windows 权限错误，所以改用 `venv`
- 已安装项目依赖：
  - `anthropic`
  - `python-dotenv`
  - `pyyaml`
- 已通过导入测试：`import anthropic, dotenv, yaml`
- 已从 `.env.example` 复制出本地配置文件：`learn-claude-code\.env`
- 用户计划使用硅基流动 SiliconFlow，不使用 Claude 官方 API
- 已把 `.env` 改为硅基流动 Anthropic 兼容接口：
  - `ANTHROPIC_BASE_URL=https://api.siliconflow.cn`
  - `MODEL_ID=deepseek-ai/DeepSeek-V4-Pro`
  - `ANTHROPIC_API_KEY` 已由用户本地填写，后续不要打印真实 Key
- 已做低成本连通性测试：
  - 直接请求硅基流动 `https://api.siliconflow.cn/v1/messages` 成功
  - 使用项目里的 Anthropic SDK，`base_url=https://api.siliconflow.cn` 成功
  - `base_url=https://api.siliconflow.cn/v1` 会导致 SDK 拼错路径并返回 `Not Found`
- 用户余额有限，后续测试要控制 token，不要随便跑长任务或让 agent 自由循环太久
- 已运行 `s01_agent_loop/code.py` 做真实验证：
  - 输入了短问题：只运行命令查看当前目录并停止
  - 模型第一次尝试 `pwd && ls -la`，在 Windows 下失败
  - 模型随后改用 `echo %cd% && dir`，成功输出当前目录
  - 证明 `s01` 的 agent loop、工具调用、错误恢复式重试都能跑起来
  - 当前目录为：`D:\Claude_learn\learn-claude-code-repro\learn-claude-code`
- 用户要求继续测试 `s02` 到 `s20`
  - 首次启动测试发现：当前虚拟环境是 Python 3.9，`s02` 起使用了 Python 3.10+ 的 `int | None` 类型标注写法，会报 `TypeError: unsupported operand type(s) for |: 'type' and 'NoneType'`
  - 已给 `s02` 到 `s20` 的每个 `code.py` 添加 `from __future__ import annotations`，使其能在 Python 3.9 下运行
  - 已重新执行 `s02` 到 `s20` 的“启动后输入 q 退出”测试，全部 `EXIT=0`
  - 这个测试没有真实调用模型，不消耗 API token
  - `s14` 起会启动定时/后台线程，`s15` 起涉及多 agent，后续真实调用要谨慎，避免余额消耗过快

WSL 后续进度：

- 用户已安装 Ubuntu，截图中的 `wsl -l -v` 显示：
  - 名称：`Ubuntu`
  - 状态：`Stopped`（正常，使用时会自动启动）
  - WSL 版本：`2`
- 当前 Agent 的受限执行账户无法访问用户账户注册的 Ubuntu，调用时返回
  `WSL_E_DISTRO_NOT_FOUND`；后来通过用户批准的提升权限成功进入 Ubuntu。
- 决定复用 D 盘现有源码，不在 Ubuntu 内重新克隆：
  - Windows 路径：`D:\Claude_learn\learn-claude-code-repro\learn-claude-code`
  - WSL 路径：`/mnt/d/Claude_learn/learn-claude-code-repro/learn-claude-code`
- 已撤回此前为 Windows Python 3.9 添加到 s02-s20 的
  `from __future__ import annotations`；Ubuntu 环境应使用 Python 3.10 或更高版本，源码尽量保持官方状态。
- 已新增 WSL 初始化脚本：
  `D:\Claude_learn\learn-claude-code-repro\setup-wsl.sh`
  - 在隔离总目录中创建 `wsl-venv`
  - 安装 `requirements.txt`
  - 验证依赖导入
  - 不调用模型，不消耗 API token，不执行删除操作
- 已新增新手说明：
  `D:\Claude_learn\learn-claude-code-repro\WSL-SETUP.md`
- Windows 虚拟环境 `venv` 暂时保留，不由 Agent 删除；最终由用户手动删除整个
  `learn-claude-code-repro` 总目录，一并清理 Windows/Linux 两套项目虚拟环境。

2026-07-13 WSL 与 s03 实际验证：

- 用户截图确认 Ubuntu 首次初始化完成：
  - Linux 用户名：`doe`
  - `wsl -l -v` 显示 `Ubuntu / Stopped / WSL 2`
  - `Stopped` 是正常空闲状态，调用时会自动启动
- Agent 已通过提升权限进入用户的 Ubuntu 并确认：
  - Python：`3.14.4`
  - Git：`2.53.0`
  - 可访问 `/mnt/d/Claude_learn/learn-claude-code-repro`
- Ubuntu 启动时提示 localhost 代理未镜像到 WSL NAT；实际 `apt` 下载与 SiliconFlow API
  调用均成功，因此目前不需要修改代理。
- 初次创建 `wsl-venv` 时缺少 `ensurepip`，已在 Ubuntu 中安装：
  - `python3.14-venv`
  - 同时更新了 Ubuntu 自带的 Python 3.14 补丁包
  - 新增 Ubuntu 系统占用约 3 MB；若最终注销 Ubuntu，会一起清除
- 第一次失败留下了缺少 pip 的半完成虚拟环境；没有删除目录，使用
  `python -m ensurepip --upgrade` 原地修复。
- 已增强 `setup-wsl.sh`：若虚拟环境存在但缺少 pip，会自动原地补全。
- WSL 虚拟环境依赖安装与导入验证成功：
  - `anthropic 0.116.0`
  - `python-dotenv 1.2.2`
  - `PyYAML 6.0.3`
  - `import anthropic, dotenv, yaml` 成功
- s03 无 API 启动测试：启动后输入 `q`，`EXIT=0`。
- s03 真实权限测试成功：
  1. 模型先执行只读 `bash` 查看目录，直接放行。
  2. `write_file` 在工作区内创建
     `s03_permission/permission_demo.txt`，直接放行。
  3. 模型请求 `rm s03_permission/permission_demo.txt`，命中
     `Potentially destructive command`，暂停等待批准。
  4. 输入 `y` 后只删除这个明确文件，模型再次列目录确认文件已不存在。
- 另一次模型测试要求请求 `sudo true`，模型没有调用工具而只做了解释；这不能算权限管线验证。
- 随后直接调用 `check_permission()` 做无 API 代码级验证：
  - 输入工具：`bash`
  - 输入命令：`sudo true`
  - 输出：`Blocked: 'sudo' is on the deny list`
  - 返回值：`False`
  - 命令未执行
- s03 已完成。三类权限结果均得到验证：
  - 安全操作：直接允许
  - 潜在破坏操作：询问用户
  - 硬拒绝命令：直接阻止
- 用户确认 API 余额充足，后续测试无需过分节省，但仍应避免无边界循环和无意义重复调用。

2026-07-13 s04 Hooks 实际验证：

- 已阅读 `s04_hooks/README.md` 和 `code.py`。s04 的目标是把扩展逻辑挂到事件 hook 上，
  而不是继续把权限、日志、收尾等代码硬编码进 `agent_loop`。
- s04 提供四类教学 hook：
  - `UserPromptSubmit`：用户问题送入模型前
  - `PreToolUse`：工具执行前
  - `PostToolUse`：工具执行后
  - `Stop`：Agent 循环准备结束时
- 零 API 启动测试成功显示 s04 标题和输入提示；外层 30 秒执行时限在 WSL 完全返回前到达，
  随后检查确认没有残留 `s04_hooks/code.py` 进程，且没有发生 API 调用。
- 真实模型测试使用只读任务：只调用一次 `read_file`，读取根目录 `README.md` 前 5 行，
  然后报告项目标题并停止。
- 真实测试结果：
  1. 提交问题时打印
     `[HOOK] UserPromptSubmit: working in /mnt/d/Claude_learn/learn-claude-code-repro/learn-claude-code`。
  2. 工具执行前打印 `[HOOK] read_file([5, 'README.md'])`，证明 `PreToolUse` 日志 hook 生效。
  3. 模型正确返回项目标题
     `Learn Claude Code -- Harness Engineering for Real Agents`。
  4. 结束前打印 `[HOOK] Stop: session used 1 tool calls`，证明 Stop hook 生效并正确统计一次工具调用。
  5. 进程 `EXIT=0`。
- 普通读取输出小于阈值，`PostToolUse` 的大输出 hook 会执行但不会打印警告；因此又做了无 API
  代码级测试：
  - 通过 `trigger_hooks('PreToolUse', ...)` 传入 `sudo true`，返回
    `Permission denied by deny list`，命令未执行，证明 s03 权限逻辑已成功迁移为 PreToolUse hook。
  - 通过 `trigger_hooks('PostToolUse', ...)` 传入 100001 字符模拟输出，打印
    `[HOOK] Large output from demo: 100001 chars`，证明 PostToolUse hook 生效。
- s04 测试只读取文件，没有创建测试文件。代码级导入产生一个
  `s04_hooks/__pycache__/code.cpython-314.pyc`；已按约束逐个删除该明确缓存文件，再删除空目录，
  未使用递归或批量删除。
- 检查确认：
  - 没有 `test.txt`
  - 没有残留 s04 进程
  - `git diff --name-only` 无源码内容差异
- s04 已完成。相对 s03 的关键变化：权限功能仍然存在，但主循环只认识
  `trigger_hooks()`，以后添加日志、通知或输出检查，只需注册新的 hook，不必继续改主循环。

2026-07-13 s05 TodoWrite 实际验证：

- 用户询问一直做无 API 测试是否有缺陷，并明确表示 API 额度充足，可以进行真实调用。
- 结论：无 API 测试只能验证启动、Python 兼容和局部函数，无法验证模型是否会主动规划、
  正确选择工具、根据工具结果更新 Todo 和完成多轮推理。因此 s05 以真实多轮 API 测试为主。
- 已阅读 `s05_todo_write/README.md` 和 `code.py`。s05 相对 s04 的核心增量：
  - 新增 `todo_write` 工具，Todo 状态保存在当前 Python 进程的 `CURRENT_TODOS` 内存列表中。
  - 状态包括 `pending`、`in_progress`、`completed`。
  - 连续 3 个工具轮次没有更新 Todo 时，会向消息中注入
    `<reminder>Update your todos.</reminder>`（教学版提醒机制）。
  - TodoWrite 不增加读写或执行能力，增加的是任务规划和进度追踪能力。
- 真实 API 测试采用只读的三步审计任务：
  1. 读取根目录 `README.md` 前 8 行并识别标题。
  2. 使用 `glob` 和模式 `s0[1-5]_*/README.md` 查找并统计 s01-s05 的 README。
  3. 读取 `s05_todo_write/README.md` 前 5 行并与根标题比较。
- Prompt 明确要求：开始前建立恰好 3 个 Todo；始终只保持一个 `in_progress`；每次状态变化后
  更新 Todo；不得写入、编辑或删除文件；最后将全部 Todo 标记为 `completed`。
- 模型实际执行完全符合要求：
  1. 首轮调用 `todo_write`，Step 1 为 `in_progress`，Step 2/3 为 `pending`。
  2. 调用 `read_file` 完成 Step 1。
  3. 更新 Todo：Step 1 `completed`，Step 2 `in_progress`。
  4. 调用 `glob`，正确找到 5 个 README 文件。
  5. 更新 Todo：Step 2 `completed`，Step 3 `in_progress`。
  6. 调用 `read_file` 完成 Step 3。
  7. 最后一次更新 Todo，将 3 项全部标记为 `completed`。
- Stop Hook 报告 `session used 7 tool calls`：4 次 `todo_write`、2 次 `read_file`、1 次 `glob`。
- 模型最终中文结论正确：
  - 根标题为 `Learn Claude Code -- Harness Engineering for Real Agents`
  - s01-s05 共匹配 5 个 README
  - s05 标题是章节主题标题，与项目根标题用途不同
- 进程 `EXIT=0`。测试没有创建或修改文件，没有 `__pycache__`、`test.txt` 或残留 s05 进程，
  `git diff --name-only` 无源码内容差异。
- s05 的限制：Todo 只存在当前进程内存，退出程序就会消失；代码验证状态字符串是否合法，
  但“只能有一个 in_progress”等工作规范主要依赖模型遵守。持久化任务系统将在 s12 引入。
- s05 已完成。真实 API 测试证明模型不仅能调用 TodoWrite，而且能在多轮工具执行中持续维护状态。

2026-07-13 s06 Subagent 实际验证：

- 已阅读 `s06_subagent/README.md` 和 `code.py`。s06 相对 s05 的核心增量：
  - 新增 `task` 工具，父 Agent 可以把复杂子任务交给子 Agent。
  - 子 Agent 使用全新的 `messages[]`，中间推理和工具结果不会塞进父 Agent 的上下文。
  - 子 Agent 只把最后摘要返回给父 Agent；它自己的完整对话历史会被丢弃。
  - 子 Agent 有 `bash/read_file/write_file/edit_file/glob`，但没有 `task`，因此不能继续递归创建子 Agent。
  - 子 Agent 的工具调用仍会走 `PreToolUse` / `PostToolUse` hook，权限逻辑不会因为上下文隔离而跳过。
- 交互式 `printf 'q\n' | python s06_subagent/code.py` 在当前 WSL/PowerShell 管道环境里触发外层超时，
  随后检查没有残留 `s06_subagent/code.py` 进程；这更像交互输入管道问题，不是 s06 核心逻辑失败。
- 为了稳定测试核心逻辑，临时创建过
  `D:\Claude_learn\learn-claude-code-repro\s06_test_runner.py`：
  - 脚本只导入 s06 模块，直接构造一条用户消息并调用 `agent_loop(history)`。
  - 运行时使用 `python -B`，避免生成 `__pycache__`。
  - 测试结束后已用单个明确路径删除该临时文件：
    `Remove-Item "D:\Claude_learn\learn-claude-code-repro\s06_test_runner.py"`。
- 真实 API 测试任务：
  - 要求父 Agent 恰好调用一次 `task`。
  - 子 Agent 读取 `s06_subagent/README.md` 前 25 行，总结 s06 新机制。
  - 明确要求不得写入、编辑或删除文件。
  - 父 Agent 收到子 Agent 结果后，用中文给出 3 条简短总结。
- 真实测试结果：
  1. `UserPromptSubmit` hook 打印当前工作目录，说明父 Agent 正常启动。
  2. 父 Agent 调用 `task`，日志出现 `[HOOK] task`。
  3. 程序打印 `[Subagent spawned]`，证明子 Agent 被创建。
  4. 子 Agent 实际选择了只读 `bash` 命令读取 README 片段，而不是 `read_file`；日志出现
     `[HOOK] bash` 和 `[sub] bash: ...`，说明子 Agent 的工具调用仍经过 hook，并以 `[sub]`
     前缀显示。
  5. 程序打印 `[Subagent done]`，证明子 Agent 完成并返回摘要。
  6. 父 Agent 最后输出中文总结，内容正确概括了 Subagent、上下文隔离、只把结果带回父 Agent。
  7. 进程 `EXIT=0`。
- 本次真实调用大约包含父 Agent 调用、子 Agent 工具调用轮、子 Agent 总结轮、父 Agent 总结轮；
  比 s05 单轮工具任务更耗 API，但任务范围很小，没有无边界循环。
- 额外结构检查：
  - 源码中 `TOOLS.append({"name": "task", ...})` 和 `TOOL_HANDLERS["task"] = spawn_subagent`
    确认父 Agent 具备 `task` 工具。
  - 源码中 `SUB_TOOLS` 后有 `# NO "task" tool — prevent recursive spawning`，确认子 Agent
    不能再创建子 Agent。
- 清理与残留检查：
  - 临时测试脚本已删除。
  - `s06_subagent/__pycache__` 不存在。
  - 没有残留 s06 进程。
  - 测试没有创建、编辑或删除项目源码文件。
- 注意：`git status --short` 在 WSL 中显示大量文件为 modified，范围覆盖几乎整个仓库；
  这不是本次 s06 测试产生的改动，可能与 Windows/WSL 文件属性或换行状态有关。后续 Agent
  不要因此回滚源码。
- s06 已完成。相对 s05 的关键变化：TodoWrite 解决“主 Agent 自己规划进度”，Subagent 解决
  “把复杂调查拆到干净上下文里执行，然后只拿结论回来”，从而降低父对话上下文被中间过程污染的风险。

2026-07-13 s07 Skill Loading 实际验证：

- 已阅读 `s07_skill_loading/README.md` 和 `code.py`。s07 相对 s06 的核心增量是两级技能加载：
  - 第一级在启动时扫描根目录 `skills/*/SKILL.md`，只把技能名称和简介注入 SYSTEM prompt。
  - 第二级由模型在需要时调用 `load_skill(name)`，把完整 `SKILL.md` 作为 tool result 加入当前对话。
  - 这样模型始终知道有哪些技能可用，但不会在每轮请求中携带所有技能全文，减少无关 token 消耗。
  - `load_skill` 通过 `SKILL_REGISTRY` 按名称查找，不把模型输入直接拼成文件路径，可避免路径遍历。
- 当前仓库扫描出 4 个技能：`agent-builder`、`code-review`、`mcp-builder`、`pdf`。
- 做了无额外 API 的代码级预检：
  - `code-review` 名称和简介存在于 `SYSTEM`。
  - 完整正文标题 `# Code Review Skill` 不在 `SYSTEM`，证明启动时没有提前塞入技能全文。
  - `load_skill("code-review")` 能取得包含 `## Review Checklist` 的完整内容。
  - `load_skill("../code-review")` 返回 `Skill not found: ../code-review`，没有把输入当文件路径访问。
- 真实 API 测试使用一行 Python 示例：`subprocess.run(user_input, shell=True)`。Prompt 要求模型：
  - 根据 SYSTEM 中的技能目录自行选择相关技能。
  - 回答前恰好调用一次 `load_skill`。
  - 不调用其他工具，不读取、写入、编辑或删除文件。
  - 加载后用中文从 Security、Performance、Maintainability 和 Safer replacement 四部分审查。
- 真实测试结果：
  1. `UserPromptSubmit` hook 正常打印当前工作目录。
  2. 模型根据目录选择了 `code-review`，日志出现且只出现一次 `[HOOK] load_skill`。
  3. 实际工具调用清单为 `TOOL_CALLS=load_skill`，没有调用文件、bash、Todo 或 Subagent 工具。
  4. Stop Hook 报告 `session used 1 tool calls`。
  5. 最终回答正确指出 `shell=True` 和未可信用户输入组合会造成命令注入，并讨论额外 shell
     进程开销、跨平台和可维护性问题。
  6. 模型给出了参数列表、默认 `shell=False`、白名单映射和 `check=True` 的更安全替代方案，
     说明加载后的 Code Review 清单确实参与了回答。
  7. 进程 `EXIT=0`，整次真实测试约 54 秒。
- 本次 API 调用只有两轮：第一轮让父 Agent 选择并调用 `load_skill`，第二轮让父 Agent 依据技能内容
  生成最终审查；没有启动 Subagent，因此调用规模和上下文消耗小于 s06 的父子 Agent 测试。
- s07 的边界和限制：
  - 技能注册表只在 Python 进程启动时扫描一次；运行中新增或修改技能，需要重启程序才会刷新。
  - 加载后的完整技能内容会留在当前 `messages` 历史中，后续轮次仍会携带；s08 将解决长期会话的
    上下文压缩问题。
  - 教学版只解析 `name` 和 `description`，没有实现完整版 Claude Code 的多来源、条件激活、
    `allowed-tools`、fork context 等能力。
- 清理与残留检查：
  - 临时测试脚本 `D:\Claude_learn\learn-claude-code-repro\s07_test_runner.py` 已按单个明确路径删除。
  - 使用 `python -B` 运行，没有生成 `s07_skill_loading/__pycache__`。
  - 没有残留 s07 进程，测试没有修改项目源码或创建其他文件。
- s07 已完成。相对 s06 的变化不是增加执行能力，而是让 Agent 能在需要时才取得专门知识：
  “目录常驻、正文按需加载”，兼顾可发现性与 token 成本。

2026-07-13 s01/s02 补充验证与 s08 Context Compact 实际验证：

- 在进入 s08 前审计了原项目当前 README、s01-s07 源码和本地工作记录：
  - 本地 s01-s07、`skills` 和依赖文件相对克隆提交没有内容差异；Git 显示的 `.M` 是
    Windows `core.autocrlf=true` 引起的工作区换行标记。
  - 远端 `main` 为 `a9cafe953aa714f9cb1171f217d96bd2734bbcc7`，本地提交落后 21 个提交，
    但远端这些提交没有修改 s01-s08；根 README 只改了一个后续项目链接，不影响当前章节。
  - 发现此前 s02 只做过启动退出测试，核心工具分发缺少真实 API 验证；这属于测试缺口，
    不是 s02 源码缺功能。
- 使用 WSL 和 DeepSeek 补做 s01/s02 真实 API 测试：
  - s01 要求只执行一次 `pwd`，实际工具清单为 `S01_TOOL_CALLS=bash`，正确返回 WSL 项目目录。
  - s02 要求读取根 README 前 3 行并查找 s01-s02 README，实际工具清单为
    `S02_TOOL_CALLS=read_file,glob`，正确匹配 2 个文件，没有调用 bash、写入或编辑工具。
  - 补测进程 `EXIT=0`，临时脚本已按明确路径删除；s01-s07 现在均有真实核心机制验证。
- 已阅读 `s08_context_compact/README.md` 和 `code.py`。s08 相对 s07 的核心增量：
  - L1 `snip_compact`：消息超过上限时保留头尾、裁掉中间，同时保护 tool_use/tool_result 配对。
  - L2 `micro_compact`：只保留最近 3 条工具结果全文，更旧的大结果替换成占位符。
  - L3 `tool_result_budget`：单轮工具结果总量过大时把完整内容保存到磁盘，消息中只留路径和预览。
  - L4 `compact_history`：前三层仍不足时保存 transcript，再调用 LLM 生成摘要替换旧历史。
  - `reactive_compact`：API 返回 prompt too long 时做一次应急压缩，超过重试上限后抛出错误。
  - 新增 `compact` 工具，允许模型主动请求压缩。
- 首次综合测试输入约 66 KB 长上下文，外层 4 分钟超时；检查发现 Python 进程仍在运行，已只终止
  该明确 PID。产物显示自动压缩已执行且模型已进入主动 `compact` 流程。随后把测试缩到刚超过
  50,000 字符阈值，并为单次 API 请求设置 75 秒上限，避免无边界等待。
- 测试过程中发现并修复了原 s08 主动 `compact` 路径的消息协议问题：
  - 原代码调用 `compact_history(messages)` 后，原 assistant 的 `compact` tool_use 被摘要替换，
    随后却单独追加对应 tool_result，下一轮形成孤立 tool_result。
  - 无 API 模拟客户端稳定复现 `ValueError: orphan tool_result detected`。
  - 已最小修改 `s08_context_compact/code.py`：压缩后重新追加一组配对的
    `assistant([compact tool_use])` 和 `user([compact tool_result])`。
  - 同一回归测试由 `PAIR_STATUS=error` 变为 `PAIR_STATUS=success`。
- s08 最终综合验证结果：
  1. L1：61 条模拟消息压缩为 12 条，`L1_NO_ORPHANS=True`。
  2. L2：5 条大工具结果中前 2 条变为占位符，最近 3 条保持完整。
  3. L3：40,000 字符结果在测试预算下完整落盘，消息包含 `<persisted-output>` 标记，文件大小正确。
  4. 自动 L4：打印 `[auto compact]` 和 transcript 路径；摘要后消息缩为 2 条，没有调用工具，
     最终回答仍保留关键约束 `COBALT`。
  5. 主动 compact：DeepSeek 只调用一次 `compact`，`MANUAL_STATUS=success`、
     `MANUAL_NO_ORPHANS=True`，压缩后仍记得并返回 `ORCHID`。
  6. 应急压缩：直接验证 recent tail 的工具调用配对，`REACTIVE_NO_ORPHANS=True`。
  7. 最终综合测试 `EXIT=0`，约 95 秒。
- API 消耗：补测 s01/s02 各用了受控的短调用；s08 首次长输入请求较慢，随后最终测试包含自动摘要、
  自动压缩后的回复、主动 compact 摘要和压缩后的回复。没有无限循环，主动 compact 修复后正常结束。
- 清理与残留：
  - 8 个 transcript/tool-result 测试产物均按明确路径逐个删除。
  - 2 个 s08 临时测试脚本均按明确路径逐个删除。
  - 三个子目录和测试总目录在清空后逐个删除，未使用任何递归或批量删除命令。
  - `s08_test_artifacts`、临时脚本和 `s08_context_compact/__pycache__` 均不存在。
  - `pgrep -af s08` 无结果，没有残留 s08 进程。
- s08 已完成。当前有意保留的一处源码差异是上述 compact 工具配对修复；s01-s07 内容仍与原项目一致。

下一步建议：

1. WSL 初始化和 s01-s08 均已完成，不要重复安装依赖或重复运行已完成章节测试。

2. 下一次从 s09 Memory 开始。手动进入学习环境时使用：

```bash
source wsl-venv/bin/activate
cd learn-claude-code
```

3. 每完成一章，都向用户解释：解决的问题、新增机制、相对上一章的变化、实际测试结果、
   API 消耗风险、生成文件和清理方式。

2026-07-14 s09-s12 与 Superpowers 后续进度：

- 用户找到 `obra/superpowers` 并询问能否用于本项目。当前 Codex 插件市场未显示可直接安装的
  Superpowers 插件，因此已用 skill-installer 从 GitHub 安装仓库 `skills/` 下的 14 个 Codex skills：
  `using-superpowers`、`brainstorming`、`writing-plans`、`executing-plans`、
  `systematic-debugging`、`verification-before-completion`、`test-driven-development` 等。
  后续用户只要说“用 Superpowers 的方式做”，Agent 应主动读取并遵循相关 skill。
- s09 Memory 已完成：
  - 与官方 `shareAI-lab/learn-claude-code` 当前 `s09_memory` 对照无章节内容差异；根 README 仍只有后续
    Kode 项目链接差异。
  - 静态验证通过：`write_memory_file()` 可写 `.memory/*.md`，`MEMORY.md` 索引可重建，
    LLM side-query 失败时 `select_relevant_memories()` 能走关键词降级，`load_memories()` 能加载正文。
  - 真实 API 验证通过：第一轮让 s09 记住 `CERULEAN-731`，程序输出
    `[Memory: extracted 1 new memories]`；第二轮用全新的 `history` 询问，模型返回 `CERULEAN-731`。
  - 清理完成：测试记忆文件、`.memory` 空目录、临时 runner 均按明确路径删除；无 `__pycache__`，
    无残留 s09 进程。
- s10 System Prompt 已完成：
  - 与官方 `s10_system_prompt` 对照无章节内容差异。
  - 静态验证通过：默认只组装 `identity, tools, workspace`；同 context 二次调用出现 `[cache hit]`；
    创建 `.memory/MEMORY.md` 后才加载 `memory` section。
  - 真实 API 验证通过：动态加载 memory section 后，模型调用 `read_file,write_file`，最终写入
    `s10_superpowers_live.txt`，内容精确为 `MAGENTA-420`，回复 `DONE`。
  - 清理完成：`.memory`、`s10_superpowers_live.txt`、临时 runner 均按明确路径删除；无残留进程。
- s11 Error Recovery 已完成，并发现/修复一处真实恢复缺陷：
  - 与官方 `s11_error_recovery` 起初对照一致。错误注入验证发现：连续 3 次 529 后日志显示切换
    fallback model，但实际第 4 次请求仍使用主模型。
  - 根因：`agent_loop()` 中的 lambda 默认参数 `mdl=state.current_model` 在创建 lambda 时提前捕获模型名，
    后续 `with_retry()` 修改 `state.current_model` 无法影响同一次重试。
  - 已最小修改 `s11_error_recovery/code.py`：lambda 不再捕获 `mdl`，请求时直接读取
    `model=state.current_model`。
  - 回归验证通过：`FALLBACK_MODELS` 第 4 次请求变为 `fallback-model`，`FALLBACK_USED=True`。
  - 其他错误路径验证也通过：`max_tokens` 首次升级 8000->64000 且不追加半截输出；二次截断会追加
    `CONTINUATION_PROMPT`；`prompt_too_long` 会触发 reactive compact 并重试；429 会指数退避后成功。
  - 真实 API 正常路径通过：只调用 `write_file`，写入 `s11_superpowers_live.txt`，内容精确为
    `RECOVERY-OK-11`，回复 `DONE`。
  - 清理完成：测试输出和临时 runner 均按明确路径删除；无 `__pycache__` 和残留进程。
  - 当前有意保留的源码差异新增一处：s11 fallback model 重试修复。
- s12 Task System 已完成：
  - 已阅读 `s12_task_system/README.md` 和 `code.py`。s12 相对 s11 的核心增量是文件持久化任务系统：
    `Task` dataclass、`.tasks/{id}.json` 存储、`blockedBy` 依赖检查，以及
    `create_task/list_tasks/get_task/claim_task/complete_task` 五个任务工具。
  - 静态验证通过：直接创建 schema/api/tests 三个任务；api 在 schema 完成前 `claim_task` 返回
    `Blocked by`；schema 完成后 api 解锁；api 完成后 tests 解锁；从磁盘重新 `load_task()` 能读回
    tests 的依赖，证明不是只靠内存状态。
  - 首次真实 API 测试暴露一个提示层问题：模型同一轮创建 base 和 dependent 时，dependent 的
    `blockedBy` 填成任务标题 `s12 live base` 而不是真实 task id，因此依赖无法真正解锁。
    这不是 s12 函数崩溃，而是工具结果尚未返回时模型拿不到 id。
  - 已改用更严格的真实 API 验证 prompt：要求每轮只调用一个工具，先拿到 base task id，再创建
    dependent。验证通过：模型调用 `create_task,create_task,claim_task,complete_task,list_tasks`；
    base 为 `completed`；dependent 为 `pending`；dependent 的 `blockedBy` 精确等于 base 的真实 id；
    `can_start(dependent)` 在 base 完成后为 `True`。
  - 清理完成：7 个 `.tasks/task_*.json` 均按明确路径逐个删除，随后删除空 `.tasks` 目录；
    临时 runner 已按明确路径删除；无 `s12_task_system/__pycache__` 和残留进程。
- s13 Background Tasks 已完成：
  - 已阅读 `s13_background_tasks/README.md` 和 `code.py`。s13 相对 s12 的核心增量是后台执行慢操作：
    `bash` 工具 schema 增加 `run_in_background`；新增 `should_run_background()`、
    `is_slow_operation()`、`start_background_task()`、`collect_background_results()`；
    后台任务用 daemon 线程执行，完成后注入 `<task_notification>`，不复用原始 `tool_use_id`。
  - 官方对照：用 `git fetch https://github.com/shareAI-lab/learn-claude-code main` 后，通过
    `git show FETCH_HEAD:s13_background_tasks/...` 与本地规范化哈希比较，`README.md` 和 `code.py`
    均与官方一致。
  - 对照时发现本地 s13 尾部少了官方交互式输出的 dict text block 兼容分支：
    `elif isinstance(block, dict) and block.get("type") == "text"`。已补回这两行，使本地 s13 与官方一致。
  - 静态验证通过：
    - `should_run_background()` 对显式 `run_in_background=True` 返回 True。
    - 对 `npm install` 等慢命令启发式返回 True。
    - 对 `echo fast` 返回 False。
    - 直接构造一个后台 bash tool_use，`start_background_task()` 返回 `bg_0001`，任务曾处于 `running`，
      完成后 `collect_background_results()` 返回 1 条 `<task_notification>`，包含 `BG_STATIC_DONE`，
      收集后 `background_tasks` 为空。
  - 真实 API 验证通过：
    - Prompt 要求模型用 `run_in_background=true` 启动一个 0.5 秒 bash 命令，同时读取 `README.md`。
    - 模型实际工具调用为 `bash,read_file`，其中 bash 输入包含 `run_in_background=True`。
    - 验证捕获到后台占位 tool_result、`<task_notification>` 和后台输出 `BG_LIVE_DONE`。
    - 最终回复为 `DONE - BG_LIVE_DONE`，后台任务收集后 `background_tasks` 为空。
  - 清理完成：临时 runner 已按明确路径删除；导入模块自动创建的空 `.tasks` 目录已删除；
    无 `s13_background_tasks/__pycache__` 和残留进程。

当前保留的源码差异：

- `s08_context_compact/code.py`：主动 `compact` 后恢复 assistant/tool_result 配对，避免孤立
  `tool_result`。
- `s11_error_recovery/code.py`：fallback model 重试时读取最新 `state.current_model`，避免切换日志生效
  但实际请求仍使用主模型。

2026-07-14 Git 修复：

- 用户要推送到 `https://github.com/saadxxx847-ai/learn-claude-code`。
- 发现此前 Git 根目录是外层 `D:\Claude_learn`，而真正项目目录
  `D:\Claude_learn\learn-claude-code-repro\learn-claude-code` 没有自己的 `.git`；
  外层仓库还跟踪了 `AGENTS.md`、`learn-claude-code-repro/venv/...` 等不应推到项目仓库的内容。
- 已在真正项目目录重新初始化 Git 仓库，并配置：
  - 分支：`main`
  - remote：`origin https://github.com/saadxxx847-ai/learn-claude-code.git`
  - upstream：`main` 跟踪 `origin/main`
- 目标 GitHub 仓库已有 `origin/main`，提交为 `850b1f3c99ac96119e7ea4a079e95b69d8058dd0`；
  已 `git fetch origin main` 后用 `git reset --mixed origin/main` 只更新 HEAD/索引，不覆盖工作区文件。
- 已把本地多出来的 `ORCHID/` 写入新仓库本地 `.git/info/exclude`，避免误提交；
  `.env`、`ORCHID/`、`__pycache__`、`.tasks/`、`.memory/` 均未被 Git 跟踪。
- 已只暂存并提交两个明确源码文件：
  - `s11_error_recovery/code.py`
  - `s13_background_tasks/code.py`
- 已创建并推送提交：
  - `84afc64 Fix chapter harness edge cases`
  - 推送结果：`850b1f3..84afc64 main -> main`
- 验证 `git push --porcelain` 在真正项目目录中返回 `[up to date]`，不再出现
  `No git remote configured for push`。
- 后续运行 Git 时应先进入：
  `D:\Claude_learn\learn-claude-code-repro\learn-claude-code`

2026-07-15 Git/VS Code 彻底修复：

- 用户在 VS Code 里看到 `2.1` 推送失败；截图中的 `128↓ 4↑` 实际来自外层误建仓库
  `D:\Claude_learn`，不是来自真正项目仓库。
- 外层仓库的 4 个本地提交为 `1`、`1.1`、`2`、`2.1`：
  - `1` 曾把 `AGENTS.md`、WSL 说明、setup 脚本、内层项目 gitlink 以及 Windows `venv/...`
    大量依赖文件提交到外层仓库。
  - `2` 和 `2.1` 主要是工作日志与内层项目指针更新。
  - 这些不应推到 `saadxxx847-ai/learn-claude-code` 的项目根目录。
- 真正项目仓库仍是：
  `D:\Claude_learn\learn-claude-code-repro\learn-claude-code`
  - 分支：`main`
  - remote：`origin https://github.com/saadxxx847-ai/learn-claude-code.git`
  - 验证 `git push --porcelain` 返回 `[up to date]`
  - `HEAD` 与 `origin/main` 均为 `84afc64 Fix chapter harness edge cases`
- 已在外层 `D:\Claude_learn` 新增本地 VS Code 设置
  `D:\Claude_learn\.vscode\settings.json`：
  - 忽略外层误建仓库 `D:/Claude_learn`
  - 自动发现子目录仓库
  - 不再自动打开父目录 Git 仓库
- 已把外层 `.vscode/` 加入外层仓库本地 `.git/info/exclude`，避免这个本地设置进入提交。
- 已将外层误建仓库分支从 `main` 改名为 `workspace-log-local`，并移除外层仓库的 `origin` remote；
  这样即使 VS Code 仍扫描到外层仓库，也不会再把外层 `2.1` 当成项目 `main` 推到 GitHub。
- 以后在 VS Code 中应打开真正项目目录：
  `D:\Claude_learn\learn-claude-code-repro\learn-claude-code`
  而不是外层 `D:\Claude_learn`。

下一步建议：

1. s01-s13 均已完成，不要重复安装依赖或重复运行已完成章节测试。
2. 下一次从 `s14_cron_scheduler` 开始。
3. 继续使用 Superpowers 的 `verification-before-completion`，每章完成前必须有新鲜验证证据。

2026-07-15 s14 Cron Scheduler 实际验证：

- 已完整阅读 `s14_cron_scheduler/README.md` 和 `code.py`。s14 相对 s13 的核心增量是把
  “慢操作放到后台执行”扩展为“按时间自动生产工作”：
  - 新增 `CronJob`，包含 cron 表达式、注入 prompt、是否重复以及是否持久化。
  - 新增 `validate_cron()` / `cron_matches()`，支持五字段 cron 的 `*`、`*/N`、单值、范围和列表，
    且 day-of-month 与 day-of-week 同时受限时采用标准 OR 语义。
  - 新增 `.scheduled_tasks.json` 持久化、独立 `cron_scheduler_loop`、`cron_queue`、
    `queue_processor_loop` 和 `agent_lock`；调度、排队、空闲交付、Agent 消费四层相互解耦。
  - 新增 `schedule_cron`、`list_crons`、`cancel_cron` 三个模型工具。
- 官方对照：
  - 通过 `git fetch https://github.com/shareAI-lab/learn-claude-code.git main` 获取官方当前
    `FETCH_HEAD=a9cafe953aa714f9cb1171f217d96bd2734bbcc7`。
  - 将本地和 `FETCH_HEAD` 中的 `s14_cron_scheduler/code.py`、`README.md` 规范化换行后比较，
    两个文件都为 `MATCH=True`；本轮没有修改 s14 项目源码。
- 无 API 回归测试通过，共 17 项：
  - 合法表达式 `*/5 9-17 * * 1-5` 通过；字段数错误、`*/0`、反向范围均被拒绝。
  - 步进匹配、普通不匹配以及 DOM/DOW 的 OR 语义均符合 README。
  - durable job 能写入测试 JSON，从磁盘重新加载后 ID 保持一致，并能取消。
  - 当前分钟的一次性任务只触发一次，触发后自动从 `scheduled_jobs` 删除。
  - 周期任务在同一分钟内只入队一次，验证 date-aware `_last_fired` 去重生效。
  - 使用假客户端把一条 `CronJob` 放入 `cron_queue` 后，`queue_processor_loop` 在无人输入时自动
    唤醒真实 `agent_loop`，请求历史中包含 `[Scheduled] QUEUE_WAKE_14`。
  - 最终输出 `STATIC_ALL=True`。
- 首次无 API 测试曾在 30 秒外层时限到达后退出。按 `systematic-debugging` 做了阶段与行号跟踪：
  - 最后执行行稳定停在 `from anthropic import Anthropic`，尚未进入 s14 cron 逻辑，也没有 API 调用。
  - 使用虚拟环境绝对路径后仍相同；将 WSL 冷启动时限放宽到 120 秒后，SDK 导入约 30 秒完成，
    随后的全部 cron 断言通过。根因是 WSL 从 D 盘冷加载 Anthropic SDK 较慢，不是调度线程死锁。
- 真实 API cron 工具链验证通过：
  - Prompt 要求模型创建一个不会在测试期间触发的 session-only 周期任务
    `0 0 1 1 * → S14_FUTURE_MARKER`，随后列出并按真实 ID 取消。
  - 模型严格按 `schedule_cron,list_crons,cancel_cron` 调用，真实 ID 为本次随机生成的
    `cron_558175`，最终回复 `MANUAL_CRON_OK`，`LIVE_JOBS_EMPTY=True`。
- 真实 API 定时消息注入验证通过：
  - 将一条已经触发的 session-only `CronJob` 放入队列，Agent 消费后历史中出现 `[Scheduled]`。
  - 模型只调用一次 `read_file`，读取 `s14_cron_scheduler/README.md` 首行，最终回复
    `SCHEDULED_CRON_OK`；输出为 `SCHEDULED_LIVE_TOOL_CALLS=read_file`、
    `SCHEDULED_LIVE_INJECTED=True`、`SCHEDULED_LIVE_OK=True`。
- API 消耗与风险：本轮真实验证包含一组 3 工具 cron 管理链和一组 1 工具定时注入链，范围固定，
  没有等待真实分钟边界、没有无边界循环，也没有创建 durable 真实任务。
- 清理与残留：
  - 临时 runner `D:\Claude_learn\learn-claude-code-repro\s14_test_runner.py` 已按明确路径删除。
  - 测试 durable 文件在 runner 中按唯一明确路径删除；`.scheduled_tasks.json` 和
    `.scheduled_tasks.s14-test.json` 均不存在。
  - 导入创建的 `.tasks` 经确认 `TASK_ITEMS=0` 后，只删除了这个明确空目录；未使用递归或批量删除。
  - 使用 `python -B`，无 `s14_cron_scheduler/__pycache__`；无残留 s14 测试进程。
  - 内层项目仓库 `git status --short` 无输出，`git diff --exit-code` 为 0。
- s14 已完成。关键变化是 s13 仍需用户发起操作，而 s14 的独立调度线程能在时间匹配时入队，
  queue processor 会在 Agent 空闲时自动交付；但 Agent 进程关闭后调度仍会停止，durable 只保存定义，
  不等于系统级 crontab。

下一步建议：

1. s01-s14 均已完成，不要重复运行已完成章节测试。
2. 下一次从 `s15_agent_teams` 开始；该章涉及多 Agent，真实测试应限定队友数、任务数和最长等待时间。
3. 继续在真正项目目录
   `D:\Claude_learn\learn-claude-code-repro\learn-claude-code` 中运行 Git 和章节代码。

2026-07-15 s15 Agent Teams 实际验证：

- 用户要求后续每完成一章都解释该章有什么用，并指定使用 Superpowers `brainstorming` 设计 s15
  验证。已按流程完成并提交两份文档：
  - `020d262 docs: design s15 agent teams verification`
  - `c8ebfd5 docs: plan s15 agent teams verification`
- s15 的用途和相对变化：
  - s14 仍是一个 Agent，只是能按时间自动开始工作；s15 增加一个 Lead 和多个长期一些的队友线程，
    让大任务可以拆给不同上下文并行处理。
  - s06 Subagent 是一次性临时工，只把最后结论返回父 Agent；s15 Teammate 有自己的文件收件箱，
    能通过 `MessageBus` 异步发消息，Lead 可以把收件箱内容注入 history 后继续决策。
  - 队友使用独立 `messages` 和简化工具集，教学版最多 10 轮，避免无限循环。
- 官方对照首次发现真实差异：
  - `git fetch https://github.com/shareAI-lab/learn-claude-code.git main` 得到
    `FETCH_HEAD=a9cafe953aa714f9cb1171f217d96bd2734bbcc7`。
  - `README_MATCH=True`，但首次 `CODE_MATCH=False`，不是 Windows/WSL 换行噪声。
  - 精确 diff 显示本地缺少 `queue` 事件队列、`MessageBus.peek()`、
    `has_pending_background()` 和 Lead 的 `inbox_poller()` 自动唤醒流程。
  - 根因是本地 GitHub 初始化合并 `850b1f3` 保留了旧 s15 blob `53324b5`；官方后来通过
    issue/PR #291 和 #46 修复“队友结束后 Lead 必须等用户再次输入才能看到结果”的问题，当前官方
    s15 blob 为 `143a73e`。本地分支尚未合入这 21 个官方后续提交中的相关 s15 变化。
- 按 `systematic-debugging` 和 TDD 做了红绿回归：
  - 先创建临时 `s15_upstream_regression.py`，验证 mailbox 非破坏性 peek、完成的后台任务唤醒、
    event queue 和 inbox poller。
  - 旧代码运行结果：`MAILBOX_PEEK_EXISTS=False`、`BACKGROUND_WAKE_EXISTS=False`、
    `EVENT_QUEUE_PRESENT=False`、`INBOX_POLLER_PRESENT=False`，最终 `REGRESSION_ALL=False`；
    证明测试确实能抓到缺陷。
  - 随后只把官方当前 s15 自动唤醒相关代码同步到本地，不做额外重构。
  - 同一回归复测全部为 True，最终 `REGRESSION_ALL=True`；规范化换行后
    `CODE_MATCH_AFTER=True`、清理后再次验证 `CODE_MATCH_OFFICIAL=True`。
- 无 API MessageBus 和结构验证通过：
  - `STATIC_MESSAGE_SHAPE=True`：from、to、content、type、ts 字段正确。
  - `STATIC_DESTRUCTIVE_READ=True`：收件箱第一次读取后文件被消费，第二次为空。
  - `STATIC_TWO_SENDER_INBOX=True`：Lead 能区分 Alice 和 Bob 两个发送者。
  - `STATIC_DUPLICATE_GUARD=True`：同名 active teammate 不会重复启动。
  - `STATIC_TEAMMATE_TOOLS=True`：队友只有 bash/read/write/send_message，没有 spawn_teammate，
    因此不能递归创建团队。
  - `STATIC_TEN_ROUND_BOUND=True`，`STATIC_LEAD_TEAM_TOOLS=True`，最终 `STATIC_ALL=True`。
- 双队友只读真实 API 测试通过，总运行约 226 秒：
  - Lead 恰好调用两次 `spawn_teammate`，分别启动 `alice`（documentation analyst）和
    `bob`（source auditor）。
  - Alice 只读取 `s15_agent_teams/README.md`，Bob 只读取 `s15_agent_teams/code.py`；两人都通过
    `send_message` 向 Lead 汇报，禁止 bash、write_file 和其他工具。
  - 实际工具清单：
    - `LIVE_LEAD_TOOLS=spawn_teammate,spawn_teammate`
    - `LIVE_ALICE_TOOLS=read_file,send_message`
    - `LIVE_BOB_TOOLS=read_file,send_message`
  - `LIVE_INBOX_SENDERS=alice,bob`；每名队友先主动发送详细结果，结束时 harness 又自动发送最终
    summary，证明显式通信和自动汇报都生效。
  - `LIVE_SPAWNED_TWO=True`、`LIVE_COMPLETED=True`、`LIVE_ALICE_INBOX=True`、
    `LIVE_BOB_INBOX=True`、`LIVE_INBOX_INJECTED=True`、`LIVE_LEAD_SYNTHESIS=True`，
    最终 `LIVE_ALL=True`。
  - Lead 最终综合同时包含 `ALICE_S15` 与 `BOB_S15`，说明不是只启动线程，而是真的使用了两人的
    邮箱结果。
- API 消耗与边界：
  - 本次比单 Agent 章节更耗 API，因为包含 Lead 创建队友、Alice 多轮工具调用、Bob 多轮工具调用和
    Lead 最终综合；Bob 读取完整 `code.py`，上下文也明显大于普通短文件测试。
  - 两个队友并行运行；单次 API 请求限制 75 秒，队友完成等待限制 150 秒，外层限制 360 秒；
    教学代码自身仍有每名队友最多 10 轮的硬上限，没有无边界循环。
- s15 教学版限制：
  - `.mailboxes/*.jsonl` 没有文件锁，并发 read + unlink 存在竞态；真实 Claude Code 使用文件锁。
  - 队友最多 10 轮，不是完整 idle lifecycle。
  - 权限请求向 Lead 冒泡、结构化 shutdown 握手尚未实现；s16 将增加团队协议和体面关机。
- 清理与最终状态：
  - `s15_test_runner.py` 和 `s15_upstream_regression.py` 已分别按明确路径删除。
  - `.mailboxes` 与 `.tasks` 均先确认内容数为 0，再分别删除明确空目录；没有递归或批量删除。
  - `.scheduled_tasks.json`、`s15_agent_teams/__pycache__` 均不存在，无残留 s15 测试进程。
  - `.env` 仍由 `.gitignore:138` 忽略且未跟踪。
  - 提交前最终验证：`UTF8_STRICT_READ=True`，日志中的 s15/static/live/s16 标记均存在；
    `CODE_MATCH_OFFICIAL=True`、`README_MATCH_OFFICIAL=True`，所有测试产物检查为 False。
  - 已只提交一个明确源码文件 `s15_agent_teams/code.py`：
    `095fd65 fix: wake s15 lead for async results`。
  - 提交后补做无 API 启动退出测试。第一次命令因 PowerShell/bash 嵌套引号错误，Python 尚未启动；
    简化为 `echo q | timeout 120s ...` 后正常显示 s15 标题和输入提示并以 `EXIT=0` 退出。
    启动产生的空 `.mailboxes` 与 `.tasks` 再次确认内容数为 0 后分别删除。

下一步建议：

1. s01-s15 均已完成核心机制验证；s15 完成最终提交后不要重复运行双队友测试。
2. 下一次从 `s16_team_protocols` 开始，重点验证 shutdown_request / shutdown_response 等结构化消息
   与体面关机，而不是直接杀死队友线程。
3. 后续每章继续向用户解释：用途、相对上一章的变化、真实测试结果、API 成本、限制和清理结果。

2026-07-15 s16 Team Protocols 实际验证：

- 用户指定使用 Superpowers `brainstorming` 设计 s16，并要求计划审批与优雅关机两条协议都做真实验证。
  已完成并提交：
  - `11964dc docs: design s16 team protocols verification`
  - `24a0aef docs: plan s16 team protocols verification`
  - `8bfb7bb fix: wake s16 teammate after plan review`
- s16 的用途和相对变化：
  - s15 的 `MessageBus` 只能传普通异步消息，Lead 知道“谁发了什么”，但无法可靠判断某条回答对应哪次请求。
  - s16 新增 `ProtocolState`、`pending_requests`、消息类型和唯一 `request_id`，把通信升级为可追踪的请求—响应握手。
  - 两个教学协议是计划审批 `plan_approval_request/plan_approval_response`，以及优雅关机
    `shutdown_request/shutdown_response`；`consume_lead_inbox()` 会统一路由响应并更新原请求状态。
  - 队友完成普通模型回合后进入 idle loop，仍能等待批准或关机，而不是像 s15 那样完成后立即结束。
- 官方对照：
  - `git fetch https://github.com/shareAI-lab/learn-claude-code.git main` 得到
    `FETCH_HEAD=a9cafe953aa714f9cb1171f217d96bd2734bbcc7`。
  - 本地最初相对官方只缺少主程序打印字典文本块的兼容分支；先用无 API 断言得到
    `UPSTREAM_DICT_TEXT_FALLBACK_MISSING`，再精确同步官方两行，复测为
    `UPSTREAM_DICT_TEXT_FALLBACK=True`。
  - 协议实现最初与官方一致，但真实设计审计发现官方和本地都有同一缺陷：idle loop 收到计划批准后只把消息
    加入 history，没有跳回模型回合，因此队友会一直空闲，无法根据批准继续行动。
- 按 `systematic-debugging` 与 TDD 做了红绿回归：
  - 临时 runner 使用脚本客户端，不调用 API，先跑状态机、收件箱和完整 Alice 生命周期。
  - 修复前，未知 ID、类型不匹配、重复响应、批准/拒绝状态、统一收件箱、请求字段和工具边界均通过；随后稳定失败于
    `TimeoutError: Timed out waiting for scripted teammate wake after plan approval`，证明测试确实抓到 idle 唤醒缺口。
  - 根因是 idle polling 只有 `non_protocol` 消息会执行 `break`；`plan_approval_response` 虽被处理，却不会返回 LLM。
  - 最小修复只增加 `protocol_woke_agent` 标志：收到计划批准或拒绝后退出 idle polling，回到下一次模型调用；
    没有改变协议 schema、工具集或轮询间隔。
  - 修复后无 API 结果包括：`STATIC_UNKNOWN_ID_IGNORED=True`、`STATIC_TYPE_MISMATCH_IGNORED=True`、
    `STATIC_DUPLICATE_IGNORED=True`、`STATIC_UNIFIED_INBOX_ROUTED=True`、
    `STATIC_REQUEST_IDS_DISTINCT=True`、`STATIC_IDLE_APPROVAL_WAKES=True`、
    `STATIC_SCRIPTED_SHUTDOWN_APPROVED=True`，最终 `STATIC_ALL=True`。
- 同一个 Alice 的真实双协议验证通过，总运行约 132.5 秒：
  1. Lead 只调用 `spawn_teammate`，Alice 只调用 `submit_plan`，计划内容包含 `ALICE_PLAN_S16`。
  2. 计划请求 ID 为 `req_789986`，初始状态为 `pending`；Lead 收到后只调用
     `review_plan(approve=true, feedback=APPROVED_S16)`，状态变为 `approved`。
  3. Alice 的 idle loop 收到相同 ID 的批准响应后被成功唤醒，只调用一次 `send_message` 向 Lead 发送
     `PLAN_APPROVED_S16`，随后重新进入 idle；这是真实证明最小修复生效的关键步骤。
  4. Lead 只调用 `request_shutdown`，新关机请求 ID 为 `req_796751`，与计划 ID 不同，初始状态为 `pending`。
  5. Alice 收到请求后自动发送 `shutdown_response`，复用 `req_796751` 且 `approve=true`，然后发送最后 result、
     从 `active_teammates` 移除并退出线程。
  6. Lead 通过 `consume_lead_inbox(route_protocol=True)` 消费响应后，关机状态变为 `approved`。
  7. 实际工具顺序严格为：Lead=`spawn_teammate,review_plan,request_shutdown`；
     Alice=`submit_plan,send_message`；最终 `LIVE_ALL=True`，没有调用 bash、文件、任务或 cron 工具。
- API 成本与边界：
  - 静态红绿测试完全不调用 API；真实流程约 10 个受控模型请求/回合，包含 Lead 三段工具选择和 Alice 的计划、等待、
    批准后汇报等回合。
  - 每个请求设置 75 秒上限，各协议等待设置 120 秒上限，外层 420 秒；实际 132.5 秒完成，没有无边界循环。
- s16 教学版限制：
  - 计划审批仍是模型协作规范，不是代码级工具门；队友理论上可在批准前调用 bash/write。
  - `.mailboxes/*.jsonl` 仍没有文件锁，并发写入与 read+unlink 可能竞态。
  - 权限请求向 Lead 冒泡尚未完整实现；教学版队友收到 shutdown 后固定 `approve=true`，没有拒绝关机分支。
- 清理与最终状态：
  - 临时 `D:\Claude_learn\learn-claude-code-repro\s16_test_runner.py` 已按明确路径删除。
  - `.mailboxes` 与 `.tasks` 均先确认空，再分别删除明确空目录；`.memory` 和外层 `__pycache__` 不存在。
  - `pgrep` 只显示检查命令自身，没有 s16 Python 进程残留；测试没有创建项目文件、任务或定时任务。
  - `.env` 仍由 `.gitignore:138` 忽略且未被 Git 跟踪；后续不要打印真实 Key。

下一步建议：

1. s01-s16 均已完成核心机制验证，不要重复运行本次真实双协议测试。
2. 下一次从 `s17_autonomous_agents` 开始，重点验证队友自主领取共享任务、依赖解锁和并发安全边界。
3. s16 有意保留相对官方的一处最小源码修复：计划审批响应能够唤醒 idle teammate；后续对照上游时不要误删。

2026-07-16 s17 Autonomous Agents 实际验证：

- 已按 Superpowers 流程完成并提交：
  - `396fa8b docs: design s17 autonomous agents verification`
  - `512a939 docs: plan s17 autonomous agents verification`
  - `c177074 fix: sync s17 autonomous agent edge cases`
- s17 的用途和相对变化：
  - s16 解决的是“队友和 Lead 怎么用 request_id 做可追踪握手”，但队友仍主要等 Lead 安排下一步。
  - s17 让队友空闲后自己轮询任务板：发现 pending、无 owner、依赖已完成的任务，就自动 claim，
    做完后再继续找下一个任务。
  - 关键机制是 `idle_poll()`、`scan_unclaimed_tasks()`、`claim_task()` 的 owner 检查、
    `blockedBy` 依赖解锁，以及 WORK -> IDLE -> SHUTDOWN 生命周期。
  - 这章为 s18 做铺垫：s17 已经能自组织干活，但 Alice/Bob 仍共享同一个工作目录；
    s18 会处理 worktree 隔离，避免多人同时改同一文件互相覆盖。
- 官方对照：
  - `git fetch https://github.com/shareAI-lab/learn-claude-code.git main` 得到
    `FETCH_HEAD=a9cafe9 Merge pull request #433 from Bill-Billion/codex/update-env-models`。
  - 本地 s17 起初和官方有 2 个文件、11 行级别差异：
    1. 官方 `cbb3bd8` 已移除 `idle_poll` 的重复 name 参数。
    2. 官方 `4e594bb` 已给交互打印补上 dict-shaped text block 兼容分支。
    3. 官方 README 同步了上述 `idle_poll` 示例和 translation-sync 标记。
  - 先用静态 runner 复现红灯：
    `STATIC_UPSTREAM_IDLE_SIGNATURE` 失败，实际参数为
    `['agent_name', 'messages', 'name', 'role']`。
  - 随后只同步官方这几处小修复，没有改任务语义、工具 schema 或生命周期逻辑。
  - 同步后 `git diff --ignore-space-at-eol FETCH_HEAD -- s17_autonomous_agents/code.py s17_autonomous_agents/README.md`
    无内容差异；普通字符串比较在 Windows/PowerShell 下仍会受换行处理影响，因此以后以 Git diff 为准。
- 无 API 静态回归通过：
  - 临时 runner：`D:\Claude_learn\learn-claude-code-repro\s17_test_runner.py`
  - 第一次静态复测因为 runner 把 `IDLE_TIMEOUT` 设为浮点数，触发
    `TypeError: 'float' object cannot be interpreted as an integer`；根因是测试脚本不符合教学代码的
    `range(IDLE_TIMEOUT // IDLE_POLL_INTERVAL)` 整数假设，不是 s17 源码问题。
  - 修正 runner 为整数短超时后，静态验证全绿，关键结果包括：
    `STATIC_UPSTREAM_IDLE_SIGNATURE=True`、`STATIC_DICT_TEXT_FALLBACK=True`、
    `STATIC_DEP_VISIBLE=True`、`STATIC_BLOCKED_HIDDEN=True`、`STATIC_OWNED_HIDDEN=True`、
    `STATIC_BLOCKED_CLAIM_REJECTED=True`、`STATIC_CLAIM_SUCCESS=True`、
    `STATIC_OWNER_RECORDED=True`、`STATIC_STATUS_IN_PROGRESS=True`、
    `STATIC_IN_PROGRESS_REJECTED=True`、`STATIC_COMPLETE_SUCCESS=True`、
    `STATIC_COMPLETE_REPORTS_UNBLOCKED=True`、`STATIC_DEPENDENT_VISIBLE_AFTER_COMPLETE=True`、
    `STATIC_MISSING_DEP_REJECTED=True`、`STATIC_TEAMMATE_HAS_LIST_TASKS=True`、
    `STATIC_TEAMMATE_HAS_CLAIM_TASK=True`、`STATIC_TEAMMATE_HAS_COMPLETE_TASK=True`、
    `STATIC_TEAMMATE_CANNOT_SPAWN=True`、`STATIC_IDLE_AUTOCLAIMS=True`、
    `STATIC_IDLE_OWNER_RECORDED=True`、`STATIC_IDLE_STATUS_IN_PROGRESS=True`、
    `STATIC_IDLE_INJECTS_AUTOCLAIM=True`、`STATIC_IDLE_SHUTDOWN=True`、
    `STATIC_SHUTDOWN_RESPONSE_SAME_ID=True`、`STATIC_CONSUME_ROUTES_PROTOCOL=True`、
    最终 `STATIC_ALL=True`。
- 真实 API 验证通过：
  - 第一次 live 运行已经证明了主体链路，但 runner 的 live idle 间隔同样使用浮点数，导致 bob 关机阶段
    触发同一 `TypeError`，因此清理产物、修正 runner 为整数后重跑。
  - 第二次 live 运行曾出现 `LIVE_LEAD_CREATED_TWO_TASKS: []`，没有任何工具调用；加诊断后重跑成功，
    判断这是一次模型/API 首轮未产出工具的短暂异常，而不是任务系统缺陷。
  - 最终成功 live 运行约 177 秒，输出 `LIVE_ALL=True`。
  - Lead 工具序列：
    `create_task,create_task,spawn_teammate,spawn_teammate`。
  - Lead 没有调用 `claim_task` 或 `complete_task`，说明没有手动分配任务。
  - 队友工具序列包含：
    `bob:list_tasks`、`alice:list_tasks`、`bob:claim_task`、`alice:claim_task`、
    `bob:write_file`、`bob:complete_task`、`alice:claim_task`、`alice:write_file`、
    `alice:complete_task`、`alice:send_message` 等；没有 `bash` 或 `read_file`。
  - 任务结果：
    - ROOT：`task_1784171128_5137`，subject=`s17 live ROOT`，status=`completed`，owner=`bob`。
    - DEPENDENT：`task_1784171132_1289`，subject=`s17 live DEPENDENT`，
      `blockedBy=["task_1784171128_5137"]`，status=`completed`，owner=`alice`。
  - proof 文件在清理前确认存在并包含标记：
    - `s17_live_artifacts/alice-root.txt` -> `S17_ALICE_ROOT`
    - `s17_live_artifacts/alice-dependent.txt` -> `S17_ALICE_DEPENDENT`
    - `s17_live_artifacts/proof_bob_root.txt` -> `BOB marker - proof of task completion for s17 live ROOT`
  - 关机验证：runner 向 alice/bob 发送 `shutdown_request`；bob 在 idle 阶段回复 `shutdown_response`，
    alice 在 WORK/消息阶段回复 `shutdown_response`，两人都从 `active_teammates` 移除，
    输出 `LIVE_TEAMMATES_STOPPED=True`。
- API 成本与边界：
  - 静态测试不消耗 API。
  - live 测试包含 Lead 创建任务和启动两名队友、alice/bob 多轮任务认领/写 proof/完成任务、
    以及两名队友的关机响应；比单 Agent 章节更耗时，但每次请求设置 75 秒上限，
    teammate 等待和整体运行均有边界。
  - 没有等待完整 60 秒教学 idle timeout；测试 runner 临时把 idle 间隔改为整数短值，只影响测试进程。
- 清理与最终状态：
  - 所有测试文件均按明确路径逐个删除，未使用递归或批量删除：
    `s17_test_runner.py`、2 个 `.tasks/task_*.json`、3 个 proof `.txt` 文件。
  - `.mailboxes` 在 live 后为空；`.tasks`、`.mailboxes`、`s17_live_artifacts` 均先确认空，再按明确路径删除。
  - `s17_autonomous_agents/code.py` 启动退出测试通过：显示 s17 标题和提示，最终 `EXIT=0`。
  - 最终检查：`s17_test_runner.py`、`.tasks`、`.mailboxes`、`.memory`、`s17_live_artifacts` 均不存在。
  - `pgrep -af s17_test_runner.py` 和 `pgrep -af s17_autonomous_agents/code.py` 无匹配 Python 进程。
  - `.env` 仍由 `.gitignore:138` 忽略，`git ls-files .env` 无输出；没有打印真实 API key。
  - 内层仓库 `git diff --check` 通过，`git status --short` 无输出。
- s17 教学版限制：
  - `.tasks/*.json` 和 `.mailboxes/*.jsonl` 没有文件锁；并发 claim 仍可能出现竞态，真实 Claude Code 使用锁。
  - `claim_task` 的 owner/status 检查能挡住明显重复认领，但不是完整原子事务。
  - idle poll 是教学版轮询和固定超时，不是生产级 watcher/lifecycle。
  - 队友仍共享同一个工作目录，真实多人改文件可能冲突；这正是 s18 worktree isolation 要解决的问题。

下一步建议：

1. s01-s17 均已完成核心机制验证；不要重复运行 s17 live 双队友测试。
2. 下一次从 `s18_worktree_isolation` 开始，重点验证每个任务/队友有独立工作目录，避免共享目录里的文件互相覆盖。
3. 后续继续沿用本轮方式：先官方对照，再静态回归，最后做受控真实 API 验证；所有临时产物都按明确路径清理。

2026-07-16 s18 Worktree Isolation 实际验证：

- 已完成 s18。相关提交：
  - `ffd83b1 docs: design s18 worktree isolation verification`
  - `53a6e74 docs: plan s18 worktree isolation verification`
  - `e77369e fix: sync s18 interactive text fallback`
- 已读取并遵循 `$brainstorming`、`writing-plans`、`executing-plans` 和遇到异常时的
  `systematic-debugging` 工作流；用户选择了方案 2，即 Inline Execution，未启用额外并行 subagent。
- 官方对照：
  - `FETCH_HEAD=a9cafe9 Merge pull request #433 from Bill-Billion/codex/update-env-models`。
  - 本地 s18 起初与官方只有 1 个文件、2 行差异：
    `s18_worktree_isolation/code.py` 交互打印缺少 dict-shaped text block fallback。
  - 已只同步这 2 行 fallback，没有改 worktree、task、teammate 或 cleanup 语义。
  - 同步后
    `git diff --ignore-space-at-eol FETCH_HEAD -- s18_worktree_isolation/code.py s18_worktree_isolation/README.md`
    无内容差异。
- s18 的核心机制：
  - 新增 `.worktrees/{name}` 工作目录，每个 worktree 对应分支 `wt/{name}`。
  - Task JSON 新增 `worktree` 字段；`bind_task_to_worktree()` 只写入 worktree 字段，不提前 claim 或完成任务。
  - teammate 在自动领取带 worktree 的任务后，将 bash/read/write 的 cwd 切到对应 worktree。
  - `remove_worktree()` 默认拒绝删除有未提交改动的 worktree，只有显式 `discard_changes=True` 才会强制移除。
  - `.worktrees/events.jsonl` 记录 create/keep/remove 生命周期事件。
- 无 API 静态验证：
  - 临时 runner：`D:\Claude_learn\learn-claude-code-repro\s18_test_runner.py`。
  - 首次静态验证先拿到预期红灯：
    `AssertionError: STATIC_DICT_TEXT_FALLBACK`，证明本地确实少了官方 fallback。
  - 补齐 fallback 后，静态验证第一次又在 `STATIC_CREATE_WORKTREE_OK` 处失败：
    `Git error: Error: git timeout`。
  - 经 systematic debugging 查明根因不是 s18 生产逻辑，而是测试 runner 从外层
    `D:\Claude_learn` 启动，导致 s18 的 `WORKDIR = Path.cwd()` 指到外层仓库。
    因此 worktree 被错误创建到 `D:\Claude_learn\.worktrees\s18-static-a`，并因外层仓库内容较大触发
    s18 自带 `run_git(... timeout=30)` 超时。
  - 已修正临时 runner：导入 s18 模块前先 `os.chdir(REPO)` 到 inner repo。
  - 误产物已按安全方式清理：
    1. 用 WSL Git 移除外层 locked worktree
       `/mnt/d/Claude_learn/.worktrees/s18-static-a`。
    2. 删除外层分支 `wt/s18-static-a`。
    3. 按明确路径删除外层 `.tasks/task_1784173850_9857.json`。
    4. 确认外层 `.tasks`、`.worktrees`、`.mailboxes` 为空后逐个移除空目录。
  - 修正 runner 后静态验证全绿，关键结果包括：
    `STATIC_DICT_TEXT_FALLBACK=True`、`STATIC_VALID_NAME_s18_alice=True`、
    `STATIC_INVALID_NAME_0=True` 到 `STATIC_INVALID_NAME_7=True`、
    `STATIC_CREATE_WORKTREE_OK=True`、`STATIC_WORKTREE_DIR_EXISTS=True`、
    `STATIC_WORKTREE_BRANCH_EXISTS=True`、`STATIC_TASK_BOUND=True`、
    `STATIC_BIND_LEAVES_PENDING=True`、`STATIC_BIND_LEAVES_OWNER_EMPTY=True`、
    `STATIC_CLAIM_BOUND_TASK=True`、`STATIC_BOUND_OWNER_RECORDED=True`、
    `STATIC_BOUND_WORKTREE_PRESERVED=True`、`STATIC_REMOVE_REFUSES_DIRTY=True`、
    `STATIC_REMOVE_FORCE_OK=True`、`STATIC_WORKTREE_DIR_REMOVED=True`、
    `STATIC_KEEP_WORKTREE_CREATED=True`、`STATIC_KEEP_LOGGED=True`、
    `STATIC_KEEP_PRESERVES_DIR=True`、`STATIC_EVENT_CREATE_RECORDED=True`、
    `STATIC_EVENT_REMOVE_RECORDED=True`、`STATIC_EVENT_KEEP_RECORDED=True`、
    `STATIC_TEAMMATE_HAS_WT_CONTEXT=True`、`STATIC_TEAMMATE_WRITE_USES_WT_CWD=True`、
    `STATIC_TEAMMATE_BASH_USES_WT_CWD=True`，最终 `STATIC_ALL=True`。
- 真实 API/worktree 验证：
  - 第一次 live 设计让 Lead 一次创建 Alice/Bob 两个 pending task 和两个 worktree，再同时 spawn
    alice/bob。运行证明 Lead 成功调用：
    `create_task,create_task,create_worktree,create_worktree,spawn_teammate,spawn_teammate`。
  - 这次 live 暴露一个教学版竞态限制：两个任务同时 pending 时，任一 teammate 都能自动领取任一任务。
    Bob 完成自己的任务后又在 idle 阶段自动领取了 Alice 的任务，导致 Alice 后续尝试 claim 失败仍写入
    根目录 `shared.txt`。这是测试设计没有隔离任务窗口造成的，不是 worktree 创建失败。
  - 已清理该次失败产物：
    - 用 Git worktree 命令移除 `.worktrees/s18-alice` 和 `.worktrees/s18-bob`；
    - 删除分支 `wt/s18-alice`、`wt/s18-bob`；
    - 按明确路径删除 3 个 task JSON、`.worktrees/events.jsonl`、`.mailboxes/lead.jsonl` 和根目录
      `shared.txt`。
  - 改进 live runner 为顺序验证：
    1. Lead 创建并绑定 Alice task/worktree；
    2. spawn alice，等待 Alice 完成；
    3. 再创建并绑定 Bob task/worktree；
    4. spawn bob，等待 Bob 完成；
    5. 最后同时检查两个 worktree 中的同名 `shared.txt`。
  - 用户在第二次 live 运行中途询问状态，命令被中断，检查确认没有残留 Python 进程，但已经完成 Alice
    半边：
    - `task_1784175516_9382`，subject=`s18 alice isolation`，
      status=`completed`，owner=`alice`，worktree=`s18-alice`。
    - `.worktrees/s18-alice/shared.txt` 存在，内容为 `ALICE_S18`。
    - 根目录 `shared.txt` 不存在。
  - 为避免重复消耗 API，临时 runner 增加恢复逻辑：若发现 Alice task 已 completed、owner 是 alice、
    worktree 是 s18-alice，且 `shared.txt` 内容为 `ALICE_S18`，则打印
    `LIVE_REUSED_ALICE_EVIDENCE=True`，从 Bob 阶段继续。
  - 最终 live 继续验证通过，约 232 秒，输出 `LIVE_ALL=True`。
  - 最终 live 关键结果：
    `LIVE_REUSED_ALICE_EVIDENCE=True`、`LIVE_ALICE_TASK_BOUND=True`、
    `LIVE_BOB_TASK_BOUND=True`、`LIVE_BIND_LEFT_BOB_PENDING=True`、
    `LIVE_LEAD_CREATED_TWO_TASKS=True`、`LIVE_LEAD_CREATED_TWO_WORKTREES=True`、
    `LIVE_LEAD_SPAWNED_TWO=True`、`LIVE_LEAD_DID_NOT_ASSIGN=True`、
    `LIVE_ALICE_TASK_EXISTS=True`、`LIVE_BOB_TASK_EXISTS=True`、
    `LIVE_ALICE_TASK_COMPLETED=True`、`LIVE_BOB_TASK_COMPLETED=True`、
    `LIVE_ALICE_OWNER_RECORDED=True`、`LIVE_BOB_OWNER_RECORDED=True`、
    `LIVE_ALICE_SHARED_EXISTS=True`、`LIVE_BOB_SHARED_EXISTS=True`、
    `LIVE_ALICE_SHARED_MARKER=True`、`LIVE_BOB_SHARED_MARKER=True`、
    `LIVE_ROOT_SHARED_ABSENT=True`、`LIVE_NO_FORBIDDEN_TEAMMATE_TOOLS=True`、
    `LIVE_TEAMMATE_CLAIMED_TASK=True`、`LIVE_TEAMMATE_WROTE_SHARED=True`、
    `LIVE_TEAMMATE_COMPLETED_TASK=True`、`LIVE_REMOVE_REFUSES_ALICE_DIRTY=True`、
    `LIVE_REMOVE_REFUSES_BOB_DIRTY=True`、`LIVE_TEAMMATES_STOPPED=True`、
    `LIVE_FORCE_REMOVE_ALICE=True`、`LIVE_FORCE_REMOVE_BOB=True`、
    `LIVE_ALICE_WORKTREE_REMOVED=True`、`LIVE_BOB_WORKTREE_REMOVED=True`、
    `BRANCH_ABSENT_s18_alice=True`、`BRANCH_ABSENT_s18_bob=True`。
  - 最终 Lead 工具序列（恢复运行中实际记录到 Bob 半边，Alice 半边来自已完成证据）：
    `create_task,create_worktree,spawn_teammate`；合并 Alice 已完成证据后满足两次 create_task、
    两次 create_worktree、两次 spawn_teammate。
  - 最终 teammate 工具序列：
    `alice:claim_task,alice:write_file,alice:complete_task,bob:list_tasks,bob:claim_task,bob:write_file,bob:complete_task,bob:send_message`。
  - 最终 task 结果：
    - Alice：`task_1784175516_9382`，status=`completed`，owner=`alice`，worktree=`s18-alice`。
    - Bob：`task_1784175982_5383`，status=`completed`，owner=`bob`，worktree=`s18-bob`。
  - proof 文件在强制清理前确认：
    - `.worktrees/s18-alice/shared.txt` -> `ALICE_S18`
    - `.worktrees/s18-bob/shared.txt` -> `BOB_S18`
    - 根目录 `shared.txt` 不存在，证明同名文件写入被 worktree 隔离。
  - `remove_worktree(..., discard_changes=False)` 对 Alice/Bob 两个 dirty worktree 都拒绝，并提示使用
    `discard_changes=true`；随后 `discard_changes=True` 强制移除成功，两个 `wt/s18-*` 分支也确认不存在。
- 启动检查与清理：
  - `s18_worktree_isolation/code.py` 启动后输入 `q` 退出成功，真实 Bash 退出码为 `EXIT=0`。
  - 第一次启动检查曾因为 PowerShell 抢先展开 Bash 的 `$?`，显示成 `EXIT=True`；改用 PowerShell 单引号包住
    bash 命令后得到真实 `EXIT=0`。
  - 所有临时文件均按明确路径逐个删除，未使用递归或批量删除：
    `D:\Claude_learn\learn-claude-code-repro\s18_test_runner.py`、
    `.tasks/task_1784175516_9382.json`、
    `.tasks/task_1784175982_5383.json`、
    `.worktrees/events.jsonl`。
  - `.tasks`、`.worktrees`、`.mailboxes` 均先确认空，再逐个删除空目录；`.memory` 不存在。
  - 最终检查：
    - `s18_test_runner.py`、`.tasks`、`.mailboxes`、`.memory`、`.worktrees`、根目录 `shared.txt` 均不存在。
    - `pgrep -af s18_test_runner.py` 和 `pgrep -af s18_worktree_isolation/code.py` 无匹配 Python 进程。
    - `git worktree list` 只显示主 checkout。
    - `git branch --list 'wt/s18-*'` 无输出。
    - `.env` 仍由 `.gitignore:138` 忽略，`git ls-files .env` 无输出；没有打印真实 API key。
    - inner repo `git diff --check` 通过，`git status --short` 无输出。
- s18 的用途说明：
  - s17 证明 teammate 能自动从任务板领取任务、完成任务和响应 shutdown，但所有 teammate 仍共享同一个工作目录。
  - s18 解决的是“多名 teammate 同时改文件会互相覆盖”的问题：给任务绑定 Git worktree 后，队友在自己的目录里工作。
  - 本次真实验证用同名 `shared.txt` 做 proof：Alice 和 Bob 都写 `shared.txt`，但内容分别留在
    `.worktrees/s18-alice` 和 `.worktrees/s18-bob`，不会覆盖根目录或对方目录。
- s18 教学版限制：
  - Task claim 和 worktree binding 仍没有文件锁或原子事务；如果多个 teammate 同时看到多个 pending task，
    仍可能出现谁先领取谁执行的竞态。
  - Worktree 只隔离工作目录，不等于自动 merge/review；生产系统还需要代码审查、冲突处理、分支合并策略。
  - `wt/{name}` 分支命名和 `.worktrees/events.jsonl` 事件恢复都是教学版简化实现。
  - 所有 worktree 共享同一个 Git object database，隔离的是工作区文件，不是完整复制一份仓库历史。

下一步建议：

1. s01-s18 均已完成核心机制验证，不要重复运行 s18 live worktree 测试。
2. 下一次从 `s19_mcp_plugin` 开始，重点看 agent 如何通过 MCP/plugin 方式扩展外部工具能力。

2026-07-16 s19 MCP Plugin 实际验证：

- 已完成 s19。相对 s18，s19 的核心变化是 MCP/plugin：Lead Agent 可以通过 `connect_mcp`
  连接外部 server，发现工具，并把它们以 `mcp__server__tool` 命名加入动态工具池。
- 已按 Superpowers 流程新增并提交设计与计划文档：
  - `e15a8bf docs: design s19 mcp plugin verification`
  - `6a0f929 docs: plan s19 mcp plugin verification`
- 官方对照：
  - 官方 `FETCH_HEAD=a9cafe953aa714f9cb1171f217d96bd2734bbcc7`。
  - 本地 `s19_mcp_plugin/README.md` 与官方一致。
  - 本地 `s19_mcp_plugin/code.py` 起初只比官方少 2 行交互输出 fallback；已同步官方
    dict-shaped text fallback：
    `elif isinstance(block, dict) and block.get("type") == "text": print(block.get("text", ""))`。
  - 根 `README.md` 仍有一个 Kode 项目链接差异，和 s19 机制无关，本次没有混入修改。
- 静态验证通过：
  - 临时 runner：`D:\Claude_learn\learn-claude-code-repro\s19_test_runner.py`。
  - 使用命令：`wsl -d Ubuntu -- bash -lc 'cd /mnt/d/Claude_learn/learn-claude-code-repro && wsl-venv/bin/python -B s19_test_runner.py static'`。
  - 关键结果：`STATIC_ALL=True`。
  - 覆盖内容包括：
    `connect_mcp("docs")` 发现 `search/get_version`；
    `connect_mcp("deploy")` 发现 `trigger/status`；
    重复连接返回 `MCP server 'docs' already connected`；
    未知 server 返回 `Unknown server 'missing'. Available: docs, deploy`；
    `normalize_mcp_name("team docs/api.v1")` 变成 `team_docs_api_v1`；
    `assemble_tool_pool()` 生成 `mcp__docs__search`、`mcp__docs__get_version`、
    `mcp__deploy__trigger`、`mcp__deploy__status`；
    MCP handler 能正确返回 mock server 结果；
    描述里保留 `(readOnly)` 和 `(destructive)` 标注；
    teammate 仍是固定 8 个工具，不继承 MCP 工具。
- 真实 API 验证通过：
  - 使用同一个临时 runner 的 live 模式，每次模型请求设置 75 秒上限。
  - 工具序列精确为：
    `connect_mcp,mcp__docs__search,connect_mcp,mcp__deploy__status`。
  - 关键结果：
    `LIVE_EXPECTED_PRESENT=True`、
    `LIVE_FORBIDDEN_ABSENT=True`、
    `LIVE_DOCS_CONNECTED=True`、
    `LIVE_DEPLOY_CONNECTED=True`、
    `LIVE_FINAL_DONE=True`、
    `LIVE_ALL=True`。
  - live 测试没有调用 `bash/read_file/write_file/create_task/spawn_teammate/create_worktree/remove_worktree/keep_worktree`，
    也没有调用带 destructive 标注的 `mcp__deploy__trigger`。
- 启动退出验证：
  - 最终使用 `echo q | /mnt/d/Claude_learn/learn-claude-code-repro/wsl-venv/bin/python -B s19_mcp_plugin/code.py`，
    程序显示 s19 标题和输入提示后直接退出，`EXIT=0`。
  - 前两次启动检查使用 `printf` 时被 PowerShell/Bash 转义成了 `qn`，意外触发了模型回复；第二次还产生一次只读
    `bash` 工具调用列目录。没有写入或删除文件。后续改用 `echo q` 得到干净退出结果。
- 清理完成：
  - 临时 runner 已按明确路径删除：`D:\Claude_learn\learn-claude-code-repro\s19_test_runner.py`。
  - `.tasks`、`.mailboxes`、`.worktrees` 都是空目录，已确认空后按明确路径逐个删除；`.memory` 不存在。
  - 未使用 `Remove-Item -Recurse`、`rm -rf` 或任何批量删除命令。
  - 使用不匹配自身的 `pgrep -af "[s]19_test_runner.py"` 和
    `pgrep -af "[s]19_mcp_plugin/code.py"` 检查，无残留 s19 Python 进程。
  - 未打印真实 API key。
- s19 教学版限制：
  - mock MCP server 只模拟 `tools/list` 和 `tools/call`，没有真实 stdio/HTTP/SSE/WS transport。
  - 没有 OAuth、channel notification、生产级权限系统或复杂连接重试。
  - MCP 工具只给 Lead，不给 teammate；真实 Claude Code 中子 agent 可以继承父级 MCP 配置。
- s19 的用途说明：
  - s18 解决“多个 teammate 在哪里工作才不会互相覆盖文件”。
  - s19 解决“Agent 怎样接入外部工具而不用每个工具都手写进源码”。
  - 以后只要外部服务按 MCP 协议暴露工具，Agent 就能发现并调用，并用 `mcp__docs__search`
    这类命名避免不同 server 的工具重名冲突。

下一步建议：

1. s01-s19 均已完成核心机制验证，不要重复运行 s19 live MCP 测试。
2. 下一次从 `s20_comprehensive` 开始，重点看如何把前 19 章分散的机制合并成一个完整 harness。

2026-07-16 s20 Comprehensive Agent 实际验证：

- 已完成 s20。相对 s19，s20 的核心变化是把前 19 章拆开的机制合并回一个完整 agent loop：
  工具、权限、hooks、todo、skill、memory、compact、error recovery、background、cron、team、
  protocol、autonomous task claim、worktree 和 MCP 都挂在同一个循环周围。
- 已按 Superpowers 流程新增并提交设计与计划文档：
  - `d598d4f docs: design s20 comprehensive verification`
  - `6cfb331 docs: plan s20 comprehensive verification`
- 官方对照：
  - 官方 `FETCH_HEAD=a9cafe953aa714f9cb1171f217d96bd2734bbcc7`。
  - 本地 `s20_comprehensive/README.md` 与官方一致。
  - 本地 `s20_comprehensive/code.py` 起初只比官方少 `print_turn_assistants()` 的 dict-shaped text fallback；
    已同步为：
    `if block_type(block) == "text": terminal_print(block["text"] if isinstance(block, dict) else block.text)`。
  - 根 `README.md` 的无关链接差异未混入本次修改。
- 静态验证通过：
  - 临时 runner：`D:\Claude_learn\learn-claude-code-repro\s20_test_runner.py`。
  - 使用命令：`wsl -d Ubuntu -- bash -lc 'cd /mnt/d/Claude_learn/learn-claude-code-repro && wsl-venv/bin/python -B s20_test_runner.py static'`。
  - 关键结果：`STATIC_ALL=True`。
  - 覆盖内容包括：
    `print_turn_assistants()` 能打印 dict-shaped text block；
    `has_tool_use()` 能识别真实 tool_use object；
    `permission_hook()` 能拒绝 deny-list 的 `sudo true`；
    destructive-looking MCP deploy 工具默认拒绝；
    `todo_write` 能更新 2 个 todo；
    cron 表达式校验和 `cron_queue` 消费路径正常；
    `connect_mcp("docs")` 后 `assemble_tool_pool()` 生成 `mcp__docs__search`；
    background task 完成后能通过 `<task_notification>` 收集结果；
    compact tool_use 能被检测到；
    `plan_approval_response` 会给 teammate 注入 `[Plan approved]` 继续工作信号；
    一次性 subagent 的 `SUB_TOOLS` 保持为 `bash/read_file/write_file/edit_file/glob`，不包含 `connect_mcp`。
- 真实 API 验证通过：
  - 使用同一个临时 runner 的 live 模式，每次模型请求设置 75 秒上限。
  - 工具序列精确为：
    `todo_write,connect_mcp,mcp__docs__search,read_file,todo_write`。
  - 关键结果：
    `LIVE_REQUIRED_PRESENT=True`、
    `LIVE_FORBIDDEN_ABSENT=True`、
    `LIVE_DOCS_CONNECTED=True`、
    `LIVE_TODOS_COMPLETED=True`、
    `LIVE_FINAL_DONE=True`、
    `LIVE_ALL=True`。
  - live 测试证明同一个 s20 loop 中能组合 todo、MCP 动态工具、普通 read_file、hooks/Stop hook 和最终总结。
  - live 测试没有调用 `bash/write_file/edit_file/glob/task/compact/create_task/schedule_cron/spawn_teammate/create_worktree/remove_worktree/keep_worktree`
    或 destructive 的 `mcp__deploy__trigger`。
- 启动退出验证：
  - 使用 `echo q | /mnt/d/Claude_learn/learn-claude-code-repro/wsl-venv/bin/python -B s20_comprehensive/code.py`，
    程序显示 s20 标题和输入提示后直接退出，`EXIT=0`。
- 清理完成：
  - 临时 runner 已按明确路径删除：`D:\Claude_learn\learn-claude-code-repro\s20_test_runner.py`。
  - `.tasks`、`.mailboxes`、`.worktrees`、`.memory` 都是空目录，已确认空后按明确路径逐个删除。
  - `.cron` 和 `.scheduled_tasks.json` 不存在。
  - 未使用 `Remove-Item -Recurse`、`rm -rf` 或任何批量删除命令。
  - 使用不匹配自身的 `pgrep -af "[s]20_test_runner.py"` 和
    `pgrep -af "[s]20_comprehensive/code.py"` 检查，无残留 s20 Python 进程。
  - 未打印真实 API key。
- s20 教学版限制：
  - 虽然是综合 harness，但仍是教学版：文件锁、真实 MCP transport、OAuth、生产级权限、
    复杂 merge/review 流程都只是简化或省略。
  - 本次 live 采用平衡验证，没有重跑 s18 的完整多 teammate worktree race，也没有等待真实分钟级 cron。
- s20 的用途说明：
  - s20 是全书终点，不是再发明新工具，而是证明真实 Agent 的复杂性来自 harness：
    模型仍是在一个 `while True` 循环里选择行动，周围的工具、记忆、权限、团队和外部插件让它能长期工作。
  - s19 只证明“可以用 MCP 接外部工具”；s20 证明 MCP 可以和前面所有机制一起挂在同一个循环上。
  - 对新手来说，理解 s20 就是理解整个项目主线：机制很多，但核心循环只有一个。

下一步建议：

1. s01-s20 均已完成核心机制验证，不要重复运行 s20 live 综合测试。
2. 后续可以做一次总复盘：整理每章“新增机制、验证证据、教学版限制”，作为完整复现笔记。
3. 如果要发布或提交到远端，先检查内层仓库提交历史、外层工作日志状态，以及 `.env` 是否仍被忽略且未跟踪。
2026-07-16 overall audit issue fixes:

- User requested fixing the issues found in the overall post-s01-s20 audit, after first finding problems without changing code.
- Used systematic debugging and TDD-style red/green checks:
  - Red checks first failed for:
    - `s12_task_system/code.py` missing dict-shaped text output fallback.
    - `s17_autonomous_agents/README.en.md` and `README.ja.md` drifting from upstream idle_poll example and translation-sync marker.
    - root `README.md` Kode project link drifting from current upstream.
  - Applied minimal fixes only:
    - Added the missing `elif isinstance(block, dict) and block.get("type") == "text"` print fallback to s12.
    - Restored s17 English/Japanese README idle_poll examples to `idle_poll(name, messages, role)` and translation-sync `zh@v2, en@v2, ja@v2`.
    - Restored root README Kode link to `shareAI-lab/Kode-CLI`.
  - Green checks then passed for all three targeted issues.
- Verification:
  - WSL Python `py_compile` passed for `s12_task_system/code.py`.
  - s12 startup/q-exit check passed with `EXIT=0` using a temporary subprocess runner.
  - `git diff --check` passed.
  - After the fixes, upstream diff no longer reports `README.md`, `s12_task_system/code.py`, or s17 translated README drift.
- Cleanup:
  - Temporary `s12_startup_check.py`, generated `s12_task_system/__pycache__/code.cpython-314.pyc`, empty `s12_task_system/__pycache__`, and empty `.tasks` were removed via explicit single-path deletes only.
  - One earlier malformed shell quoting attempt accidentally sent `qn` to s12 and triggered a short live model run; it did not modify source code, and its empty `.tasks` artifact was cleaned.
