# macOS Battery Control

[English](README.md) | **中文**

macOS 电池管理脚本，支持 Apple Silicon Mac（M1/M2/M3/M4），帮助你延长电池寿命。

## 功能

- **限制充电模式** — 将电池充电限制在指定电量（默认 80%），长期插电使用时保护电池
- **充满模式** — 解除充电限制，允许电池充至 100%
- **放电模式** — 在插电状态下放电至指定电量，达到目标后自动切换为限制充电模式
- **状态查看** — 随时查看电池电量和充电状态

## 前置依赖

本脚本基于 [battery CLI](https://github.com/actuallymentor/battery) 工具，请先安装：

```bash
curl -s https://raw.githubusercontent.com/actuallymentor/battery/main/setup.sh | bash
```

或通过 Homebrew：

```bash
brew install battery
```

## 安装

```bash
git clone https://github.com/gepotumu/macos-battery-control.git
cd macos-battery-control
chmod +x battery-manager.sh
```

## 使用方法

```bash
./battery-manager.sh <命令> [参数]
```

### 命令列表

| 命令 | 别名 | 参数 | 说明 |
|------|------|------|------|
| `limit` | `l`, `maintain`, `m` | [百分比] | 限制充电到指定电量（默认 80%） |
| `full` | `f`, `charge`, `c` | — | 充满电池至 100% |
| `discharge` | `d`, `drain` | [百分比] | 放电到指定电量（默认 80%），完成后自动限制充电 |
| `status` | `s` | — | 查看当前电池状态 |
| `stop` | `off`, `reset` | — | 停止所有电池管理，恢复默认充电行为 |
| `help` | `h` | — | 显示帮助信息 |

### 示例

```bash
# 限制充电到 80%（推荐日常使用）
./battery-manager.sh limit

# 限制充电到 75%
./battery-manager.sh limit 75

# 充满电池（出门前使用）
./battery-manager.sh full

# 放电到 80%
./battery-manager.sh discharge

# 放电到 70%
./battery-manager.sh discharge 70

# 查看当前电池状态
./battery-manager.sh status

# 停止电池管理
./battery-manager.sh stop
```

## 为什么需要控制充电？

长期将锂电池保持在 100% 会加速电池老化。将电量维持在 80% 左右可以显著延长电池循环寿命。当你长期插电使用 Mac 时，使用限制充电功能是保护电池的最佳实践。

## 系统要求

- macOS（仅支持 macOS）
- Apple Silicon Mac（M1/M2/M3/M4）
- [battery CLI](https://github.com/actuallymentor/battery) 工具

## 许可证

MIT License
