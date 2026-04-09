#!/bin/bash
# Claude Code Status Line
# Shows: model name, tokens/sec, context usage %

input=$(cat)
mkdir -p /tmp/.claude-statusline

model=$(echo "$input" | jq -r '.model.display_name')
cwd=$(echo "$input" | jq -r '.cwd // empty')
total_out=$(echo "$input" | jq -r '.context_window.total_output_tokens // 0')
total_in=$(echo "$input" | jq -r '.context_window.total_input_tokens // 0')
total_api_ms=$(echo "$input" | jq -r '.cost.total_api_duration_ms // 0')
total_dur_ms=$(echo "$input" | jq -r '.cost.total_duration_ms // 0')
used_pct=$(echo "$input" | jq -r '.context_window.used_percentage // empty')
cache_file="/tmp/.claude-statusline/speed_cache"

# --- 计算最近一轮的速度 ---
speed_str=""
now_ms=$(date +%s%3N)
now=$(date +%s)

if [ -f "$cache_file" ]; then
  prev_time=$(jq -r '.time // 0' "$cache_file" 2>/dev/null)
  prev_api_ms=$(jq -r '.api_ms // 0' "$cache_file" 2>/dev/null)
  prev_out=$(jq -r '.output_tokens // 0' "$cache_file" 2>/dev/null)

  delta_tokens=$(( total_out - prev_out ))
  delta_api=$(( total_api_ms - prev_api_ms ))

  if [ "$delta_tokens" -gt 0 ] && [ "$delta_api" -gt 0 ] 2>/dev/null; then
    speed=$(awk "BEGIN {printf \"%.1f\", $delta_tokens / ($delta_api / 1000)}")
    [ "$speed" != "0.0" ] && speed_str="${speed}tokens/s"
  fi
fi

# 保存当前状态
echo "{\"time\": $now, \"api_ms\": $total_api_ms, \"output_tokens\": $total_out}" > "$cache_file"

# --- build output ---
# 左侧：目录
left="${cwd}"
# 右侧：模型 速度 上下文
right="${model}"
[ -n "$speed_str" ] && right="${right}  ${speed_str}"
[ -n "$used_pct" ] && right="${right}  context:${used_pct}% usd"

# 两端对齐：用空格填充中间
cols=$(tput cols 2>/dev/null || echo 120)
left_len=${#left}
right_len=${#right}
padding=$(( cols - left_len - right_len ))
[ "$padding" -lt 1 ] && padding=1

printf "%s%*s%s\n" "$left" "$padding" "" "$right"
