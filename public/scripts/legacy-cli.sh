#!/usr/bin/env bash
set -euo pipefail

# â•­â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â•®
# â”‚ â—† Cmnty Panel â€” CLI Auto Installer Panel & Wings                â”‚
# â”œâ”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”¤
# â”‚ Saluran : https://whatsapp.com/channel/0029VbCox0f17Emr10Bdlj0V â”‚
# â•°â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â•¯

CMNTY_API_BASE='https://pterodactyl-installer-navy.vercel.app'

TTY_MODE="stdin"
if [[ -t 0 && -t 1 ]]; then
  exec 3<&0 4>&1
  TTY_MODE="tty"
elif [[ -r /dev/tty && -w /dev/tty ]] && { exec 3</dev/tty 4>/dev/tty; } 2>/dev/null; then
  TTY_MODE="tty"
else
  exec 3<&0 4>&1
fi

SAVED_STTY=""
if [[ "${TTY_MODE:-stdin}" == "tty" ]] && command -v stty >/dev/null 2>&1; then
  SAVED_STTY="$(stty -g <&3 2>/dev/null || true)"
  stty echo icanon icrnl <&3 2>/dev/null || true
fi

tty_ensure_cooked() {
  if [[ "${TTY_MODE:-stdin}" == "tty" && -t 3 ]] && command -v stty >/dev/null 2>&1; then
    stty echo icanon icrnl <&3 2>/dev/null || true
  fi
}

tty_restore() {
  if [[ "${TTY_MODE:-stdin}" == "tty" && -t 3 ]] && command -v stty >/dev/null 2>&1; then
    if [[ -n "${SAVED_STTY:-}" ]]; then
      stty "$SAVED_STTY" <&3 2>/dev/null || stty echo icanon icrnl <&3 2>/dev/null || true
    else
      stty echo icanon icrnl <&3 2>/dev/null || true
    fi
  fi
}

USE_COLOR="0"
if [[ ( -t 1 || "${TTY_MODE:-}" == "tty" ) && -z "${NO_COLOR:-}" && "${TERM:-}" != "dumb" ]]; then
  USE_COLOR="1"
fi

USE_UTF8="0"
if [[ "${LC_ALL:-${LC_CTYPE:-${LANG:-}}}" =~ [Uu][Tt][Ff]-?8 ]]; then
  USE_UTF8="1"
elif command -v locale >/dev/null 2>&1; then
  if locale charmap 2>/dev/null | grep -qi 'utf-8'; then
    USE_UTF8="1"
  fi
fi

if [[ "$USE_UTF8" == "1" ]]; then
  G_TL="â•­"
  G_TR="â•®"
  G_BL="â•°"
  G_BR="â•¯"
  G_V="â”‚"
  G_H="â”€"
  G_LT="â”œ"
  G_RT="â”¤"
  G_BAR="â”"
  G_BAR_LIGHT="â”€"
  G_BRAND="â—†"
  G_DOT="â—"
  G_RING="â—‹"
  G_OK="âœ“"
  G_PROMPT="â€º"
  G_ARROW="â†’"
  G_SEP="Â·"
  G_ELLIPSIS="â€¦"
else
  G_TL="+"
  G_TR="+"
  G_BL="+"
  G_BR="+"
  G_V="|"
  G_H="-"
  G_LT="+"
  G_RT="+"
  G_BAR="="
  G_BAR_LIGHT="-"
  G_BRAND="*"
  G_DOT="*"
  G_RING="o"
  G_OK="+"
  G_PROMPT=">"
  G_ARROW="->"
  G_SEP="|"
  G_ELLIPSIS="..."
fi

UI_COLOR_TIER="none"
if [[ "$USE_COLOR" == "1" ]]; then
  C_RESET=$'\033[0m'
  C_BOLD=$'\033[1m'
  C_DIM=$'\033[2m'
  C_UNDERLINE=$'\033[4m'
  if [[ "${COLORTERM:-}" == *truecolor* || "${COLORTERM:-}" == *24bit* ]]; then
    UI_COLOR_TIER="truecolor"
    C_ACCENT=$'\033[38;2;97;175;239m'
    C_TEAL=$'\033[38;2;86;194;182m'
    C_CYAN=$'\033[38;2;106;205;230m'
    C_INDIGO=$'\033[38;2;232;146;90m'
    C_BRAND=$'\033[38;2;97;175;239m'
    C_TEXT=$'\033[38;2;188;195;210m'
    C_MUTED=$'\033[38;2;126;138;146m'
    C_HINT=$'\033[38;2;229;168;117m'
    C_RULE=$'\033[38;2;92;103;125m'
    C_GREEN=$'\033[38;2;118;207;138m'
    C_YELLOW=$'\033[38;2;238;202;108m'
    C_RED=$'\033[38;2;232;115;124m'
    C_WHITE=$'\033[38;2;230;234;242m'
    C_PILL_ACCENT=$'\033[48;2;45;82;152;38;2;235;242;255;1m'
    C_PILL_DEF=$'\033[48;2;122;86;42;38;2;252;234;204;1m'
    C_PILL_NUM=$'\033[48;2;32;102;110;38;2;224;248;246;1m'
    C_PILL_OK=$'\033[48;2;42;112;70;38;2;230;250;236;1m'
    C_PILL_OFF=$'\033[48;2;108;62;60;38;2;242;204;200;1m'
    C_PILL_WARN=$'\033[48;2;232;190;76;38;2;26;22;14;1m'
    C_PILL_ERR=$'\033[48;2;148;50;60;38;2;255;234;236;1m'
  elif [[ "${TERM:-}" == *256color* ]]; then
    UI_COLOR_TIER="256"
    C_ACCENT=$'\033[38;5;75m'
    C_TEAL=$'\033[38;5;73m'
    C_CYAN=$'\033[38;5;74m'
    C_INDIGO=$'\033[38;5;173m'
    C_BRAND=$'\033[38;5;75m'
    C_TEXT=$'\033[38;5;251m'
    C_MUTED=$'\033[38;5;66m'
    C_HINT=$'\033[38;5;180m'
    C_RULE=$'\033[38;5;60m'
    C_GREEN=$'\033[38;5;114m'
    C_YELLOW=$'\033[38;5;221m'
    C_RED=$'\033[38;5;204m'
    C_WHITE=$'\033[38;5;254m'
    C_PILL_ACCENT=$'\033[48;5;25;38;5;255;1m'
    C_PILL_DEF=$'\033[48;5;94;38;5;230;1m'
    C_PILL_NUM=$'\033[48;5;30;38;5;255;1m'
    C_PILL_OK=$'\033[48;5;29;38;5;255;1m'
    C_PILL_OFF=$'\033[48;5;52;38;5;224;1m'
    C_PILL_WARN=$'\033[48;5;221;38;5;16;1m'
    C_PILL_ERR=$'\033[48;5;124;38;5;255;1m'
  else
    UI_COLOR_TIER="16"
    C_ACCENT=$'\033[94m'
    C_TEAL=$'\033[36m'
    C_CYAN=$'\033[96m'
    C_INDIGO=$'\033[33m'
    C_BRAND=$'\033[94m'
    C_TEXT=$'\033[37m'
    C_MUTED=$'\033[90m'
    C_HINT=$'\033[33m'
    C_RULE=$'\033[90m'
    C_GREEN=$'\033[92m'
    C_YELLOW=$'\033[93m'
    C_RED=$'\033[91m'
    C_WHITE=$'\033[97m'
    C_PILL_ACCENT=$'\033[44;97;1m'
    C_PILL_DEF=$'\033[43;30;1m'
    C_PILL_NUM=$'\033[46;97;1m'
    C_PILL_OK=$'\033[42;97;1m'
    C_PILL_OFF=$'\033[41;97;1m'
    C_PILL_WARN=$'\033[43;30;1m'
    C_PILL_ERR=$'\033[41;97;1m'
  fi
else
  UI_COLOR_TIER="none"
  C_RESET=""
  C_BOLD=""
  C_DIM=""
  C_UNDERLINE=""
  C_ACCENT=""
  C_TEAL=""
  C_CYAN=""
  C_INDIGO=""
  C_BRAND=""
  C_TEXT=""
  C_MUTED=""
  C_HINT=""
  C_RULE=""
  C_GREEN=""
  C_YELLOW=""
  C_RED=""
  C_WHITE=""
  C_PILL_ACCENT=""
  C_PILL_DEF=""
  C_PILL_NUM=""
  C_PILL_OK=""
  C_PILL_OFF=""
  C_PILL_WARN=""
  C_PILL_ERR=""
fi

RAW_COLS=""
if [[ -n "${COLUMNS:-}" && "${COLUMNS}" =~ ^[0-9]+$ ]] && (( COLUMNS > 0 )); then
  RAW_COLS="$COLUMNS"
fi
if [[ -z "$RAW_COLS" ]] && command -v stty >/dev/null 2>&1; then
  if [[ -t 1 ]]; then
    RAW_COLS="$(stty size 2>/dev/null | awk '{print $2}' || true)"
  elif [[ -r /dev/tty ]]; then
    RAW_COLS="$(stty size < /dev/tty 2>/dev/null | awk '{print $2}' || true)"
  fi
  if [[ ! "$RAW_COLS" =~ ^[0-9]+$ ]] || (( RAW_COLS <= 0 )); then
    RAW_COLS=""
  fi
fi
if [[ -z "$RAW_COLS" ]] && command -v tput >/dev/null 2>&1; then
  RAW_COLS="$(tput cols 2>/dev/null || true)"
fi
if [[ ! "$RAW_COLS" =~ ^[0-9]+$ ]] || (( RAW_COLS <= 0 )); then
  RAW_COLS=76
fi

if (( RAW_COLS >= 68 )); then
  UI_MARGIN="  "
  UI_PAD=2
  UI_WIDTH=$((RAW_COLS - 4))
  if (( UI_WIDTH > 74 )); then
    UI_WIDTH=74
  fi
elif (( RAW_COLS >= 48 )); then
  UI_MARGIN=" "
  UI_PAD=1
  UI_WIDTH=$((RAW_COLS - 2))
else
  UI_MARGIN=""
  UI_PAD=1
  UI_WIDTH="$RAW_COLS"
  if (( UI_WIDTH < 30 )); then
    UI_WIDTH=30
  fi
fi

repeat_char() {
  local ch="$1"
  local count="$2"
  local out=""
  local i=0
  while (( i < count )); do
    out+="$ch"
    i=$((i + 1))
  done
  printf '%s' "$out"
}

UI_GRAD_COLORS_TC=(
  $'\033[38;2;97;175;239m'
  $'\033[38;2;106;205;230m'
  $'\033[38;2;86;194;182m'
  $'\033[38;2;118;207;138m'
  $'\033[38;2;238;202;108m'
)
UI_GRAD_COLORS_256=(
  $'\033[38;5;75m'
  $'\033[38;5;74m'
  $'\033[38;5;73m'
  $'\033[38;5;114m'
  $'\033[38;5;221m'
)
UI_GRAD_COLORS_16=(
  $'\033[94m'
  $'\033[96m'
  $'\033[36m'
  $'\033[92m'
  $'\033[93m'
)

gradient_text() {
  local text="$1"
  local bold="${2:-0}"
  local shift="${3:-0}"
  if [[ "${USE_COLOR:-0}" != "1" || -z "$text" ]]; then
    printf '%s' "$text"
    return 0
  fi
  local prefix=""
  if [[ "$bold" == "1" ]]; then
    prefix="${C_BOLD:-}"
  fi
  local len=${#text} i=0 idx=0 ch="" out=""
  local -a pal=()
  case "${UI_COLOR_TIER:-none}" in
    truecolor) pal=("${UI_GRAD_COLORS_TC[@]}") ;;
    256)       pal=("${UI_GRAD_COLORS_256[@]}") ;;
    *)         pal=("${UI_GRAD_COLORS_16[@]}") ;;
  esac
  local plen=${#pal[@]}
  local denom=$(( len > 1 ? len - 1 : 1 ))
  while (( i < len )); do
    ch="${text:i:1}"
    if [[ "$ch" == " " ]]; then
      out+=" "
    else
      if (( shift > 0 )); then
        idx=$(( ( (i + shift) * (plen - 1) / denom ) % plen ))
      else
        idx=$(( i * (plen - 1) / denom ))
      fi
      out+="${pal[$idx]}${prefix}${ch}"
    fi
    i=$((i + 1))
  done
  printf '%s%s' "$out" "${C_RESET:-}"
}

gradient_bar() {
  local ch="$1"
  local count="$2"
  local shift="${3:-0}"
  if (( count <= 0 )); then
    return 0
  fi
  if [[ "${USE_COLOR:-0}" != "1" ]]; then
    repeat_char "$ch" "$count"
    return 0
  fi
  local -a pal=()
  case "${UI_COLOR_TIER:-none}" in
    truecolor) pal=("${UI_GRAD_COLORS_TC[@]}") ;;
    256)       pal=("${UI_GRAD_COLORS_256[@]}") ;;
    *)         pal=("${UI_GRAD_COLORS_16[@]}") ;;
  esac
  local plen=${#pal[@]} i=0 idx=0 out=""
  local denom=$(( count > 1 ? count - 1 : 1 ))
  while (( i < count )); do
    if (( shift > 0 )); then
      idx=$(( ( (i + shift) * (plen - 1) / denom ) % plen ))
    else
      idx=$(( i * (plen - 1) / denom ))
    fi
    out+="${pal[$idx]}${ch}"
    i=$((i + 1))
  done
  printf '%s%s' "$out" "${C_RESET:-}"
}

can_animate_ui() {
  [[ "${USE_COLOR:-0}" == "1" && -t 4 && "${TERM:-dumb}" != "dumb" && -z "${NO_COLOR:-}" && -z "${CI:-}" ]]
}

ui_sleep() {
  sleep "${1:-0.01}" 2>/dev/null || true
}

ui_anim_tick() {
  return 0
}

ui_confirm_line() {
  local label="$1"
  local value="$2"
  local m="${UI_MARGIN-  }"
  if [[ "${USE_COLOR:-0}" == "1" ]]; then
    printf "%s${C_PILL_OK:-} ${G_OK:-+} ${C_RESET:-} ${C_TEXT:-}%s:${C_RESET:-} ${C_GREEN:-}${C_BOLD:-}%s${C_RESET:-}\n" "$m" "$label" "$value" >&4
  else
    printf "%s+  %s: %s\n" "$m" "$label" "$value" >&4
  fi
}

ui_pulse_launch() {
  local msg="$1"
  if [[ "${USE_COLOR:-0}" == "1" ]]; then
    printf "%s${C_PILL_OK:-} ${G_OK:-+} ${C_RESET:-} ${C_GREEN:-}${C_BOLD:-}%s${C_RESET:-}\n" "${UI_MARGIN-  }" "$msg" >&4
  else
    log_ok "$msg"
  fi
}

animate_rule_line() {
  local left_ch="$1"
  local right_ch="$2"
  local rule_ch="$3"
  local count="$4"
  local lead_nl="${5:-0}"
  local m="${UI_MARGIN-  }"
  local bc="${6:-${C_RULE:-}}"
  if (( lead_nl )); then printf "\n" >&4; fi
  printf "%s%b%s%s%s%b\n" "$m" "$bc" "$left_ch" "$(repeat_char "$rule_ch" "$count")" "$right_ch" "${C_RESET:-}" >&4
}

strip_ansi() {
  local s="$1"
  local esc=$'\033'
  local ansi_re="${esc}\[[0-9;]*m"
  while [[ "$s" =~ $ansi_re ]]; do
    s="${s//"${BASH_REMATCH[0]}"/}"
  done
  printf '%s' "$s"
}

leading_ansi() {
  local s="$1"
  local esc=$'\033'
  local ansi_re="^(${esc}\[[0-9;]*m)+"
  if [[ "$s" =~ $ansi_re ]]; then
    printf '%s' "${BASH_REMATCH[0]}"
  fi
}

visible_len() {
  local clean
  clean="$(strip_ansi "$1")"
  printf '%s' "${#clean}"
}

WRAPPED_LINES=()
wrap_words_to_lines() {
  local text="$1"
  local max_len="$2"
  WRAPPED_LINES=()
  if (( max_len < 1 )); then
    max_len=1
  fi
  if [[ -z "$text" ]]; then
    WRAPPED_LINES+=("")
    return 0
  fi

  local line=""
  local word=""
  local rest="$text"
  while [[ -n "$rest" ]]; do
    rest="${rest#"${rest%%[![:space:]]*}"}"
    if [[ -z "$rest" ]]; then
      break
    fi
    if [[ "$rest" == *" "* ]]; then
      word="${rest%% *}"
      rest="${rest#* }"
    else
      word="$rest"
      rest=""
    fi

    while (( ${#word} > max_len )); do
      if [[ -n "$line" ]]; then
        WRAPPED_LINES+=("$line")
        line=""
      fi
      WRAPPED_LINES+=("${word:0:max_len}")
      word="${word:max_len}"
    done

    if [[ -z "$word" ]]; then
      continue
    fi

    if [[ -z "$line" ]]; then
      line="$word"
    elif (( ${#line} + 1 + ${#word} <= max_len )); then
      line+=" $word"
    else
      WRAPPED_LINES+=("$line")
      line="$word"
    fi
  done

  if [[ -n "$line" ]]; then
    WRAPPED_LINES+=("$line")
  fi
  if (( ${#WRAPPED_LINES[@]} == 0 )); then
    WRAPPED_LINES+=("")
  fi
}

UI_PAD_STR="$(repeat_char " " "$UI_PAD")"
UI_INNER=$((UI_WIDTH - 2))
UI_CONTENT=$((UI_INNER - UI_PAD * 2))
if (( UI_CONTENT < 10 )); then
  UI_CONTENT=10
fi
UI_RULE="$(repeat_char "$G_H" "$UI_WIDTH")"
UI_BOX_RULE="$(repeat_char "$G_H" "$UI_INNER")"
UI_KV_PAD=16
UI_OPT_PAD=18
if (( UI_CONTENT < 42 )); then
  UI_KV_PAD=13
  UI_OPT_PAD=12
elif (( UI_CONTENT < 52 )); then
  UI_KV_PAD=14
  UI_OPT_PAD=15
fi
UI_KV_VAL_MAX=$((UI_CONTENT - UI_KV_PAD - 1))

card_top() {
  local title="${1:-}"
  local border_style="${2:-${C_RULE:-}}"
  local title_style="${3:-${C_WHITE:-}${C_BOLD:-}}"
  local m="${UI_MARGIN-  }"
  if [[ -z "$title" ]]; then
    animate_rule_line "$G_TL" "$G_TR" "$G_H" "$UI_INNER" 1 "$border_style"
    return 0
  fi
  local max_t=$((UI_INNER - 4))
  if (( max_t < 1 )); then
    max_t=1
  fi
  if (( ${#title} > max_t )); then
    title="${title:0:max_t}"
  fi
  local tlen=${#title}
  local fill=$((UI_INNER - tlen - 3))
  if (( fill < 1 )); then
    fill=1
  fi
  local right_bar
  right_bar="$(repeat_char "$G_H" "$fill")"
  printf "\n%s%b%s%s %b%s %b%s%s%b\n"     "$m" "$border_style" "$G_TL" "$G_H"     "$title_style" "$title"     "$border_style" "$right_bar" "$G_TR" "${C_RESET:-}" >&4
}

card_sep() {
  local border_style="${1:-${C_RULE:-}}"
  local m="${UI_MARGIN-  }"
  printf "%s%b%s%s%s%b\n" "$m" "$border_style" "$G_LT" "$UI_BOX_RULE" "$G_RT" "${C_RESET:-}" >&4
}

card_bottom() {
  local border_style="${1:-${C_RULE:-}}"
  animate_rule_line "$G_BL" "$G_BR" "$G_H" "$UI_INNER" 0 "$border_style"
}

card_row() {
  local left="$1"
  local right="${2:-}"
  local border_style="${3:-${C_RULE:-}}"
  local m="${UI_MARGIN-  }"
  local p="${UI_PAD_STR-  }"
  local left_len right_len gap pad
  left_len="$(visible_len "$left")"
  if [[ -n "$right" ]]; then
    right_len="$(visible_len "$right")"
    if (( left_len + right_len + 1 > UI_CONTENT )); then
      card_row "$left" "" "$border_style"
      if (( right_len <= UI_CONTENT )); then
        gap=$((UI_CONTENT - right_len))
        pad="$(repeat_char " " "$gap")"
        printf "%s%b%s%b%s%s%s%s%b%s%b\n"           "$m" "$border_style" "$G_V" "${C_RESET:-}" "$p"           "$pad" "$right" "$p"           "$border_style" "$G_V" "${C_RESET:-}" >&4
      else
        card_row_wrap "$(strip_ansi "$right")" "$(leading_ansi "$right")" "$border_style"
      fi
      return 0
    fi
    gap=$((UI_CONTENT - left_len - right_len))
    pad="$(repeat_char " " "$gap")"
    printf "%s%b%s%b%s%s%s%s%s%b%s%b\n"       "$m" "$border_style" "$G_V" "${C_RESET:-}" "$p"       "$left" "$pad" "$right" "$p"       "$border_style" "$G_V" "${C_RESET:-}" >&4
  else
    if (( left_len > UI_CONTENT )); then
      card_row_wrap "$(strip_ansi "$left")" "$(leading_ansi "$left")" "$border_style"
      return 0
    fi
    gap=$((UI_CONTENT - left_len))
    pad="$(repeat_char " " "$gap")"
    printf "%s%b%s%b%s%s%s%s%b%s%b\n"       "$m" "$border_style" "$G_V" "${C_RESET:-}" "$p"       "$left" "$pad" "$p"       "$border_style" "$G_V" "${C_RESET:-}" >&4
  fi
}

card_row_wrap() {
  local text="$1"
  local style="${2:-}"
  local border_style="${3:-${C_RULE:-}}"
  local indent="${4:-}"
  local avail=$((UI_CONTENT - ${#indent}))
  if (( avail < 8 )); then
    indent=""
    avail="$UI_CONTENT"
  fi
  wrap_words_to_lines "$text" "$avail"
  local ln
  for ln in "${WRAPPED_LINES[@]}"; do
    card_row "${indent}${style}${ln}${C_RESET:-}" "" "$border_style"
  done
}

card_kv() {
  local label="$1"
  local value="$2"
  local border_style="${3:-${C_RULE:-}}"
  local label_fmt val_len gap pad
  val_len="$(visible_len "$value")"
  local pad_w="$UI_KV_PAD"
  if (( ${#label} > pad_w )); then
    pad_w="${#label}"
  fi

  if (( UI_CONTENT >= pad_w + 1 + val_len )); then
    printf -v label_fmt "%-${pad_w}s" "$label"
    gap=$((UI_CONTENT - pad_w - 1 - val_len))
    pad="$(repeat_char " " "$gap")"
    card_row "${C_HINT:-}${label_fmt}${C_RESET:-} ${value}${pad}" "" "$border_style"
    return 0
  fi

  local plain_val val_style
  plain_val="$(strip_ansi "$value")"
  val_style="$(leading_ansi "$value")"
  if [[ -z "$val_style" ]]; then
    val_style="${C_WHITE:-}"
  fi
  local val_col_max=$((UI_CONTENT - pad_w - 1))

  if (( val_col_max >= 20 )); then
    printf -v label_fmt "%-${pad_w}s" "$label"
    local cont_indent
    cont_indent="$(repeat_char " " $((pad_w + 1)))"
    wrap_words_to_lines "$plain_val" "$val_col_max"
    local idx=0
    local ln
    for ln in "${WRAPPED_LINES[@]}"; do
      if (( idx == 0 )); then
        card_row "${C_HINT:-}${label_fmt}${C_RESET:-} ${val_style}${ln}${C_RESET:-}" "" "$border_style"
      else
        card_row "${cont_indent}${val_style}${ln}${C_RESET:-}" "" "$border_style"
      fi
      idx=$((idx + 1))
    done
  else
    card_row_wrap "$label" "${C_HINT:-}" "$border_style"
    card_row_wrap "$plain_val" "$val_style" "$border_style" "  "
  fi
}

card_sec() {
  local title="$1"
  local border_style="${2:-${C_RULE:-}}"
  local label="${G_DOT:-*} ${title}"
  if (( UI_CONTENT >= ${#label} + 4 )); then
    local dash=$((UI_CONTENT - ${#label} - 2))
    local rule
    rule="$(repeat_char "$G_H" "$dash")"
    card_row "${C_INDIGO:-}${C_BOLD:-}${G_DOT:-*} ${C_TEAL:-}${C_BOLD:-}${title}${C_RESET:-}  ${border_style}${rule}${C_RESET:-}" "" "$border_style"
  else
    card_row_wrap "$label" "${C_TEAL:-}${C_BOLD:-}" "$border_style"
  fi
}

card_option() {
  local idx="$1"
  local title="$2"
  local desc="$3"
  local is_default="${4:-0}"
  local border_style="${5:-${C_RULE:-}}"
  local tag_plain=""
  local tag_styled=""
  if [[ "$is_default" == "1" ]]; then
    if [[ "${USE_COLOR:-0}" == "1" ]]; then
      tag_plain=" default "
      tag_styled="${C_PILL_DEF:-} default ${C_RESET:-}"
    else
      tag_plain="default"
      tag_styled="default"
    fi
  fi
  local need_tag=0
  if [[ -n "$tag_plain" ]]; then
    need_tag=$(( ${#tag_plain} + 2 ))
  fi

  local idx_badge
  if [[ "$is_default" == "1" ]]; then
    if [[ "${USE_COLOR:-0}" == "1" ]]; then
      idx_badge="${C_PILL_NUM:-} ${idx} ${C_RESET:-}"
    else
      idx_badge="[${idx}]"
    fi
  else
    if [[ "${USE_COLOR:-0}" == "1" ]]; then
      if [[ "$idx" == "2" && "$title" == *"Uninstall"* ]]; then
        idx_badge="${C_PILL_ERR:-} ${idx} ${C_RESET:-}"
      else
        idx_badge="${C_PILL_ACCENT:-} ${idx} ${C_RESET:-}"
      fi
    else
      idx_badge="[${idx}]"
    fi
  fi

  local title_color="${C_TEAL:-}${C_BOLD:-}"
  if [[ "$is_default" == "1" ]]; then
    title_color="${C_ACCENT:-}${C_BOLD:-}"
  elif [[ "$title" == *"Uninstall"* ]]; then
    title_color="${C_RED:-}${C_BOLD:-}"
  fi

  local one_line_len=$((5 + UI_OPT_PAD + 2 + ${#desc} + need_tag))
  if (( ${#title} <= UI_OPT_PAD && one_line_len <= UI_CONTENT )); then
    local title_fmt
    printf -v title_fmt "%-${UI_OPT_PAD}s" "$title"
    local left_styled="${idx_badge}  ${title_color}${title_fmt}${C_RESET:-}  ${C_TEXT:-}${desc}${C_RESET:-}"
    card_row "$left_styled" "$tag_styled" "$border_style"
    return 0
  fi

  local head_plain_len=$((5 + ${#title} + need_tag))
  if (( head_plain_len <= UI_CONTENT )); then
    local head_left="${idx_badge}  ${title_color}${title}${C_RESET:-}"
    card_row "$head_left" "$tag_styled" "$border_style"
  else
    local title_text="$title"
    if [[ -n "$tag_plain" ]]; then
      title_text+=" (default)"
    fi
    local first=1
    wrap_words_to_lines "$title_text" $((UI_CONTENT - 5))
    local ln
    for ln in "${WRAPPED_LINES[@]}"; do
      if (( first == 1 )); then
        card_row "${idx_badge}  ${title_color}${ln}${C_RESET:-}" "" "$border_style"
        first=0
      else
        card_row "     ${title_color}${ln}${C_RESET:-}" "" "$border_style"
      fi
    done
  fi
  if [[ -n "$desc" ]]; then
    card_row_wrap "$desc" "${C_TEXT:-}" "$border_style" "     "
  fi
}

log_info() {
  if [[ "${USE_COLOR:-0}" == "1" ]]; then
    printf "%s${C_PILL_ACCENT:-} i ${C_RESET:-} ${C_TEXT:-}%s${C_RESET:-}\n" "${UI_MARGIN-  }" "$1" >&4
  else
    printf "%s*  %s\n" "${UI_MARGIN-  }" "$1" >&4
  fi
}

log_ok() {
  if [[ "${USE_COLOR:-0}" == "1" ]]; then
    printf "%s${C_PILL_OK:-} ${G_OK:-+} ${C_RESET:-} ${C_GREEN:-}${C_BOLD:-}%s${C_RESET:-}\n" "${UI_MARGIN-  }" "$1" >&4
  else
    printf "%s+  %s\n" "${UI_MARGIN-  }" "$1" >&4
  fi
}

log_warn() {
  if [[ "${USE_COLOR:-0}" == "1" ]]; then
    printf "%s${C_PILL_WARN:-} ! ${C_RESET:-} ${C_YELLOW:-}${C_BOLD:-}%s${C_RESET:-}\n" "${UI_MARGIN-  }" "$1" >&4
  else
    printf "%s!  %s\n" "${UI_MARGIN-  }" "$1" >&4
  fi
}

log_err() {
  if [[ "${USE_COLOR:-0}" == "1" ]]; then
    printf "%s${C_PILL_ERR:-} x ${C_RESET:-} ${C_RED:-}${C_BOLD:-}%s${C_RESET:-}\n" "${UI_MARGIN-  }" "$1" >&2
  else
    printf "%sx  %s\n" "${UI_MARGIN-  }" "$1" >&2
  fi
}

_PREV_STEP_FILLED=0
step_header() {
  local num="$1"
  local total="$2"
  local title="$3"
  local m="${UI_MARGIN-  }"
  local n=$((10#$num))
  local t=$((10#$total))
  local pct=$((100 * n / t))
  local filled=$((UI_WIDTH * n / t))
  local empty=$((UI_WIDTH - filled))
  local bar_todo=""
  bar_todo="$(repeat_char "$G_H" "$empty")"
  local tag_plain tag_styled
  printf -v tag_plain "[%s/%s]" "$num" "$total"
  tag_styled="${C_ACCENT:-}${C_BOLD:-}${tag_plain}${C_RESET:-}"
  if [[ "${USE_COLOR:-0}" == "1" ]]; then
    tag_plain=" ${tag_plain} "
    tag_styled="${C_PILL_ACCENT:-}${tag_plain}${C_RESET:-}"
  fi
  local left_plain="${tag_plain}  ${title}"
  local right_plain="${pct}%"
  local gap=$((UI_WIDTH - ${#left_plain} - ${#right_plain}))
  if (( gap >= 1 )); then
    local pad
    pad="$(repeat_char " " "$gap")"
    printf "\n%s%b  ${C_BOLD:-}${C_WHITE:-}%s${C_RESET:-}%s${C_CYAN:-}${C_BOLD:-}%s%%${C_RESET:-}\n" "$m" "$tag_styled" "$title" "$pad" "$pct" >&4
  else
    local tag_gap=$((UI_WIDTH - ${#tag_plain} - ${#right_plain}))
    if (( tag_gap < 1 )); then
      tag_gap=1
    fi
    local tpad
    tpad="$(repeat_char " " "$tag_gap")"
    printf "\n%s%b%s${C_CYAN:-}${C_BOLD:-}%s%%${C_RESET:-}\n" "$m" "$tag_styled" "$tpad" "$pct" >&4
    wrap_words_to_lines "$title" "$UI_WIDTH"
    local ln
    for ln in "${WRAPPED_LINES[@]}"; do
      printf "%s${C_BOLD:-}${C_WHITE:-}%s${C_RESET:-}\n" "$m" "$ln" >&4
    done
  fi
  if can_animate_ui && (( filled > 2 )); then
    local cur="${_PREV_STEP_FILLED:-0}" mid=0
    if (( cur >= filled )); then cur=0; fi
    mid=$(( (cur + filled) / 2 ))
    printf "\033[?25l" >&4 2>/dev/null || true
    if (( mid > cur && mid < filled )); then
      printf "\r%s${C_ACCENT:-}%s${C_RULE:-}%s${C_RESET:-}" "$m" "$(repeat_char "$G_BAR" "$mid")" "$(repeat_char "$G_H" $((UI_WIDTH - mid)))" >&4
      sleep 0.015 2>/dev/null || true
    fi
    printf "\r%s%s${C_RULE:-}%s${C_RESET:-}\033[?25h\n" "$m" "$(gradient_bar "$G_BAR" "$filled")" "$bar_todo" >&4
  else
    local bar_done
    bar_done="$(gradient_bar "$G_BAR" "$filled")"
    printf "%s%s${C_RULE:-}%s${C_RESET:-}\n" "$m" "$bar_done" "$bar_todo" >&4
  fi
  _PREV_STEP_FILLED="$filled"
}

TMP_WORKDIR=""
TMP_PAYLOAD=""
TMP_RESP=""
TMP_SCRIPT=""
TMP_UNINSTALL_PAYLOAD=""
TMP_UNINSTALL_RESP=""
TMP_UNINSTALL_SCRIPT=""
cleanup_cli() {
  if [[ -t 4 && "${USE_COLOR:-0}" == "1" ]]; then
    printf "\033[?25h" >&4 2>/dev/null || true
  fi
  tty_restore 2>/dev/null || true
  rm -f "${TMP_PAYLOAD:-}" "${TMP_RESP:-}" "${TMP_SCRIPT:-}" "${TMP_SCRIPT:-}.raw" "${TMP_UNINSTALL_PAYLOAD:-}" "${TMP_UNINSTALL_RESP:-}" "${TMP_UNINSTALL_SCRIPT:-}" "${TMP_UNINSTALL_SCRIPT:-}.raw" 2>/dev/null || true
}
trap cleanup_cli EXIT INT TERM

if [[ "${EUID}" -ne 0 ]]; then
  log_err "Skrip ini harus dijalankan sebagai root (atau dengan sudo)."
  printf "%s${C_MUTED:-}Contoh:${C_RESET:-} ${C_CYAN:-}sudo bash <(curl -fsSL \"${CMNTY_API_BASE}\")${C_RESET:-}\n" "${UI_MARGIN-  }" >&2
  exit 1
fi

if ! command -v curl >/dev/null 2>&1; then
  log_warn "curl belum terpasang. Memasang curl..."
  apt-get update -y >/dev/null 2>&1 && apt-get install -y curl >/dev/null 2>&1
fi

cmnty_pick_workdir() {
  local d avail_kb probe best_dir="" best_kb=-1
  local -a candidates=("/var/tmp" "/root/.cache" "${TMPDIR:-}" "/tmp" ".")
  for d in "${candidates[@]}"; do
    [[ -n "$d" ]] || continue
    d="${d%/}"
    [[ -n "$d" ]] || d="/"
    mkdir -p "$d" 2>/dev/null || continue
    probe="${d}/.cmnty-probe-$$"
    if ! ( : > "$probe" ) 2>/dev/null; then
      continue
    fi
    rm -f "$probe" 2>/dev/null || true
    avail_kb="$(df -Pk "$d" 2>/dev/null | awk 'NR==2 {print $4}' || true)"
    if [[ "$avail_kb" =~ ^[0-9]+$ ]]; then
      if (( avail_kb >= 4096 )); then
        printf '%s' "$d"
        return 0
      fi
      if (( avail_kb > best_kb )); then
        best_kb="$avail_kb"
        best_dir="$d"
      fi
    elif [[ -z "$best_dir" ]]; then
      best_dir="$d"
    fi
  done
  printf '%s' "${best_dir:-/tmp}"
}

cmnty_post_fetch_script() {
  local url="$1"
  local payload_file="$2"
  local out_file="$3"
  local label="$4"
  local raw_file="${out_file}.raw"
  local curl_rc=0 http_code="" last_line=""
  rm -f "$raw_file" 2>/dev/null || true
  chmod 700 "$out_file" 2>/dev/null || true

  if declare -F can_animate_ui >/dev/null 2>&1 && can_animate_ui; then
    local -a _sf=("â ‹" "â ™" "â ¹" "â ¸" "â ¼" "â ´" "â ¦" "â §" "â ‡" "â ")
    if [[ "${USE_UTF8:-0}" != "1" ]]; then _sf=("|" "/" "-" "\\"); fi
    printf "\033[?25l" >&4 2>/dev/null || true
    (
      curl -sS --max-time 60 \
        -w $'\n__CMNTY_HTTP_STATUS__:%{http_code}\n' \
        -X POST \
        -H 'Content-Type: application/json' \
        --data-binary @- \
        "$url" < "$payload_file" > "$raw_file"
    ) &
    local _cpid=$! _si=0 _fc=${#_sf[@]} _sec_t=0
    while kill -0 "$_cpid" 2>/dev/null; do
      _sec_t=$(( (_si * 8 + 5) / 10 ))
      printf "\r\033[2K%s${C_ACCENT:-}%s${C_RESET:-}  ${C_TEXT:-}%s...${C_RESET:-}  ${C_MUTED:-}%d.%ds${C_RESET:-}" \
        "${UI_MARGIN-  }" "${_sf[$((_si % _fc))]}" "$label" $((_sec_t / 10)) $((_sec_t % 10)) >&4
      _si=$((_si + 1))
      sleep 0.08 2>/dev/null || break
    done
    wait "$_cpid" || curl_rc=$?
    printf "\r\033[2K\033[?25h" >&4 2>/dev/null || true
  else
    curl -sS --max-time 60 \
      -w $'\n__CMNTY_HTTP_STATUS__:%{http_code}\n' \
      -X POST \
      -H 'Content-Type: application/json' \
      --data-binary @- \
      "$url" < "$payload_file" > "$raw_file" || curl_rc=$?
  fi

  if [[ "$curl_rc" -ne 0 ]]; then
    log_err "Gagal ${label} (curl exit ${curl_rc})."
    if [[ "$curl_rc" -eq 23 ]]; then
      local out_dir avail_mb=""
      out_dir="$(dirname "$out_file")"
      avail_mb="$(df -Pm "$out_dir" 2>/dev/null | awk 'NR==2 {print $4}' || true)"
      log_err "Ruang penyimpanan atau izin tulis pada ${out_dir} tidak mencukupi (tersisa: ${avail_mb:-?} MB)."
    fi
    rm -f "$raw_file" 2>/dev/null || true
    return 1
  fi

  last_line="$(tail -n 1 "$raw_file" 2>/dev/null | tr -d '\r' || true)"
  if [[ "$last_line" == __CMNTY_HTTP_STATUS__:* ]]; then
    http_code="${last_line#__CMNTY_HTTP_STATUS__:}"
    sed '$d' "$raw_file" > "$out_file"
  else
    http_code="200"
    mv -f "$raw_file" "$out_file"
  fi
  rm -f "$raw_file" 2>/dev/null || true

  if [[ "$http_code" != "200" ]]; then
    log_err "Gagal ${label} (HTTP ${http_code})."
    printf "%s${C_RED:-}" "${UI_MARGIN-  }" >&2
    cat "$out_file" >&2 || true
    printf "${C_RESET:-}\n" >&2
    return 1
  fi

  if ! head -n 1 "$out_file" | grep -q '^#!/usr/bin/env bash'; then
    log_err "Respons server tidak valid."
    printf "${C_MUTED:-}" "${UI_MARGIN-  }" >&2
    head -n 20 "$out_file" >&2 || true
    printf "${C_RESET:-}\n" >&2
    return 1
  fi

  chmod 700 "$out_file"
  return 0
}

trim_str() {
  local s="$1"
  s="${s//$'\r'/}"
  local esc=$'\033'
  local ansi_re="${esc}(\[[0-9;?]*[A-Za-z~]|O[A-Za-z])"
  while [[ "$s" =~ $ansi_re ]]; do
    s="${s//"${BASH_REMATCH[0]}"/}"
  done
  local bs=$'\x08'
  local del=$'\x7f'
  local out=""
  local i ch
  for (( i=0; i<${#s}; i++ )); do
    ch="${s:i:1}"
    if [[ "$ch" == "$bs" || "$ch" == "$del" ]]; then
      if (( ${#out} > 0 )); then
        out="${out:0:${#out}-1}"
      fi
    else
      out+="$ch"
    fi
  done
  s="$out"
  s="${s#"${s%%[![:space:]]*}"}"
  s="${s%"${s##*[![:space:]]}"}"
  printf '%s' "$s"
}

json_str() {
  local s="$1"
  s="${s//\\/\\\\}"
  s="${s//\"/\\\"}"
  s="${s//$'\n'/\\n}"
  s="${s//$'\r'/\\r}"
  s="${s//$'\t'/\\t}"
  printf '"%s"' "$s"
}

read_tty_line() {
  local __rl_var="$1"
  local __rl_mode="${2:-visible}"
  local __rl_val=""
  local __rl_rc=0
  if [[ "$__rl_mode" == "secret" && "${TTY_MODE:-stdin}" == "tty" && -t 3 ]]; then
    if command -v stty >/dev/null 2>&1; then
      stty -echo icanon icrnl <&3 2>/dev/null || true
      while true; do
        __rl_rc=0
        IFS= read -r __rl_val <&3 || __rl_rc=$?
        if (( __rl_rc == 0 )); then
          break
        fi
        if (( __rl_rc > 128 )); then
          stty -echo icanon icrnl <&3 2>/dev/null || true
          continue
        fi
        __rl_val=""
        break
      done
      stty echo icanon icrnl <&3 2>/dev/null || true
    else
      IFS= read -r -s __rl_val <&3 || __rl_val=""
    fi
    printf "\n" >&4
  else
    if [[ "$__rl_mode" != "secret" ]]; then
      tty_ensure_cooked
    fi
    while true; do
      __rl_rc=0
      IFS= read -r __rl_val <&3 || __rl_rc=$?
      if (( __rl_rc == 0 )); then
        break
      fi
      if (( __rl_rc > 128 )); then
        if [[ "$__rl_mode" != "secret" ]]; then
          tty_ensure_cooked
        fi
        continue
      fi
      __rl_val=""
      break
    done
  fi
  printf -v "$__rl_var" '%s' "$__rl_val"
}

prompt_input() {
  local __p_var="$1"
  local __p_label="$2"
  local __p_default="$3"
  local __p_val=""
  if [[ -n "$__p_default" ]]; then
    printf "  ${C_ACCENT:-}${C_BOLD:-}%s${C_RESET:-} ${C_WHITE:-}${C_BOLD:-}%s${C_RESET:-} ${C_CYAN:-}[%s]${C_RESET:-}${C_MUTED:-}:${C_RESET:-} " "${G_PROMPT:->}" "$__p_label" "$__p_default" >&4 2>/dev/null || printf "  > %s [%s]: " "$__p_label" "$__p_default"
  else
    printf "  ${C_ACCENT:-}${C_BOLD:-}%s${C_RESET:-} ${C_WHITE:-}${C_BOLD:-}%s${C_RESET:-}${C_MUTED:-}:${C_RESET:-} " "${G_PROMPT:->}" "$__p_label" >&4 2>/dev/null || printf "  > %s: " "$__p_label"
  fi
  read_tty_line __p_val visible
  __p_val="$(trim_str "$__p_val")"
  if [[ -z "$__p_val" ]]; then
    __p_val="$__p_default"
  fi
  printf -v "$__p_var" '%s' "$__p_val"
}

prompt_secret() {
  local __ps_var="$1"
  local __ps_label="$2"
  local __ps_hint="${3:-input tersembunyi, kosongkan untuk otomatis}"
  local __ps_val=""
  printf "  ${C_ACCENT:-}${C_BOLD:-}%s${C_RESET:-} ${C_WHITE:-}${C_BOLD:-}%s${C_RESET:-} ${C_INDIGO:-}(%s)${C_RESET:-}${C_MUTED:-}:${C_RESET:-} " "${G_PROMPT:->}" "$__ps_label" "$__ps_hint" >&4 2>/dev/null || printf "  > %s (%s): " "$__ps_label" "$__ps_hint"
  read_tty_line __ps_val secret
  __ps_val="$(trim_str "$__ps_val")"
  printf -v "$__ps_var" '%s' "$__ps_val"
}

prompt_yn() {
  local __py_var="$1"
  local __py_label="$2"
  local __py_default="${3:-Y}"
  local __py_hint="Y/n"
  if [[ "$__py_default" == "n" || "$__py_default" == "N" ]]; then
    __py_hint="y/N"
  fi
  local __py_styled_hint="[${__py_hint}]"
  if [[ "${USE_COLOR:-0}" == "1" ]]; then
    if [[ "$__py_default" == "n" || "$__py_default" == "N" ]]; then
      __py_styled_hint="${C_RULE:-}[${C_GREEN:-}y${C_RULE:-}/${C_RED:-}${C_BOLD:-}N${C_RESET:-}${C_RULE:-}]${C_RESET:-}"
    else
      __py_styled_hint="${C_RULE:-}[${C_GREEN:-}${C_BOLD:-}Y${C_RESET:-}${C_RULE:-}/${C_RED:-}n${C_RULE:-}]${C_RESET:-}"
    fi
  fi
  local __py_ans=""
  local __py_lc=""
  while true; do
    printf "  ${C_ACCENT:-}${C_BOLD:-}%s${C_RESET:-} ${C_WHITE:-}${C_BOLD:-}%s${C_RESET:-} %b${C_MUTED:-}:${C_RESET:-} " "${G_PROMPT:->}" "$__py_label" "$__py_styled_hint" >&4 2>/dev/null || printf "  > %s [%s]: " "$__py_label" "$__py_hint"
    read_tty_line __py_ans visible
    __py_ans="$(trim_str "$__py_ans")"
    if [[ -z "$__py_ans" ]]; then
      __py_ans="$__py_default"
    fi
    __py_lc="${__py_ans,,}"
    case "$__py_lc" in
      y|yes|ya|iya|1) printf -v "$__py_var" '%s' "true"; return 0 ;;
      n|no|tidak|ngga|nggak|ga|gak|0) printf -v "$__py_var" '%s' "false"; return 0 ;;
      *)
        if declare -F log_warn >/dev/null 2>&1; then
          log_warn "Masukkan y atau n."
        else
          printf "  ${C_YELLOW:-}Masukkan y atau n.${C_RESET:-}\n" >&4 2>/dev/null || true
        fi
        ;;
    esac
  done
}

prompt_port() {
  local __pp_var="$1"
  local __pp_label="$2"
  local __pp_default="$3"
  local __pp_val=""
  while true; do
    prompt_input __pp_val "$__pp_label" "$__pp_default"
    if [[ "$__pp_val" =~ ^[0-9]+$ ]] && (( 10#$__pp_val >= 1 && 10#$__pp_val <= 65535 )); then
      printf -v "$__pp_var" '%s' "$((10#$__pp_val))"
      return 0
    fi
    if declare -F log_warn >/dev/null 2>&1; then
      log_warn "Port harus berupa angka 1-65535."
    else
      printf "  ${C_YELLOW:-}Port harus berupa angka 1-65535.${C_RESET:-}\n" >&4 2>/dev/null || true
    fi
  done
}

prompt_num() {
  local __pn_var="$1"
  local __pn_label="$2"
  local __pn_default="$3"
  local __pn_min="${4:-0}"
  local __pn_val=""
  while true; do
    prompt_input __pn_val "$__pn_label" "$__pn_default"
    if [[ "$__pn_val" =~ ^[0-9]+$ ]] && (( 10#$__pn_val >= __pn_min )); then
      printf -v "$__pn_var" '%s' "$((10#$__pn_val))"
      return 0
    fi
    if declare -F log_warn >/dev/null 2>&1; then
      log_warn "Masukkan angka minimal ${__pn_min}."
    else
      printf "  ${C_YELLOW:-}Masukkan angka minimal ${__pn_min}.${C_RESET:-}\n" >&4 2>/dev/null || true
    fi
  done
}

normalize_domain() {
  local d="$1"
  d="${d#http://}"
  d="${d#https://}"
  d="${d%%/*}"
  d="${d%%\?*}"
  d="${d%%#*}"
  d="${d%%:*}"
  d="${d%.}"
  printf '%s' "${d,,}"
}

extract_cf_token() {
  local raw="$1"
  local re='(--token|service[[:space:]]+install)[[:space:]]+["'\'']?([A-Za-z0-9+/_=-]{24,})["'\'']?'
  if [[ "$raw" =~ $re ]]; then
    printf '%s' "${BASH_REMATCH[2]}"
  else
    raw="${raw#\"}"
    raw="${raw%\"}"
    raw="${raw#"'"}"
    raw="${raw%"'"}"
    printf '%s' "$raw"
  fi
}

is_valid_ipv4() {
  local ip="$1"
  [[ "$ip" =~ ^([0-9]{1,3}\.){3}[0-9]{1,3}$ ]] || return 1
  local o1 o2 o3 o4
  IFS='.' read -r o1 o2 o3 o4 <<< "$ip"
  (( o1 <= 255 && o2 <= 255 && o3 <= 255 && o4 <= 255 ))
}

is_private_or_cgnat_ipv4() {
  local ip="$1"
  is_valid_ipv4 "$ip" || return 1
  local o1 o2 _o3 _o4
  IFS='.' read -r o1 o2 _o3 _o4 <<< "$ip"
  if (( o1 == 10 || o1 == 127 || o1 == 0 )); then
    return 0
  fi
  if (( o1 == 169 && o2 == 254 )); then
    return 0
  fi
  if (( o1 == 172 && o2 >= 16 && o2 <= 31 )); then
    return 0
  fi
  if (( o1 == 192 && o2 == 168 )); then
    return 0
  fi
  if (( o1 == 100 && o2 >= 64 && o2 <= 127 )); then
    return 0
  fi
  return 1
}

detect_local_ipv4() {
  local lip=""
  if command -v ip >/dev/null 2>&1; then
    lip="$(ip -4 route get 1.1.1.1 2>/dev/null | awk '{for(i=1;i<=NF;i++) if($i=="src") {print $(i+1); exit}}' || true)"
  fi
  if ! is_valid_ipv4 "$lip" && command -v hostname >/dev/null 2>&1; then
    lip="$(hostname -I 2>/dev/null | awk '{for(i=1;i<=NF;i++) if($i ~ /^([0-9]{1,3}\.){3}[0-9]{1,3}$/ && $i !~ /^127\./) {print $i; exit}}' || true)"
  fi
  printf '%s' "$lip"
}

detect_vps_type() {
  local pub_ip="$1"
  local fallback_type="nat"
  local local_ip=""
  local virt=""
  local dmi_vendor=""
  local dmi_product=""

  local_ip="$(detect_local_ipv4)"
  if command -v systemd-detect-virt >/dev/null 2>&1; then
    virt="$(systemd-detect-virt 2>/dev/null || true)"
  elif [[ -d /proc/vz && ! -d /proc/bc ]]; then
    virt="openvz"
  fi
  if [[ -r /sys/class/dmi/id/sys_vendor ]]; then
    dmi_vendor="$(tr -d '\0' < /sys/class/dmi/id/sys_vendor 2>/dev/null || true)"
  fi
  if [[ -r /sys/class/dmi/id/product_name ]]; then
    dmi_product="$(tr -d '\0' < /sys/class/dmi/id/product_name 2>/dev/null || true)"
  fi

  DETECTED_VPS_TYPE="$fallback_type"
  DETECTED_VPS_REASON="preset bawaan"

  if is_valid_ipv4 "$local_ip"; then
    if ! is_private_or_cgnat_ipv4 "$local_ip"; then
      DETECTED_VPS_TYPE="standard"
      DETECTED_VPS_REASON="IP publik langsung ($local_ip)"
      return 0
    fi

    if [[ "$virt" == "lxc" || "$virt" == "openvz" || "$virt" == "systemd-nspawn" || "$virt" == "docker" || "$virt" == "podman" ]]; then
      DETECTED_VPS_TYPE="nat"
      DETECTED_VPS_REASON="container $virt ($local_ip)"
      return 0
    fi

    local cloud_sig="${dmi_vendor} ${dmi_product}"
    if [[ "$cloud_sig" =~ Amazon|EC2|Google|Microsoft|Azure|Oracle|Alibaba ]]; then
      DETECTED_VPS_TYPE="standard"
      DETECTED_VPS_REASON="cloud VM 1:1 NAT ($local_ip)"
      return 0
    fi

    DETECTED_VPS_TYPE="nat"
    DETECTED_VPS_REASON="IP privat ($local_ip)"
    return 0
  fi
}

detect_os_target() {
  local info="" id="" ver="" codename="" pretty=""
  if [[ -r /etc/os-release ]]; then
    info="$(
      ID=""; VERSION_ID=""; VERSION_CODENAME=""; UBUNTU_CODENAME=""; PRETTY_NAME=""
      source /etc/os-release 2>/dev/null || true
      printf '%s|%s|%s|%s' "${ID:-}" "${VERSION_ID:-}" "${VERSION_CODENAME:-${UBUNTU_CODENAME:-}}" "${PRETTY_NAME:-}"
    )"
    IFS='|' read -r id ver codename pretty <<< "$info"
    id="${id,,}"
    ver="${ver,,}"
    codename="${codename,,}"
    pretty="${pretty,,}"
  fi
  case "$id:$ver" in
    ubuntu:26.*) echo "ubuntu-26.04" ;;
    ubuntu:24.*) echo "ubuntu-24.04" ;;
    ubuntu:22.*) echo "ubuntu-22.04" ;;
    debian:13*)  echo "debian-13" ;;
    debian:12*)  echo "debian-12" ;;
    debian:11*)  echo "debian-11" ;;
    *)
      case "$codename:$pretty" in
        *resolute*) echo "ubuntu-26.04" ;;
        *noble*)    echo "ubuntu-24.04" ;;
        *jammy*)    echo "ubuntu-22.04" ;;
        *trixie*|*forky*|*sid*) echo "debian-13" ;;
        *bookworm*) echo "debian-12" ;;
        *bullseye*) echo "debian-11" ;;
        *)
          if [[ "$id" == "debian" || "$pretty" == *debian* ]]; then
            case "$ver" in
              11*) echo "debian-11" ;;
              12*) echo "debian-12" ;;
              *)   echo "debian-13" ;;
            esac
          elif [[ "$ver" =~ ^2[5-9] ]]; then
            echo "ubuntu-26.04"
          elif [[ "$ver" =~ ^2[34] ]]; then
            echo "ubuntu-24.04"
          else
            echo "ubuntu-22.04"
          fi
          ;;
      esac
      ;;
  esac
}

detect_public_ip() {
  local ip=""
  ip="$(curl -4 -fsSL --max-time 4 https://api.ipify.org 2>/dev/null || true)"
  ip="${ip//[[:space:]]/}"
  if is_valid_ipv4 "$ip"; then
    printf '%s' "$ip"
    return 0
  fi
  ip="$(curl -4 -fsSL --max-time 4 https://ifconfig.me 2>/dev/null || true)"
  ip="${ip//[[:space:]]/}"
  if is_valid_ipv4 "$ip"; then
    printf '%s' "$ip"
    return 0
  fi
  printf '%s' ''
}

detect_ssh_port() {
  local fallback="$1"
  if [[ -n "${SSH_CONNECTION:-}" ]]; then
    local conn_port=""
    read -r _ _ _ conn_port <<< "$SSH_CONNECTION"
    if [[ "$conn_port" =~ ^[0-9]+$ ]] && (( conn_port >= 1 && conn_port <= 65535 )); then
      printf '%s' "$conn_port"
      return 0
    fi
  fi
  if command -v sshd >/dev/null 2>&1; then
    local cfg_port=""
    cfg_port="$(sshd -T 2>/dev/null | awk '/^port[[:space:]]+[0-9]+$/ {print $2; exit}' || true)"
    if [[ "$cfg_port" =~ ^[0-9]+$ ]] && (( cfg_port >= 1 && cfg_port <= 65535 )); then
      printf '%s' "$cfg_port"
      return 0
    fi
  fi
  local file_port=""
  file_port="$(awk '/^[[:space:]]*Port[[:space:]]+[0-9]+/ {p=$2} END {print p}' /etc/ssh/sshd_config /etc/ssh/sshd_config.d/*.conf 2>/dev/null || true)"
  if [[ "$file_port" =~ ^[0-9]+$ ]] && (( file_port >= 1 && file_port <= 65535 )); then
    printf '%s' "$file_port"
    return 0
  fi
  printf '%s' "$fallback"
}

detect_arch() {
  uname -m 2>/dev/null || printf '%s' "x86_64"
}

detect_cpu_cores() {
  local host_cores="" cg_cores="" q="" p=""
  if command -v nproc >/dev/null 2>&1; then
    host_cores="$(nproc 2>/dev/null || true)"
  elif [[ -r /proc/cpuinfo ]]; then
    host_cores="$(grep -c '^processor' /proc/cpuinfo 2>/dev/null || true)"
  fi
  if [[ -r /sys/fs/cgroup/cpu.max ]]; then
    read -r q p < /sys/fs/cgroup/cpu.max 2>/dev/null || true
    if [[ "$q" =~ ^[0-9]+$ && "$p" =~ ^[0-9]+$ ]] && (( q > 0 && p > 0 )); then
      cg_cores=$(( (q + p - 1) / p ))
    fi
  elif [[ -r /sys/fs/cgroup/cpu/cpu.cfs_quota_us && -r /sys/fs/cgroup/cpu/cpu.cfs_period_us ]]; then
    q="$(cat /sys/fs/cgroup/cpu/cpu.cfs_quota_us 2>/dev/null || true)"
    p="$(cat /sys/fs/cgroup/cpu/cpu.cfs_period_us 2>/dev/null || true)"
    if [[ "$q" =~ ^[0-9]+$ && "$p" =~ ^[0-9]+$ ]] && (( q > 0 && p > 0 )); then
      cg_cores=$(( (q + p - 1) / p ))
    fi
  fi
  if [[ "$cg_cores" =~ ^[0-9]+$ ]] && (( cg_cores > 0 )); then
    if [[ "$host_cores" =~ ^[0-9]+$ ]] && (( host_cores > 0 && host_cores < cg_cores )); then
      printf '%s' "$host_cores"
    else
      printf '%s' "$cg_cores"
    fi
    return 0
  fi
  if [[ "$host_cores" =~ ^[0-9]+$ ]] && (( host_cores > 0 )); then
    printf '%s' "$host_cores"
  fi
}

detect_cpu_model() {
  if [[ -r /proc/cpuinfo ]]; then
    awk -F: '/^(model name|Hardware|Processor)[[:space:]]*:/ {
      val = $2
      sub(/^[[:space:]]+/, "", val)
      sub(/[[:space:]]+$/, "", val)
      gsub(/\(R\)|\(TM\)|CPU|@.*/, "", val)
      gsub(/[[:space:]]+/, " ", val)
      sub(/^[[:space:]]+/, "", val)
      sub(/[[:space:]]+$/, "", val)
      if (length(val) > 0) {
        print val
        exit
      }
    }' /proc/cpuinfo 2>/dev/null || true
  fi
}

detect_cpu_usage_pct() {
  if [[ ! -r /proc/stat ]]; then
    return 0
  fi
  local u1 n1 s1 i1 w1 q1 sq1 st1 _
  local u2 n2 s2 i2 w2 q2 sq2 st2 _
  read -r _ u1 n1 s1 i1 w1 q1 sq1 st1 _ < /proc/stat 2>/dev/null || return 0
  sleep 0.2 2>/dev/null || return 0
  read -r _ u2 n2 s2 i2 w2 q2 sq2 st2 _ < /proc/stat 2>/dev/null || return 0
  local idle1=$(( i1 + w1 ))
  local idle2=$(( i2 + w2 ))
  local tot1=$(( u1 + n1 + s1 + i1 + w1 + q1 + sq1 + st1 ))
  local tot2=$(( u2 + n2 + s2 + i2 + w2 + q2 + sq2 + st2 ))
  local dt=$(( tot2 - tot1 ))
  local di=$(( idle2 - idle1 ))
  if (( dt > 0 )); then
    local used=$(( dt - di ))
    if (( used < 0 )); then used=0; fi
    if (( used > dt )); then used=$dt; fi
    printf '%d' $(( (used * 100 + dt / 2) / dt ))
  fi
}

format_kb_human() {
  local kb="${1:-0}"
  awk -v k="$kb" 'BEGIN {
    if (k >= 1048576) {
      printf "%.1f GiB", k / 1048576
    } else if (k >= 1024) {
      printf "%.0f MiB", k / 1024
    } else if (k > 0) {
      printf "%d KiB", k
    } else {
      printf "0 MiB"
    }
  }'
}

detect_ram_stats() {
  local total_kb=0 avail_kb=0 used_kb=0 pct=0
  if [[ -r /proc/meminfo ]]; then
    read -r total_kb avail_kb < <(awk '
      /^MemTotal:/     { t = $2 }
      /^MemAvailable:/ { a = $2; has_a = 1 }
      /^MemFree:/      { f = $2 }
      /^Buffers:/      { b = $2 }
      /^Cached:/       { c = $2 }
      END {
        if (!has_a) a = f + b + c
        printf "%d %d\n", t + 0, a + 0
      }' /proc/meminfo 2>/dev/null || printf '0 0\n')
  fi
  local cg_lim="" cg_cur=""
  if [[ -r /sys/fs/cgroup/memory.max && -r /sys/fs/cgroup/memory.current ]]; then
    cg_lim="$(cat /sys/fs/cgroup/memory.max 2>/dev/null || true)"
    cg_cur="$(cat /sys/fs/cgroup/memory.current 2>/dev/null || true)"
  elif [[ -r /sys/fs/cgroup/memory/memory.limit_in_bytes && -r /sys/fs/cgroup/memory/memory.usage_in_bytes ]]; then
    cg_lim="$(cat /sys/fs/cgroup/memory/memory.limit_in_bytes 2>/dev/null || true)"
    cg_cur="$(cat /sys/fs/cgroup/memory/memory.usage_in_bytes 2>/dev/null || true)"
  fi
  if [[ "$cg_lim" =~ ^[0-9]+$ && "$cg_cur" =~ ^[0-9]+$ ]] && (( cg_lim > 0 && cg_lim < 1000000000000000 )); then
    local cg_lim_kb=$(( cg_lim / 1024 ))
    local cg_cur_kb=$(( cg_cur / 1024 ))
    if (( cg_lim_kb > 0 && (total_kb == 0 || cg_lim_kb < total_kb) )); then
      total_kb="$cg_lim_kb"
      used_kb="$cg_cur_kb"
      if (( used_kb > total_kb )); then used_kb="$total_kb"; fi
      avail_kb=$(( total_kb - used_kb ))
    fi
  fi
  if (( total_kb > 0 && used_kb == 0 )); then
    used_kb=$(( total_kb - avail_kb ))
    if (( used_kb < 0 )); then used_kb=0; fi
  fi
  if (( total_kb > 0 )); then
    pct=$(( (used_kb * 100 + total_kb / 2) / total_kb ))
    if (( pct > 100 )); then pct=100; fi
  fi
  printf '%d|%d|%d' "$used_kb" "$total_kb" "$pct"
}

detect_ram_human() {
  local raw used_kb total_kb _pct
  raw="$(detect_ram_stats)"
  IFS='|' read -r used_kb total_kb _pct <<< "$raw"
  if [[ "$total_kb" =~ ^[0-9]+$ ]] && (( total_kb > 0 )); then
    printf '%s RAM' "$(format_kb_human "$total_kb")"
  fi
}

detect_swap_stats() {
  local total_kb=0 free_kb=0 used_kb=0 pct=0
  if [[ -r /proc/meminfo ]]; then
    read -r total_kb free_kb < <(awk '
      /^SwapTotal:/ { t = $2 }
      /^SwapFree:/  { f = $2 }
      END { printf "%d %d\n", t + 0, f + 0 }' /proc/meminfo 2>/dev/null || printf '0 0\n')
  fi
  if (( total_kb > 0 )); then
    used_kb=$(( total_kb - free_kb ))
    if (( used_kb < 0 )); then used_kb=0; fi
    pct=$(( (used_kb * 100 + total_kb / 2) / total_kb ))
  fi
  printf '%d|%d|%d' "$used_kb" "$total_kb" "$pct"
}

detect_disk_stats() {
  local line="" total_kb=0 used_kb=0 avail_kb=0 pct=0
  if command -v df >/dev/null 2>&1; then
    line="$(df -Pk / 2>/dev/null | awk 'NR==2 {print $2 "|" $3 "|" $4 "|" $5}' || true)"
  fi
  if [[ -n "$line" ]]; then
    local pct_s=""
    IFS='|' read -r total_kb used_kb avail_kb pct_s <<< "$line"
    pct="${pct_s%%%}"
    if [[ ! "$pct" =~ ^[0-9]+$ ]] && [[ "$total_kb" =~ ^[0-9]+$ ]] && (( total_kb > 0 )); then
      pct=$(( (used_kb * 100 + total_kb / 2) / total_kb ))
    fi
  fi
  printf '%d|%d|%d' "${used_kb:-0}" "${total_kb:-0}" "${pct:-0}"
}

detect_uptime_load() {
  local up_txt="" load_txt=""
  if [[ -r /proc/uptime ]]; then
    up_txt="$(awk '{
      s = int($1)
      d = int(s / 86400)
      h = int((s % 86400) / 3600)
      m = int((s % 3600) / 60)
      if (d > 0) printf "%dh %dj %dm", d, h, m
      else if (h > 0) printf "%dj %dm", h, m
      else printf "%dm", (m > 0 ? m : 1)
    }' /proc/uptime 2>/dev/null || true)"
  fi
  if [[ -r /proc/loadavg ]]; then
    load_txt="$(awk '{printf "%s, %s, %s", $1, $2, $3}' /proc/loadavg 2>/dev/null || true)"
  fi
  printf '%s|%s' "$up_txt" "$load_txt"
}

detect_os_pretty() {
  if [[ -r /etc/os-release ]]; then
    local pretty=""
    pretty="$(awk -F= '/^PRETTY_NAME=/{sub(/^PRETTY_NAME=/,""); gsub(/^"|"$/,""); gsub(/\047/,""); print; exit}' /etc/os-release 2>/dev/null || true)"
    if [[ -n "$pretty" ]]; then
      printf '%s' "$pretty"
      return 0
    fi
  fi
  printf '%s' ""
}

pct_color() {
  local pct="${1:-0}"
  if [[ ! "$pct" =~ ^[0-9]+$ ]]; then
    printf '%s' "${C_TEXT:-}"
  elif (( pct >= 85 )); then
    printf '%s' "${C_RED:-}"
  elif (( pct >= 65 )); then
    printf '%s' "${C_YELLOW:-}"
  else
    printf '%s' "${C_GREEN:-}"
  fi
}

usage_meter() {
  local pct="${1:-0}"
  local width="${2:-10}"
  if [[ ! "$pct" =~ ^[0-9]+$ ]]; then pct=0; fi
  if (( pct < 0 )); then pct=0; fi
  if (( pct > 100 )); then pct=100; fi
  local fill=$(( (pct * width + 50) / 100 ))
  local empty=$(( width - fill ))
  local col
  col="$(pct_color "$pct")"
  local bar_on bar_off
  bar_on="$(repeat_char "${G_BAR:-=}" "$fill")"
  bar_off="$(repeat_char "${G_BAR_LIGHT:--}" "$empty")"
  if [[ "${USE_COLOR:-0}" == "1" ]]; then
    printf '%s%s%s%s%s' "$col" "$bar_on" "${C_RULE:-}" "$bar_off" "${C_RESET:-}"
  else
    printf '[%s%s]' "$bar_on" "$bar_off"
  fi
}

format_os_label() {
  local target="$1"
  local arch="$2"
  local label="$target"
  local real_pretty=""
  real_pretty="$(detect_os_pretty)"
  if [[ -n "$real_pretty" ]]; then
    label="$real_pretty"
  else
    case "$target" in
      ubuntu-26.04) label="Ubuntu 26.04 LTS" ;;
      ubuntu-24.04) label="Ubuntu 24.04 LTS" ;;
      ubuntu-22.04) label="Ubuntu 22.04 LTS" ;;
      debian-13)    label="Debian 13 (Trixie)" ;;
      debian-12)    label="Debian 12 (Bookworm)" ;;
      debian-11)    label="Debian 11 (Bullseye)" ;;
    esac
  fi
  if [[ -n "$arch" ]]; then
    printf '%s (%s)' "$label" "$arch"
  else
    printf '%s' "$label"
  fi
}

bool_id() {
  if [[ "$1" == "true" ]]; then
    printf '%s' "ya"
  else
    printf '%s' "tidak"
  fi
}

bool_badge() {
  if [[ "${USE_COLOR:-0}" == "1" ]]; then
    if [[ "$1" == "true" ]]; then
      printf '%b' "${C_PILL_OK:-} ${G_OK:-+} ya ${C_RESET:-}"
    else
      printf '%b' "${C_PILL_OFF:-} x tidak ${C_RESET:-}"
    fi
  else
    if [[ "$1" == "true" ]]; then
      printf '%s' "ya"
    else
      printf '%s' "tidak"
    fi
  fi
}

rm_badge() {
  if [[ "${USE_COLOR:-0}" == "1" ]]; then
    printf '%b' "${C_PILL_ERR:-} hapus ${C_RESET:-}"
  else
    printf '%s' "hapus"
  fi
}

CHANNEL_URL="https://whatsapp.com/channel/0029VbCox0f17Emr10Bdlj0V"

card_top "" "${C_RULE:-}"
_HERO_TITLE="${C_BRAND:-}${G_BRAND:-*}${C_RESET:-}  $(gradient_text "Cmnty Panel" "1")"
if [[ "${USE_COLOR:-0}" == "1" ]]; then
  _HERO_TAG="${C_PILL_ACCENT:-} CLI Installer ${C_RESET:-}"
else
  _HERO_TAG="CLI Installer"
fi
if (( UI_CONTENT >= 31 )); then
  card_row "$_HERO_TITLE" "$_HERO_TAG" "${C_RULE:-}"
else
  card_row "$_HERO_TITLE" "" "${C_RULE:-}"
  card_row "$_HERO_TAG" "" "${C_RULE:-}"
fi
card_row_wrap "Pterodactyl Panel, Wings, Cloudflare Tunnel" "${C_TEAL:-}${C_BOLD:-}" "${C_RULE:-}"
card_row "$(gradient_bar "$G_BAR" "$UI_CONTENT")" "" "${C_RULE:-}"
if (( UI_CONTENT >= $(( 9 + ${#CHANNEL_URL} )) )); then
  card_row "${C_ACCENT:-}${C_BOLD:-}Saluran${C_RESET:-}  ${C_UNDERLINE:-}${C_CYAN:-}${CHANNEL_URL}${C_RESET:-}" "" "${C_RULE:-}"
elif (( UI_CONTENT >= ${#CHANNEL_URL} )); then
  card_row "${C_ACCENT:-}${C_BOLD:-}Saluran${C_RESET:-}" "" "${C_RULE:-}"
  card_row "${C_UNDERLINE:-}${C_CYAN:-}${CHANNEL_URL}${C_RESET:-}" "" "${C_RULE:-}"
else
  card_row "${C_ACCENT:-}${C_BOLD:-}Saluran${C_RESET:-}" "" "${C_RULE:-}"
  if [[ "${CHANNEL_URL}" == *"/channel/"* ]] && (( UI_CONTENT >= 24 )); then
    _ch_base="${CHANNEL_URL%%/channel/*}/channel/"
    _ch_id="${CHANNEL_URL#*/channel/}"
    card_row_wrap "${_ch_base}" "${C_UNDERLINE:-}${C_CYAN:-}" "${C_RULE:-}"
    card_row_wrap "${_ch_id}" "${C_UNDERLINE:-}${C_CYAN:-}" "${C_RULE:-}"
  else
    card_row_wrap "${CHANNEL_URL}" "${C_UNDERLINE:-}${C_CYAN:-}" "${C_RULE:-}"
  fi
fi
card_bottom "${C_RULE:-}"

DETECTED_OS="$(detect_os_target)"
DETECTED_ARCH="$(detect_arch)"
DETECTED_KERNEL="$(uname -r 2>/dev/null || true)"
DETECTED_CPU="$(detect_cpu_cores)"
DETECTED_CPU_MODEL="$(detect_cpu_model)"
DETECTED_RAM_STATS="$(detect_ram_stats)"
IFS='|' read -r RAM_USED_KB RAM_TOTAL_KB RAM_PCT <<< "$DETECTED_RAM_STATS"
DETECTED_SWAP_STATS="$(detect_swap_stats)"
IFS='|' read -r SWAP_USED_KB SWAP_TOTAL_KB SWAP_PCT <<< "$DETECTED_SWAP_STATS"
DETECTED_DISK_STATS="$(detect_disk_stats)"
IFS='|' read -r DISK_USED_KB DISK_TOTAL_KB DISK_PCT <<< "$DETECTED_DISK_STATS"
DETECTED_UP_LOAD="$(detect_uptime_load)"
IFS='|' read -r UPTIME_TXT LOAD_TXT <<< "$DETECTED_UP_LOAD"
DETECTED_CPU_PCT=""
DETECTED_IP=""
if can_animate_ui; then
  _PROBE_TMP_IP="$(mktemp "${TMPDIR:-/tmp}/cmnty-ip.XXXXXX" 2>/dev/null || echo "")"
  _PROBE_TMP_CPU="$(mktemp "${TMPDIR:-/tmp}/cmnty-cpu.XXXXXX" 2>/dev/null || echo "")"
  if [[ -n "$_PROBE_TMP_IP" && -n "$_PROBE_TMP_CPU" ]]; then
    ( detect_public_ip > "$_PROBE_TMP_IP" 2>/dev/null || true ) &
    _PPID1=$!
    ( detect_cpu_usage_pct > "$_PROBE_TMP_CPU" 2>/dev/null || true ) &
    _PPID2=$!
    _psf=("â ‹" "â ™" "â ¹" "â ¸" "â ¼" "â ´" "â ¦" "â §" "â ‡" "â ")
    if [[ "${USE_UTF8:-0}" != "1" ]]; then _psf=("|" "/" "-" "\\"); fi
    _psi=0 _pfc=${#_psf[@]}
    printf "\033[?25l" >&4 2>/dev/null || true
    while kill -0 "$_PPID1" 2>/dev/null || kill -0 "$_PPID2" 2>/dev/null; do
      printf "\r\033[2K%s${C_ACCENT:-}%s${C_RESET:-}  ${C_MUTED:-}Memindai sistem...${C_RESET:-}" "${UI_MARGIN-  }" "${_psf[$((_psi % _pfc))]}" >&4
      _psi=$((_psi + 1))
      sleep 0.08 2>/dev/null || break
    done
    wait "$_PPID1" 2>/dev/null || true
    wait "$_PPID2" 2>/dev/null || true
    DETECTED_IP="$(cat "$_PROBE_TMP_IP" 2>/dev/null || true)"
    DETECTED_CPU_PCT="$(cat "$_PROBE_TMP_CPU" 2>/dev/null || true)"
    rm -f "$_PROBE_TMP_IP" "$_PROBE_TMP_CPU" 2>/dev/null || true
    printf "\r\033[2K\033[?25h" >&4 2>/dev/null || true
  else
    DETECTED_CPU_PCT="$(detect_cpu_usage_pct)"
    DETECTED_IP="$(detect_public_ip)"
  fi
else
  DETECTED_CPU_PCT="$(detect_cpu_usage_pct)"
  DETECTED_IP="$(detect_public_ip)"
fi
DETECTED_VPS_TYPE="nat"
DETECTED_VPS_REASON=""
detect_vps_type "$DETECTED_IP"

OS_DISPLAY="$(format_os_label "$DETECTED_OS" "$DETECTED_ARCH")"
IP_DISPLAY="${DETECTED_IP:-Tidak terdeteksi}"
CPU_SPEC_DISPLAY="Tidak terdeteksi"
if [[ -n "$DETECTED_CPU" && -n "$DETECTED_CPU_MODEL" ]]; then
  CPU_SPEC_DISPLAY="${DETECTED_CPU} vCPU ${G_SEP:-|} ${DETECTED_CPU_MODEL}"
elif [[ -n "$DETECTED_CPU" ]]; then
  CPU_SPEC_DISPLAY="${DETECTED_CPU} vCPU"
elif [[ -n "$DETECTED_CPU_MODEL" ]]; then
  CPU_SPEC_DISPLAY="$DETECTED_CPU_MODEL"
fi

if [[ -n "$DETECTED_CPU_PCT" ]]; then
  _CPU_COL="$(pct_color "$DETECTED_CPU_PCT")"
  if (( UI_KV_VAL_MAX >= 18 )); then
    CPU_RT_VAL="$(usage_meter "$DETECTED_CPU_PCT" 10) ${_CPU_COL}${C_BOLD:-}${DETECTED_CPU_PCT}%${C_RESET:-}"
  else
    CPU_RT_VAL="${_CPU_COL}${C_BOLD:-}${DETECTED_CPU_PCT}%${C_RESET:-}"
  fi
else
  CPU_RT_VAL="${C_MUTED:-}N/A${C_RESET:-}"
fi

if [[ "$RAM_TOTAL_KB" =~ ^[0-9]+$ ]] && (( RAM_TOTAL_KB > 0 )); then
  _RAM_COL="$(pct_color "$RAM_PCT")"
  _RAM_TXT="$(format_kb_human "$RAM_USED_KB") / $(format_kb_human "$RAM_TOTAL_KB") (${RAM_PCT}%)"
  if (( UI_KV_VAL_MAX >= 34 )); then
    RAM_RT_VAL="$(usage_meter "$RAM_PCT" 8) ${_RAM_COL}${_RAM_TXT}${C_RESET:-}"
  else
    RAM_RT_VAL="${_RAM_COL}${_RAM_TXT}${C_RESET:-}"
  fi
else
  RAM_RT_VAL="${C_MUTED:-}Tidak terdeteksi${C_RESET:-}"
fi

if [[ "$DISK_TOTAL_KB" =~ ^[0-9]+$ ]] && (( DISK_TOTAL_KB > 0 )); then
  _DISK_COL="$(pct_color "$DISK_PCT")"
  _DISK_TXT="$(format_kb_human "$DISK_USED_KB") / $(format_kb_human "$DISK_TOTAL_KB") (${DISK_PCT}%)"
  if (( UI_KV_VAL_MAX >= 34 )); then
    DISK_RT_VAL="$(usage_meter "$DISK_PCT" 8) ${_DISK_COL}${_DISK_TXT}${C_RESET:-}"
  else
    DISK_RT_VAL="${_DISK_COL}${_DISK_TXT}${C_RESET:-}"
  fi
else
  DISK_RT_VAL="${C_MUTED:-}Tidak terdeteksi${C_RESET:-}"
fi

if [[ "$SWAP_TOTAL_KB" =~ ^[0-9]+$ ]] && (( SWAP_TOTAL_KB > 0 )); then
  _SWAP_COL="$(pct_color "$SWAP_PCT")"
  SWAP_RT_VAL="${_SWAP_COL}$(format_kb_human "$SWAP_USED_KB") / $(format_kb_human "$SWAP_TOTAL_KB") (${SWAP_PCT}%)${C_RESET:-}"
else
  SWAP_RT_VAL="${C_MUTED:-}Nonaktif${C_RESET:-}"
fi

UPTIME_RT_VAL="${C_TEXT:-}${UPTIME_TXT:-N/A}${C_RESET:-}"
if [[ -n "$LOAD_TXT" ]]; then
  UPTIME_RT_VAL="${C_WHITE:-}${UPTIME_TXT:-N/A}${C_RESET:-}  ${C_MUTED:-}load ${LOAD_TXT}${C_RESET:-}"
fi

card_top "Informasi Server" "${C_RULE:-}" "${C_ACCENT:-}${C_BOLD:-}"
card_kv "OS" "${C_ACCENT:-}${C_BOLD:-}${OS_DISPLAY}${C_RESET:-}" "${C_RULE:-}"
if [[ -n "${DETECTED_KERNEL:-}" ]]; then
  card_kv "Kernel" "${C_INDIGO:-}${DETECTED_KERNEL}${C_RESET:-}" "${C_RULE:-}"
fi
card_kv "Spesifikasi" "${C_WHITE:-}${C_BOLD:-}${CPU_SPEC_DISPLAY}${C_RESET:-}" "${C_RULE:-}"
if (( UI_CONTENT >= 34 )); then
  card_sep "${C_RULE:-}"
  card_sec "KAPASITAS" "${C_RULE:-}"
fi
card_kv "CPU" "${CPU_RT_VAL}" "${C_RULE:-}"
card_kv "Memori" "${RAM_RT_VAL}" "${C_RULE:-}"
card_kv "Disk (/)" "${DISK_RT_VAL}" "${C_RULE:-}"
card_kv "Swap" "${SWAP_RT_VAL}" "${C_RULE:-}"
card_kv "Uptime" "${UPTIME_RT_VAL}" "${C_RULE:-}"
if (( UI_CONTENT >= 34 )); then
  card_sep "${C_RULE:-}"
  card_sec "KONEKSI & IP" "${C_RULE:-}"
fi
card_kv "IP Publik" "${C_CYAN:-}${C_BOLD:-}${IP_DISPLAY}${C_RESET:-}" "${C_RULE:-}"
if [[ "$DETECTED_VPS_TYPE" == "standard" ]]; then
  if [[ "${USE_COLOR:-0}" == "1" ]]; then
    _NET_TAG="${C_PILL_ACCENT:-} VPS Biasa ${C_RESET:-}"
  else
    _NET_TAG="VPS Biasa"
  fi
  if [[ -n "$DETECTED_VPS_REASON" ]]; then
    card_kv "Type VPS" "${_NET_TAG}  ${C_TEXT:-}${DETECTED_VPS_REASON}${C_RESET:-}" "${C_RULE:-}"
  else
    card_kv "Type VPS" "${_NET_TAG}" "${C_RULE:-}"
  fi
else
  if [[ "${USE_COLOR:-0}" == "1" ]]; then
    _NET_TAG="${C_PILL_NUM:-} VPS NAT ${C_RESET:-}"
  else
    _NET_TAG="VPS NAT"
  fi
  if [[ -n "$DETECTED_VPS_REASON" ]]; then
    card_kv "Type VPS" "${_NET_TAG}  ${C_HINT:-}${DETECTED_VPS_REASON}${C_RESET:-}" "${C_RULE:-}"
  else
    card_kv "Type VPS" "${_NET_TAG}" "${C_RULE:-}"
  fi
fi
card_bottom "${C_RULE:-}"

card_top "Menu" "${C_RULE:-}" "${C_ACCENT:-}${C_BOLD:-}"
PREV_OPT_PAD="$UI_OPT_PAD"
UI_OPT_PAD=11
card_option "1" "Install" "Instalasi atau pembaruan" "1" "${C_RULE:-}"
card_option "2" "Uninstall" "Hapus seluruh komponen terpasang" "0" "${C_RULE:-}"
UI_OPT_PAD="$PREV_OPT_PAD"
card_bottom "${C_RULE:-}"
if (( UI_WIDTH >= 42 )); then
  printf "%s${C_INDIGO:-}%s${C_RESET:-} ${C_MUTED:-}Tekan ${C_CYAN:-}${C_BOLD:-}Enter${C_RESET:-}${C_MUTED:-} untuk memakai nilai default.${C_RESET:-}\n\n" "${UI_MARGIN-  }" "${G_DOT:-*}" >&4
else
  wrap_words_to_lines "Tekan Enter untuk memakai nilai default." "$UI_WIDTH"
  for _hint_ln in "${WRAPPED_LINES[@]}"; do
    _hint_styled="${_hint_ln/Enter/${C_CYAN:-}${C_BOLD:-}Enter${C_RESET:-}${C_MUTED:-}}"
    printf "%s${C_MUTED:-}%s${C_RESET:-}\n" "${UI_MARGIN-  }" "$_hint_styled" >&4
  done
  printf "\n" >&4
fi

ACTION_CHOICE=""
while true; do
  prompt_input ACTION_CHOICE "Pilihan (1-2)" "1"
  case "$ACTION_CHOICE" in
    1|2) break ;;
    *) log_warn "Masukkan angka 1 atau 2." ;;
  esac
done

if [[ "$ACTION_CHOICE" == "2" ]]; then
  RM_DB_NAME='panel'
  RM_DB_USER='pterodactyl'
  if [[ -r /var/www/pterodactyl/.env ]]; then
    _ENV_DB="$(grep -m1 '^DB_DATABASE=' /var/www/pterodactyl/.env 2>/dev/null | cut -d= -f2- | tr -d '\r"\047[:space:]' || true)"
    _ENV_USER="$(grep -m1 '^DB_USERNAME=' /var/www/pterodactyl/.env 2>/dev/null | cut -d= -f2- | tr -d '\r"\047[:space:]' || true)"
    if [[ "$_ENV_DB" =~ ^[a-zA-Z0-9_]{1,32}$ ]]; then RM_DB_NAME="$_ENV_DB"; fi
    if [[ "$_ENV_USER" =~ ^[a-zA-Z0-9_]{1,32}$ ]]; then RM_DB_USER="$_ENV_USER"; fi
  fi

  card_top "Hapus Instalasi" "${C_RED:-}" "${C_RED:-}${C_BOLD:-}"
  PREV_KV_PAD="$UI_KV_PAD"
  if (( UI_CONTENT >= 24 )); then
    UI_KV_PAD=17
  fi
  card_kv "Panel & pteroq" "$(rm_badge)" "${C_RED:-}"
  card_kv "Database (${RM_DB_NAME})" "$(rm_badge)" "${C_RED:-}"
  card_kv "Wings daemon" "$(rm_badge)" "${C_RED:-}"
  card_kv "Container Docker" "$(rm_badge)" "${C_RED:-}"
  card_kv "Cloudflare Tunnel" "$(rm_badge)" "${C_RED:-}"
  card_kv "Konfigurasi Nginx" "$(rm_badge)" "${C_RED:-}"
  card_kv "Cron & skrip" "$(rm_badge)" "${C_RED:-}"
  card_kv "Aturan UFW" "$(rm_badge)" "${C_RED:-}"
  card_kv "Swapfile" "$(rm_badge)" "${C_RED:-}"
  UI_KV_PAD="$PREV_KV_PAD"
  card_bottom "${C_RED:-}"
  printf "\n" >&4

  log_warn "Seluruh komponen dan data pada /var/lib/pterodactyl akan dihapus permanen."
  printf "\n" >&4
  CONFIRM_UNINSTALL=""
  prompt_input CONFIRM_UNINSTALL "Ketik UNINSTALL untuk melanjutkan" ""
  if [[ "$CONFIRM_UNINSTALL" != "UNINSTALL" ]]; then
    log_info "Proses uninstall dibatalkan."
    exit 0
  fi

  TMP_WORKDIR="$(cmnty_pick_workdir)"
  TMP_UNINSTALL_PAYLOAD="$(mktemp "${TMP_WORKDIR}/cmntypanel-ucfg.XXXXXX.json")"
  TMP_UNINSTALL_SCRIPT="$(mktemp "${TMP_WORKDIR}/cmntypanel-urun.XXXXXX.sh")"
  chmod 600 "$TMP_UNINSTALL_PAYLOAD"
  chmod 700 "$TMP_UNINSTALL_SCRIPT"

  cat > "$TMP_UNINSTALL_PAYLOAD" <<JSONEOF
{
  "options": {
    "dbName": $(json_str "$RM_DB_NAME"),
    "dbUser": $(json_str "$RM_DB_USER")
  }
}
JSONEOF

  echo "" >&4
  if ! cmnty_post_fetch_script "${CMNTY_API_BASE}/api/cli/uninstall-build" "$TMP_UNINSTALL_PAYLOAD" "$TMP_UNINSTALL_SCRIPT" "Menyiapkan uninstall"; then
    rm -f "$TMP_UNINSTALL_PAYLOAD" "$TMP_UNINSTALL_SCRIPT" "${TMP_UNINSTALL_SCRIPT}.raw"
    exit 1
  fi
  rm -f "$TMP_UNINSTALL_PAYLOAD"

  log_ok "Memulai uninstall..."
  EC=0
  if [[ "${EUID:-$(id -u)}" -eq 0 ]]; then
    bash "$TMP_UNINSTALL_SCRIPT" || EC=$?
  elif command -v sudo >/dev/null 2>&1; then
    sudo bash "$TMP_UNINSTALL_SCRIPT" || EC=$?
  else
    log_err "Jalankan skrip ini sebagai root atau dengan sudo untuk uninstall."
    EC=1
  fi
  rm -f "$TMP_UNINSTALL_SCRIPT"
  exit $EC
fi

if ! command -v apt-get >/dev/null 2>&1; then
  log_err "OS tidak didukung: ${OS_DISPLAY:-Tidak diketahui} (apt-get tidak ditemukan)."
  log_err "Installer ini hanya mendukung Ubuntu (22.04 / 24.04 / 26.04) atau Debian (11 / 12 / 13)."
  log_info "Silakan install ulang/ganti OS VPS Anda ke Ubuntu 22.04 atau 24.04 LTS lalu jalankan kembali installer."
  exit 1
fi

step_header "01" "06" "Tipe VPS"
if [[ "$DETECTED_VPS_TYPE" == "standard" ]]; then
  DEFAULT_VPS_CHOICE="2"
else
  DEFAULT_VPS_CHOICE="1"
fi
card_top "" "${C_RULE:-}"
if [[ "$DEFAULT_VPS_CHOICE" == "1" ]]; then
  card_option "1" "VPS NAT" "IP Publik Bersama" "1" "${C_RULE:-}"
  card_option "2" "VPS Biasa" "IP Publik Dedicated" "0" "${C_RULE:-}"
else
  card_option "1" "VPS NAT" "IP Publik Bersama" "0" "${C_RULE:-}"
  card_option "2" "VPS Biasa" "IP Publik Dedicated" "1" "${C_RULE:-}"
fi
card_bottom "${C_RULE:-}"
printf "\n" >&4
VPS_CHOICE=""
while true; do
  prompt_input VPS_CHOICE "Tipe VPS (1-2)" "$DEFAULT_VPS_CHOICE"
  case "$VPS_CHOICE" in
    1) VPS_TYPE="nat"; VPS_TYPE_LABEL="VPS NAT"; break ;;
    2) VPS_TYPE="standard"; VPS_TYPE_LABEL="VPS Biasa"; break ;;
    *) log_warn "Masukkan angka 1 atau 2." ;;
  esac
done
ui_confirm_line "Tipe VPS" "$VPS_TYPE_LABEL"

step_header "02" "06" "Mode Instalasi"
card_top "" "${C_RULE:-}"
card_option "1" "Panel + Wings" "auto-pairing node" "1" "${C_RULE:-}"
card_option "2" "Panel Saja" "Web panel saja" "0" "${C_RULE:-}"
card_option "3" "Wings Saja" "Daemon node eksternal" "0" "${C_RULE:-}"
card_bottom "${C_RULE:-}"
printf "\n" >&4
MODE_CHOICE=""
while true; do
  prompt_input MODE_CHOICE "Mode instalasi (1-3)" "1"
  case "$MODE_CHOICE" in
    1) INSTALL_MODE="panel-wings"; INSTALL_MODE_LABEL="Panel + Wings"; break ;;
    2) INSTALL_MODE="panel-only"; INSTALL_MODE_LABEL="Panel Saja"; break ;;
    3) INSTALL_MODE="wings-only"; INSTALL_MODE_LABEL="Wings Saja"; break ;;
    *) log_warn "Masukkan angka 1, 2, atau 3." ;;
  esac
done
ui_confirm_line "Mode Instalasi" "$INSTALL_MODE_LABEL"

OS_TARGET="$DETECTED_OS"

TUNNEL_MODE="quick-cloudflare"
USE_CUSTOM_DOMAIN="false"
SSL_MODE="none"
DOMAIN=""
WINGS_DOMAIN=""
TUNNEL_TOKEN=""

if [[ "$INSTALL_MODE" != "wings-only" ]]; then
  step_header "03" "06" "Koneksi Panel"
  PREV_OPT_PAD="$UI_OPT_PAD"
  if (( UI_CONTENT >= 60 )); then
    UI_OPT_PAD=23
  elif (( UI_CONTENT >= 48 )); then
    UI_OPT_PAD=21
  else
    UI_OPT_PAD=18
  fi
  if [[ "$VPS_TYPE" == "standard" ]]; then
    card_top "" "${C_RULE:-}"
    card_option "1" "Quick Tunnel Cloudflare" "*.trycloudflare.com" "1" "${C_RULE:-}"
    card_option "2" "Named Tunnel Cloudflare" "Domain kustom dengan token" "0" "${C_RULE:-}"
    card_option "3" "IP & Port Langsung" "Akses HTTP langsung" "0" "${C_RULE:-}"
    card_option "4" "Domain + Let's Encrypt" "Sertifikat TLS (port 80/443)" "0" "${C_RULE:-}"
    card_bottom "${C_RULE:-}"
    UI_OPT_PAD="$PREV_OPT_PAD"
    printf "\n" >&4
    CONN_CHOICE=""
    while true; do
      prompt_input CONN_CHOICE "Koneksi panel (1-4)" "1"
      case "$CONN_CHOICE" in
        1) TUNNEL_MODE="quick-cloudflare"; USE_CUSTOM_DOMAIN="false"; SSL_MODE="none"; CONN_LABEL="Quick Tunnel Cloudflare"; break ;;
        2) TUNNEL_MODE="named-cloudflare"; USE_CUSTOM_DOMAIN="true"; SSL_MODE="cloudflare-proxy"; CONN_LABEL="Named Tunnel Cloudflare"; break ;;
        3) TUNNEL_MODE="none"; USE_CUSTOM_DOMAIN="false"; SSL_MODE="none"; CONN_LABEL="IP & Port Langsung"; break ;;
        4) TUNNEL_MODE="none"; USE_CUSTOM_DOMAIN="true"; SSL_MODE="letsencrypt"; CONN_LABEL="Domain + Let's Encrypt"; break ;;
        *) log_warn "Masukkan angka 1 sampai 4." ;;
      esac
    done
  else
    card_top "" "${C_RULE:-}"
    card_option "1" "Quick Tunnel Cloudflare" "*.trycloudflare.com" "1" "${C_RULE:-}"
    card_option "2" "Named Tunnel Cloudflare" "Domain kustom dengan token" "0" "${C_RULE:-}"
    card_option "3" "IP & Port Langsung" "Akses HTTP langsung" "0" "${C_RULE:-}"
    card_bottom "${C_RULE:-}"
    UI_OPT_PAD="$PREV_OPT_PAD"
    printf "\n" >&4
    CONN_CHOICE=""
    while true; do
      prompt_input CONN_CHOICE "Koneksi panel (1-3)" "1"
      case "$CONN_CHOICE" in
        1) TUNNEL_MODE="quick-cloudflare"; USE_CUSTOM_DOMAIN="false"; SSL_MODE="none"; CONN_LABEL="Quick Tunnel Cloudflare"; break ;;
        2) TUNNEL_MODE="named-cloudflare"; USE_CUSTOM_DOMAIN="true"; SSL_MODE="cloudflare-proxy"; CONN_LABEL="Named Tunnel Cloudflare"; break ;;
        3) TUNNEL_MODE="none"; USE_CUSTOM_DOMAIN="false"; SSL_MODE="none"; CONN_LABEL="IP & Port Langsung"; break ;;
        *) log_warn "Masukkan angka 1 sampai 3." ;;
      esac
    done
  fi
  ui_confirm_line "Koneksi Panel" "$CONN_LABEL"

  if [[ "$TUNNEL_MODE" == "named-cloudflare" ]]; then
    while true; do
      prompt_input RAW_DOMAIN "Domain panel" ""
      DOMAIN="$(normalize_domain "$RAW_DOMAIN")"
      if [[ -n "$DOMAIN" && "$DOMAIN" == *.* ]]; then
        break
      fi
      log_warn "Format domain tidak valid."
    done
    if [[ "$INSTALL_MODE" != "panel-only" ]]; then
      prompt_input RAW_WINGS_DOMAIN "Domain Wings (opsional)" ""
      WINGS_DOMAIN="$(normalize_domain "$RAW_WINGS_DOMAIN")"
    fi
    printf "\n" >&4
    card_top "Published Application Route" "${C_RULE:-}" "${C_CYAN:-}${C_BOLD:-}"
    card_sec "NAVIGASI CLOUDFLARE" "${C_RULE:-}"
    card_kv "Menu" "${C_TEXT:-}Zero Trust ${G_ARROW} Networks ${G_ARROW} Tunnels${C_RESET:-}" "${C_RULE:-}"
    card_kv "Tab / Route" "${C_CYAN:-}${C_BOLD:-}Routes ${G_ARROW} Published application${C_RESET:-}" "${C_RULE:-}"
    card_sep "${C_RULE:-}"
    card_sec "ROUTE PANEL" "${C_RULE:-}"
    card_kv "Subdomain" "${C_WHITE:-}${C_BOLD:-}${DOMAIN}${C_RESET:-}" "${C_RULE:-}"
    card_kv "Service URL" "${C_ACCENT:-}${C_BOLD:-}http://127.0.0.1:8088${C_RESET:-}" "${C_RULE:-}"
    if [[ "$INSTALL_MODE" != "panel-only" && -n "${WINGS_DOMAIN:-}" ]]; then
      card_sep "${C_RULE:-}"
      card_sec "ROUTE WINGS" "${C_RULE:-}"
      card_kv "Subdomain" "${C_WHITE:-}${C_BOLD:-}${WINGS_DOMAIN}${C_RESET:-}" "${C_RULE:-}"
      card_kv "Service URL" "${C_ACCENT:-}${C_BOLD:-}http://127.0.0.1:8080${C_RESET:-}" "${C_RULE:-}"
      card_row_wrap "Sesuaikan port Wings jika diubah pada langkah berikutnya." "${C_MUTED:-}" "${C_RULE:-}"
    fi
    card_sep "${C_RULE:-}"
    card_row_wrap "Simpan route di Cloudflare, lalu tempel Tunnel Token di bawah ini." "${C_MUTED:-}" "${C_RULE:-}"
    card_bottom "${C_RULE:-}"
    printf "\n" >&4
    while true; do
      prompt_secret RAW_TOKEN "Cloudflare Tunnel Token" "input tersembunyi"
      TUNNEL_TOKEN="$(extract_cf_token "$RAW_TOKEN")"
      if [[ -n "$TUNNEL_TOKEN" ]]; then
        break
      fi
      log_warn "Token tunnel tidak boleh kosong."
    done
  elif [[ "$USE_CUSTOM_DOMAIN" == "true" && "$SSL_MODE" == "letsencrypt" ]]; then
    while true; do
      prompt_input RAW_DOMAIN "Domain panel (Let's Encrypt)" ""
      DOMAIN="$(normalize_domain "$RAW_DOMAIN")"
      if [[ -n "$DOMAIN" && "$DOMAIN" == *.* ]]; then
        break
      fi
      log_warn "Format domain tidak valid."
    done
  fi
fi

step_header "04" "06" "Alamat & Port"
PUBLIC_IP="${DETECTED_IP:-}"
if [[ -z "$PUBLIC_IP" ]]; then
  PUBLIC_IP="$(detect_local_ipv4)"
fi
if [[ -z "$PUBLIC_IP" ]]; then
  while true; do
    prompt_input PUBLIC_IP "IP publik VPS" ""
    if [[ -n "$PUBLIC_IP" ]]; then
      break
    fi
    log_warn "IP publik wajib diisi."
  done
fi

if [[ "$VPS_TYPE" == "standard" ]]; then
  DEF_SSH_PORT="$(detect_ssh_port 22)"
  DEF_APP_PORT="80"
  DEF_ALLOC="3000-5000"
else
  DEF_SSH_PORT="$(detect_ssh_port 22)"
  DEF_APP_PORT="80"
  DEF_ALLOC="3000-5000"
fi

SSH_PORT="$DEF_SSH_PORT"
APP_EXT_PORT="$DEF_APP_PORT"
APP_INT_PORT="$DEF_APP_PORT"
if [[ "$INSTALL_MODE" != "wings-only" && "$TUNNEL_MODE" == "none" && "$SSL_MODE" != "letsencrypt" ]]; then
  if [[ "$VPS_TYPE" == "standard" ]]; then
    prompt_port APP_EXT_PORT "Port Panel (HTTP)" "$DEF_APP_PORT"
    APP_INT_PORT="$APP_EXT_PORT"
  else
    prompt_port APP_EXT_PORT "Port Panel Eksternal" "$DEF_APP_PORT"
    prompt_port APP_INT_PORT "Port Panel Internal (Nginx)" "$APP_EXT_PORT"
  fi
fi

WINGS_PORT="8080"
SFTP_PORT="2022"
LOC_SHORT='id-1'
LOC_LONG='Indonesia'
NODE_NAME='Node-1'
ALLOC_PORTS="$DEF_ALLOC"
AUTO_PAIR="true"

if [[ "$INSTALL_MODE" != "panel-only" ]]; then
  prompt_port WINGS_PORT "Port Wings" "8080"
  prompt_port SFTP_PORT "Port SFTP Wings" "2022"
fi

if [[ "$INSTALL_MODE" == "panel-wings" ]]; then
  prompt_yn AUTO_PAIR "Konfigurasi otomatis Location, Node, dan Allocation?" "Y"
  if [[ "$AUTO_PAIR" == "true" ]]; then
    prompt_input LOC_SHORT "Kode lokasi" "$LOC_SHORT"
    prompt_input LOC_LONG "Deskripsi lokasi" "$LOC_LONG"
    prompt_input NODE_NAME "Nama node Wings" "$NODE_NAME"
    prompt_input ALLOC_PORTS "Alokasi port server" "$DEF_ALLOC"
  fi
fi

ADMIN_EMAIL='admin@cmnty.id'
ADMIN_USER='admin'
ADMIN_FIRST='CMNTY'
ADMIN_LAST='DEV'
ADMIN_PASS=""
TIMEZONE='Asia/Jakarta'

if [[ "$INSTALL_MODE" != "wings-only" ]]; then
  step_header "05" "06" "Akun Admin"
  prompt_input ADMIN_EMAIL "Email admin" "$ADMIN_EMAIL"
  prompt_input ADMIN_USER "Username admin" "$ADMIN_USER"
  prompt_input ADMIN_FIRST "Nama depan" "$ADMIN_FIRST"
  prompt_input ADMIN_LAST "Nama belakang" "$ADMIN_LAST"
  prompt_input ADMIN_PASS "Kata sandi admin (kosongkan untuk dibuat otomatis)" ""
  prompt_input TIMEZONE "Zona waktu" "$TIMEZONE"
fi

step_header "06" "06" "Fitur Tambahan"
ENABLE_REG="true"
ENABLE_SHOP="true"
ENABLE_PAY="false"
GEO_IDMY="true"
ANTI_DDOS="true"
ANTI_MALWARE="true"
PAY_BASE='https://tako-ashen.vercel.app/api/payment/tako'
PAY_USER='cmnty'
PAY_RAM="500"
PAY_DISK="300"
PAY_CPU="100"
PAY_DAY="100"
PAY_MIN="1000"

if [[ "$INSTALL_MODE" != "wings-only" ]]; then
  prompt_yn ENABLE_REG "Registrasi publik (/auth/register)?" "Y"
  prompt_yn ENABLE_SHOP "Halaman Shop (/shop)?" "Y"
  if [[ "$ENABLE_SHOP" == "true" ]]; then
    prompt_yn ENABLE_PAY "Aktifkan Pembayaran QRIS?" "n"
    if [[ "$ENABLE_PAY" == "true" ]]; then
      CUSTOM_PAY="false"
      prompt_yn CUSTOM_PAY "Ubah merchant dan tarif Tako? (bawaan: $PAY_USER)" "n"
      if [[ "$CUSTOM_PAY" == "true" ]]; then
        prompt_input PAY_USER "Username merchant Tako" "$PAY_USER"
        prompt_input PAY_BASE "Base URL API Tako" "$PAY_BASE"
        prompt_num PAY_RAM "Harga RAM per GB (Rp)" "$PAY_RAM" 0
        prompt_num PAY_DISK "Harga Disk per GB (Rp)" "$PAY_DISK" 0
        prompt_num PAY_CPU "Harga CPU per 100% (Rp)" "$PAY_CPU" 0
        prompt_num PAY_DAY "Harga per hari (Rp)" "$PAY_DAY" 0
        prompt_num PAY_MIN "Minimal pembayaran (Rp)" "$PAY_MIN" 100
      fi
    fi
  fi
  prompt_yn GEO_IDMY "Batasi akses hanya IP Indonesia & Malaysia?" "Y"
fi

CONFIGURE_UFW="true"
INSTALL_REDIS="true"
SWAP_DEFAULT="Y"
CUR_SWAP_KB=0
ROOT_AVAIL_KB=0
if [[ -r /proc/meminfo ]]; then
  CUR_SWAP_KB="$(awk '/^SwapTotal:/ {print $2+0; exit}' /proc/meminfo 2>/dev/null || echo 0)"
fi
if command -v df >/dev/null 2>&1; then
  ROOT_AVAIL_KB="$(df -Pk / 2>/dev/null | awk 'NR==2 {print $4+0}' || echo 0)"
fi
if (( CUR_SWAP_KB >= 1048576 )) || (( ROOT_AVAIL_KB > 0 && ROOT_AVAIL_KB < 4194304 )); then
  SWAP_DEFAULT="N"
fi
if (( ROOT_AVAIL_KB > 0 && ROOT_AVAIL_KB < 524288 )); then
  note_warn "Sisa ruang disk / sangat kecil ($(( ROOT_AVAIL_KB / 1024 )) MB). Kosongkan ruang minimal ~1 GB agar MariaDB/Panel tidak gagal."
fi
ENABLE_SWAP="true"
prompt_yn CONFIGURE_UFW "Konfigurasi firewall UFW?" "Y"
prompt_yn ANTI_DDOS "Aktifkan Anti-DDoS Protection?" "Y"
if [[ "$INSTALL_MODE" != "panel-only" ]]; then
  prompt_yn ANTI_MALWARE "Aktifkan Anti-File DDoS & Malware?" "Y"
fi
prompt_yn INSTALL_REDIS "Aktifkan Redis?" "Y"
prompt_yn ENABLE_SWAP "Buat swapfile 2 GB?" "$SWAP_DEFAULT"

card_top "Ringkasan" "${C_RULE:-}" "${C_WHITE:-}${C_BOLD:-}"
if (( UI_CONTENT >= 34 )); then
  card_sec "INFRASTRUKTUR" "${C_RULE:-}"
fi
card_kv "Tipe VPS" "${C_WHITE:-}${C_BOLD:-}${VPS_TYPE_LABEL}${C_RESET:-}" "${C_RULE:-}"
card_kv "Mode Instalasi" "${C_CYAN:-}${C_BOLD:-}${INSTALL_MODE_LABEL}${C_RESET:-}" "${C_RULE:-}"
card_kv "OS" "${C_WHITE:-}${OS_DISPLAY:-${OS_TARGET}}${C_RESET:-}" "${C_RULE:-}"
card_kv "Endpoint VPS" "${C_WHITE:-}${PUBLIC_IP} ${C_MUTED:-}(SSH :${SSH_PORT})${C_RESET:-}" "${C_RULE:-}"
if [[ "$INSTALL_MODE" != "wings-only" ]]; then
  if (( UI_CONTENT >= 34 )); then
    card_sep "${C_RULE:-}"
    card_sec "PANEL & AKSES" "${C_RULE:-}"
  fi
  card_kv "Koneksi Panel" "${C_CYAN:-}${TUNNEL_MODE}${DOMAIN:+ (${DOMAIN})}${C_RESET:-}" "${C_RULE:-}"
  if [[ "$TUNNEL_MODE" == "named-cloudflare" && -n "${DOMAIN:-}" ]]; then
    card_kv "Published Route" "${C_WHITE:-}${DOMAIN} ${C_ACCENT:-}${G_ARROW}${C_RESET:-} ${C_CYAN:-}http://127.0.0.1:8088${C_RESET:-}" "${C_RULE:-}"
    if [[ "$INSTALL_MODE" != "panel-only" && -n "${WINGS_DOMAIN:-}" ]]; then
      card_kv "Route Wings" "${C_WHITE:-}${WINGS_DOMAIN} ${C_ACCENT:-}${G_ARROW}${C_RESET:-} ${C_CYAN:-}http://127.0.0.1:${WINGS_PORT}${C_RESET:-}" "${C_RULE:-}"
    fi
  elif [[ "$TUNNEL_MODE" == "none" && "$SSL_MODE" != "letsencrypt" ]]; then
    if [[ "$VPS_TYPE" == "standard" ]]; then
      card_kv "Port Panel" "${C_WHITE:-}${APP_EXT_PORT}${C_RESET:-}" "${C_RULE:-}"
    else
      card_kv "Port Panel" "${C_WHITE:-}${APP_EXT_PORT} ${C_ACCENT:-}${G_ARROW}${C_RESET:-} ${C_WHITE:-}${APP_INT_PORT}${C_RESET:-}" "${C_RULE:-}"
    fi
  fi
  card_kv "Akun Admin" "${C_WHITE:-}${ADMIN_EMAIL} ${C_MUTED:-}(${ADMIN_USER})${C_RESET:-}" "${C_RULE:-}"
  if (( UI_KV_VAL_MAX >= 58 )); then
    card_kv "Fitur Web" "${C_TEXT:-}Register: ${C_RESET:-}$(bool_badge "$ENABLE_REG") ${C_RULE:-}${G_SEP:-|}${C_RESET:-} ${C_TEXT:-}Shop: ${C_RESET:-}$(bool_badge "$ENABLE_SHOP") ${C_RULE:-}${G_SEP:-|}${C_RESET:-} ${C_TEXT:-}QRIS: ${C_RESET:-}$(bool_badge "$ENABLE_PAY")" "${C_RULE:-}"
  else
    card_kv "Register" "$(bool_badge "$ENABLE_REG")" "${C_RULE:-}"
    card_kv "Shop" "$(bool_badge "$ENABLE_SHOP")" "${C_RULE:-}"
    card_kv "QRIS" "$(bool_badge "$ENABLE_PAY")" "${C_RULE:-}"
  fi
  card_kv "Geo ID/MY" "$(bool_badge "$GEO_IDMY")" "${C_RULE:-}"
fi
if [[ "$INSTALL_MODE" != "panel-only" ]]; then
  card_kv "Wings / SFTP" "${C_WHITE:-}${WINGS_PORT} / ${SFTP_PORT}${C_RESET:-}" "${C_RULE:-}"
  if [[ "$INSTALL_MODE" == "panel-wings" && "$AUTO_PAIR" == "true" ]]; then
    card_kv "Node Auto-Pair" "${C_ACCENT:-}${NODE_NAME}${C_RESET:-} ${C_MUTED:-}(${LOC_SHORT}) ${G_SEP:-|} ${ALLOC_PORTS}${C_RESET:-}" "${C_RULE:-}"
  fi
fi
if (( UI_CONTENT >= 34 )); then
  card_sep "${C_RULE:-}"
  card_sec "SISTEM & KEAMANAN" "${C_RULE:-}"
fi
if (( UI_KV_VAL_MAX >= 54 )); then
  card_kv "Sistem" "${C_TEXT:-}UFW: ${C_RESET:-}$(bool_badge "$CONFIGURE_UFW") ${C_RULE:-}${G_SEP:-|}${C_RESET:-} ${C_TEXT:-}Redis: ${C_RESET:-}$(bool_badge "$INSTALL_REDIS") ${C_RULE:-}${G_SEP:-|}${C_RESET:-} ${C_TEXT:-}Swap: ${C_RESET:-}$(bool_badge "$ENABLE_SWAP")" "${C_RULE:-}"
  card_kv "Keamanan" "${C_TEXT:-}Anti-DDoS: ${C_RESET:-}$(bool_badge "$ANTI_DDOS") ${C_RULE:-}${G_SEP:-|}${C_RESET:-} ${C_TEXT:-}Anti-Malware: ${C_RESET:-}$(bool_badge "$ANTI_MALWARE")" "${C_RULE:-}"
else
  card_kv "Firewall UFW" "$(bool_badge "$CONFIGURE_UFW")" "${C_RULE:-}"
  card_kv "Anti-DDoS" "$(bool_badge "$ANTI_DDOS")" "${C_RULE:-}"
  card_kv "Anti-Malware" "$(bool_badge "$ANTI_MALWARE")" "${C_RULE:-}"
  card_kv "Redis" "$(bool_badge "$INSTALL_REDIS")" "${C_RULE:-}"
  card_kv "Swap 2 GB" "$(bool_badge "$ENABLE_SWAP")" "${C_RULE:-}"
fi
card_bottom "${C_RULE:-}"
printf "\n" >&4

CONFIRM_INSTALL="true"
prompt_yn CONFIRM_INSTALL "Lanjutkan instalasi?" "Y"
if [[ "$CONFIRM_INSTALL" != "true" ]]; then
  log_info "Instalasi dibatalkan."
  exit 0
fi

TMP_WORKDIR="$(cmnty_pick_workdir)"
TMP_PAYLOAD="$(mktemp "${TMP_WORKDIR}/cmntypanel-cfg.XXXXXX.json")"
TMP_SCRIPT="$(mktemp "${TMP_WORKDIR}/cmntypanel-run.XXXXXX.sh")"
chmod 600 "$TMP_PAYLOAD"
chmod 700 "$TMP_SCRIPT"

cat > "$TMP_PAYLOAD" <<JSONEOF
{
  "config": {
    "profileName": $(json_str "CLI ($PUBLIC_IP)"),
    "vpsType": $(json_str "$VPS_TYPE"),
    "publicIp": $(json_str "$PUBLIC_IP"),
    "sshUser": "root",
    "sshExternalPort": $SSH_PORT,
    "sshInternalPort": $SSH_PORT,
    "appExternalPort": $APP_EXT_PORT,
    "appInternalPort": $APP_INT_PORT,
    "wingsExternalPort": $WINGS_PORT,
    "sftpExternalPort": $SFTP_PORT,
    "osTarget": $(json_str "$OS_TARGET"),
    "installMode": $(json_str "$INSTALL_MODE"),
    "tunnelMode": $(json_str "$TUNNEL_MODE"),
    "useCustomDomain": $USE_CUSTOM_DOMAIN,
    "domain": $(json_str "$DOMAIN"),
    "wingsDomain": $(json_str "$WINGS_DOMAIN"),
    "sslMode": $(json_str "$SSL_MODE"),
    "timezone": $(json_str "$TIMEZONE"),
    "adminEmail": $(json_str "$ADMIN_EMAIL"),
    "adminUsername": $(json_str "$ADMIN_USER"),
    "adminFirstName": $(json_str "$ADMIN_FIRST"),
    "adminLastName": $(json_str "$ADMIN_LAST"),
    "dbName": $(json_str 'panel'),
    "dbUser": $(json_str 'pterodactyl'),
    "configureUfw": $CONFIGURE_UFW,
    "enableSwap": $ENABLE_SWAP,
    "installRedis": $INSTALL_REDIS,
    "bindAllInterfaces": true,
    "autoUnattended": true,
    "autoPairWings": $AUTO_PAIR,
    "enablePublicRegister": $ENABLE_REG,
    "enableSelfServiceServers": $ENABLE_SHOP,
    "enableShopPayment": $ENABLE_PAY,
    "restrictGeoIdMy": $GEO_IDMY,
    "enableAntiDdosProtection": $ANTI_DDOS,
    "enableAntiMalwareAutoBan": $ANTI_MALWARE,
    "paymentBaseUrl": $(json_str "$PAY_BASE"),
    "paymentUsername": $(json_str "$PAY_USER"),
    "paymentPricePerGbRam": $PAY_RAM,
    "paymentPricePerGbDisk": $PAY_DISK,
    "paymentPricePer100Cpu": $PAY_CPU,
    "paymentPricePerDay": $PAY_DAY,
    "paymentBillingMode": "per-day",
    "paymentDefaultDurationDays": 1,
    "paymentMaxDurationDays": 365,
    "paymentMinAmount": $PAY_MIN,
    "locationShort": $(json_str "$LOC_SHORT"),
    "locationLong": $(json_str "$LOC_LONG"),
    "nodeName": $(json_str "$NODE_NAME"),
    "allocationPorts": $(json_str "$ALLOC_PORTS"),
    "ports": []
  },
  "adminPassword": $(json_str "$ADMIN_PASS"),
  "tunnelToken": $(json_str "$TUNNEL_TOKEN")
}
JSONEOF

echo "" >&4
if ! cmnty_post_fetch_script "${CMNTY_API_BASE}/api/cli/build" "$TMP_PAYLOAD" "$TMP_SCRIPT" "Menyiapkan instalasi"; then
  exit 1
fi
rm -f "$TMP_PAYLOAD"

ui_pulse_launch "Menjalankan instalasi..."
bash "$TMP_SCRIPT"