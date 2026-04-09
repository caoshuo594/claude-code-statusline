# Claude Code StatusLine

A beautiful status line for [Claude Code](https://claude.ai/code) CLI that displays real-time information:

- **Left side**: Current working directory
- **Right side**: Model name, generation speed (tokens/s), context usage percentage

## Screenshot

```
/Users/yourproject                                                          glm-5.1  45.2tokens/s  context:23% usd
```

## Prerequisites

- [Claude Code](https://claude.ai/code) CLI
- `jq` (JSON processor)
- `awk`
- Bash shell

## Install

### Quick Install (Recommended)

Run this one-liner to download and configure:

```bash
# Download the script
mkdir -p ~/.claude
curl -o ~/.claude/statusline-command.sh https://raw.githubusercontent.com/caoshuo594/claude-code-statusline/main/statusline-command.sh
chmod +x ~/.claude/statusline-command.sh

# Add to global settings
python3 -c "
import json, os
path = os.path.expanduser('~/.claude/settings.json')
if os.path.exists(path):
    with open(path) as f: s = json.load(f)
else:
    s = {}
s['statusLine'] = {'command': 'bash ~/.claude/statusline-command.sh', 'type': 'command'}
with open(path, 'w') as f: json.dump(s, f, indent=2)
print('Done!')
"
```

### Manual Install

1. Download `statusline-command.sh` to `~/.claude/`:

```bash
mkdir -p ~/.claude
curl -o ~/.claude/statusline-command.sh https://raw.githubusercontent.com/caoshuo594/claude-code-statusline/main/statusline-command.sh
chmod +x ~/.claude/statusline-command.sh
```

2. Edit `~/.claude/settings.json`, add the `statusLine` field:

```json
{
  "statusLine": {
    "command": "bash ~/.claude/statusline-command.sh",
    "type": "command"
  }
}
```

3. Restart Claude Code.

## Uninstall

Remove the `statusLine` field from `~/.claude/settings.json` and delete the script:

```bash
rm ~/.claude/statusline-command.sh
```

## License

MIT
