# macOS Battery Control

**English** | [中文](README_zh.md)

A battery management script for Apple Silicon Macs (M1/M2/M3/M4) that helps extend your battery lifespan.

## Features

- **Charge Limiting** — Cap battery charging at a specified level (default 80%) to protect battery health during prolonged plug-in use
- **Full Charge** — Remove charge limit and allow the battery to charge to 100%
- **Discharge** — Drain the battery to a target level while plugged in, then automatically switch to charge limiting mode
- **Status Check** — View current battery level and charging status at any time

## Prerequisites

This script relies on the [battery CLI](https://github.com/actuallymentor/battery) tool. Install it first:

```bash
curl -s https://raw.githubusercontent.com/actuallymentor/battery/main/setup.sh | bash
```

Or via Homebrew:

```bash
brew install battery
```

## Installation

```bash
git clone https://github.com/gepotumu/macos-battery-control.git
cd macos-battery-control
chmod +x battery-manager.sh
```

## Usage

```bash
./battery-manager.sh <command> [argument]
```

### Commands

| Command | Aliases | Argument | Description |
|---------|---------|----------|-------------|
| `limit` | `l`, `maintain`, `m` | [percentage] | Limit charging to specified level (default 80%) |
| `full` | `f`, `charge`, `c` | — | Charge battery to 100% |
| `discharge` | `d`, `drain` | [percentage] | Discharge to target level (default 80%), then auto-limit |
| `status` | `s` | — | Show current battery status |
| `stop` | `off`, `reset` | — | Stop all battery management, restore default behavior |
| `help` | `h` | — | Show help message |

### Examples

```bash
# Limit charging to 80% (recommended for daily use)
./battery-manager.sh limit

# Limit charging to 75%
./battery-manager.sh limit 75

# Charge to 100% (before heading out)
./battery-manager.sh full

# Discharge to 80%
./battery-manager.sh discharge

# Discharge to 70%
./battery-manager.sh discharge 70

# Check battery status
./battery-manager.sh status

# Stop battery management
./battery-manager.sh stop
```

## Why Control Charging?

Keeping a lithium battery at 100% for extended periods accelerates degradation. Maintaining the charge around 80% can significantly extend the battery's cycle life. Using the charge limiting feature is a best practice when your Mac stays plugged in for long periods.

## Requirements

- macOS only
- Apple Silicon Mac (M1/M2/M3/M4)
- [battery CLI](https://github.com/actuallymentor/battery) tool

## License

MIT License
