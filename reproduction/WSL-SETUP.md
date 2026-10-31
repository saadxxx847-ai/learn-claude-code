# WSL 学习环境说明

## 为什么不重新下载项目

Ubuntu 可以直接读取 Windows 的 D 盘。现有项目在 Ubuntu 中对应：

```text
/mnt/d/Claude_learn/learn-claude-code-repro/learn-claude-code
```

因此不需要重新 `git clone`，也不会多占用一份源码空间。

## 第一次准备环境

打开 Ubuntu，然后运行：

```bash
cd /mnt/d/Claude_learn/learn-claude-code-repro
bash setup-wsl.sh
```

脚本会在同一个总目录中创建：

```text
/mnt/d/Claude_learn/learn-claude-code-repro/wsl-venv
```

它只安装 Python 依赖，不会调用模型，也不会消耗 API 余额。

如果提示缺少 `python3-venv`，按提示安装一次 Ubuntu 系统组件，再重新运行脚本。

## 每次开始学习

```bash
cd /mnt/d/Claude_learn/learn-claude-code-repro
source wsl-venv/bin/activate
cd learn-claude-code
python s03_permission/code.py
```

以后学习其他章节，只替换最后一行的章节路径。

退出程序通常输入：

```text
q
```

退出虚拟环境：

```bash
deactivate
```

关闭 Ubuntu 窗口不会删除项目，只会停止当前终端。

## 清理原则

本项目新增内容集中在：

```text
D:\Claude_learn\learn-claude-code-repro
```

其中包括源码、Windows 虚拟环境 `venv`、Linux 虚拟环境 `wsl-venv` 和后续实验文件。

项目结束后，先退出所有项目程序并在 PowerShell 运行：

```powershell
wsl --shutdown
```

然后由用户通过 Windows 文件资源管理器手动删除整个
`D:\Claude_learn\learn-claude-code-repro` 文件夹。Agent 不执行递归删除。

Ubuntu 本身是单独安装的软件。删除项目目录不会卸载 Ubuntu，也不会删除你以后放进 Ubuntu 的其他资料。

如果项目结束时确认 Ubuntu 只用于本项目，而且里面没有需要保留的资料，可以由用户在
PowerShell 中手动执行：

```powershell
wsl --shutdown
wsl --unregister Ubuntu
```

`wsl --unregister Ubuntu` 会永久删除 Ubuntu 内的全部文件，无法恢复。执行前必须先确认
Ubuntu 中没有其他资料。注销后，再到 Windows“已安装的应用”中卸载 Ubuntu，即可回收
Ubuntu 本身占用的空间。Agent 不代为执行这个破坏性操作。
