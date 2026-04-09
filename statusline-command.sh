#!/usr/bin/env bash
# Claude Code Status Line
# Shows: directory, model, speed, context usage, rate limits, vim mode, agent

input=$(cat)
mkdir -p /tmp/.claude-statusline

model=$(echo "$input" | jq -r '.model.display_name // "unknown"')
cwd=$(echo "$input" | jq -r '.workspace.current_dir // .cwd // empty')
project=$(echo "$input" | jq -r '.workspace.project_dir // empty')
total_out=$(echo "$input" | jq -r '.context_window.total_output_tokens // 0')
total_api_ms=$(echo "$input" | jq -r '.cost.total_api_duration_ms // 0')
used_pct=$(echo "$input" | jq -r '.context_window.used_percentage // empty')
cache_file="/tmp/.claude-statusline/speed_cache"

# --- Use absolute path ---
short_cwd="$cwd"

# --- 计算最近一轮的速度 ---
speed_str=""
now=$(date +%s)

if [ -f "$cache_file" ]; then
  prev_api_ms=$(jq -r '.api_ms // 0' "$cache_file" 2>/dev/null)
  prev_out=$(jq -r '.output_tokens // 0' "$cache_file" 2>/dev/null)

  delta_tokens=$(( total_out - prev_out ))
  delta_api=$(( total_api_ms - prev_api_ms ))

  if [ "$delta_tokens" -gt 0 ] && [ "$delta_api" -gt 0 ] 2>/dev/null; then
    speed=$(awk "BEGIN {printf \"%.1f\", $delta_tokens / ($delta_api / 1000)}")
    [ "$speed" != "0.0" ] && speed_str="${speed}tok/s"
  fi
fi

# 保存当前状态
echo "{\"time\": $now, \"api_ms\": $total_api_ms, \"output_tokens\": $total_out}" > "$cache_file"

# --- Rate limits ---
five=$(echo "$input" | jq -r '.rate_limits.five_hour.used_percentage // empty')
week=$(echo "$input" | jq -r '.rate_limits.seven_day.used_percentage // empty')
limits_str=""
if [ -n "$five" ]; then
  limits_str=" 5h:$(printf '%.0f' "$five")%"
fi
if [ -n "$week" ]; then
  limits_str="${limits_str} 7d:$(printf '%.0f' "$week")%"
fi

# --- Vim mode ---
vim_mode=$(echo "$input" | jq -r '.vim.mode // empty')
vim_str=""
if [ -n "$vim_mode" ]; then
  vim_str=" [$vim_mode]"
fi

# --- Agent info ---
agent_name=$(echo "$input" | jq -r '.agent.name // empty')
agent_str=""
if [ -n "$agent_name" ]; then
  agent_str=" @${agent_name}"
fi

# --- build output ---
# 左侧：目录
left="${short_cwd}"
# 右侧：模型 速度 上下文 速率限制 vim agent
right="${model}"
[ -n "$speed_str" ] && right="${right} ${speed_str}"
[ -n "$used_pct" ] && right="${right} context:$(printf '%.0f' "$used_pct")% used"
right="${right}${limits_str}${vim_str}${agent_str}"

# 两端对齐：用空格填充中间
cols=$(tput cols 2>/dev/null || echo 120)
left_len=${#left}
right_len=${#right}
padding=$(( cols - left_len - right_len ))
[ "$padding" -lt 1 ] && padding=1

printf "%s%*s%s\n" "$left" "$padding" "" "$right"
