#!/usr/bin/env bash
set -euo pipefail

usage() {
  cat <<'EOF'
Usage:
  memo_transcribe.sh --input FILE [--output-dir DIR] [--model PATH] [--language LANG] [--threads N]

Options:
  --input FILE       Input media path. Required.
  --output-dir DIR   Output directory. Defaults to $MEMO_TRANSCRIBE_OUTPUT_DIR or /Users/wanglingwei/Library/Mobile Documents/com~apple~CloudDocs/~Vibe-Coding/transcribe
  --model PATH       Memo Whisper model path. Defaults to the first installed preferred model.
  --language LANG    Whisper language code. Defaults to zh.
  --threads N        Optional thread count to pass to whisper-cli.
  -h, --help         Show this help text.
EOF
}

die() {
  printf 'ERROR: %s\n' "$*" >&2
  exit 1
}

abspath() {
  local path="$1"
  if [[ -d "$path" ]]; then
    (cd "$path" && pwd)
  else
    local dir base
    dir=$(dirname "$path")
    base=$(basename "$path")
    (cd "$dir" && printf '%s/%s\n' "$(pwd)" "$base")
  fi
}

choose_model() {
  local candidates=(
    "${MEMO_WHISPER_MODEL:-}"
    "$HOME/Library/Application Support/Memo/models/ggml-large-v3-turbo.bin"
    "$HOME/Library/Application Support/Memo/models/ggml-large-v3.bin"
    "$HOME/Library/Application Support/Memo/models/Memo-large.zh.bin"
    "$HOME/Library/Application Support/Memo/models/ggml-distil-large-v3.bin"
  )
  local candidate
  for candidate in "${candidates[@]}"; do
    [[ -n "$candidate" && -f "$candidate" ]] && {
      printf '%s\n' "$candidate"
      return 0
    }
  done
  return 1
}

INPUT=""
OUTPUT_DIR=""
MODEL=""
LANGUAGE="zh"
THREADS=""

while [[ $# -gt 0 ]]; do
  case "$1" in
    --input)
      [[ $# -ge 2 ]] || die "--input requires a value"
      INPUT="$2"
      shift 2
      ;;
    --output-dir)
      [[ $# -ge 2 ]] || die "--output-dir requires a value"
      OUTPUT_DIR="$2"
      shift 2
      ;;
    --model)
      [[ $# -ge 2 ]] || die "--model requires a value"
      MODEL="$2"
      shift 2
      ;;
    --language)
      [[ $# -ge 2 ]] || die "--language requires a value"
      LANGUAGE="$2"
      shift 2
      ;;
    --threads)
      [[ $# -ge 2 ]] || die "--threads requires a value"
      THREADS="$2"
      shift 2
      ;;
    -h|--help)
      usage
      exit 0
      ;;
    *)
      die "unknown argument: $1"
      ;;
  esac
done

[[ -n "$INPUT" ]] || {
  usage >&2
  die "--input is required"
}

[[ -f "$INPUT" ]] || die "input file not found: $INPUT"

WHISPER_CLI="/Applications/Memo.app/Contents/Resources/addon/whisper/bin/1.8.2/whisper-cli"
[[ -x "$WHISPER_CLI" ]] || die "whisper-cli not found at: $WHISPER_CLI"

if [[ -z "$MODEL" ]]; then
  MODEL=$(choose_model) || die "no Memo Whisper model found under ~/Library/Application Support/Memo/models"
fi
[[ -f "$MODEL" ]] || die "model not found: $MODEL"

INPUT_ABS=$(abspath "$INPUT")
BASENAME=$(basename "$INPUT_ABS")
STEM="${BASENAME%.*}"

if [[ -z "$OUTPUT_DIR" ]]; then
  OUTPUT_DIR="${MEMO_TRANSCRIBE_OUTPUT_DIR:-$HOME/Library/Mobile Documents/com~apple~CloudDocs/~Vibe-Coding/transcribe}"
fi
mkdir -p "$OUTPUT_DIR"
OUTPUT_DIR_ABS=$(abspath "$OUTPUT_DIR")

SOURCE_AUDIO="$INPUT_ABS"
CONVERTED_INPUT="no"
LOWER_INPUT=$(printf '%s' "$INPUT_ABS" | tr '[:upper:]' '[:lower:]')

case "$LOWER_INPUT" in
  *.flac|*.mp3|*.ogg|*.wav)
    ;;
  *)
    command -v ffmpeg >/dev/null 2>&1 || die "unsupported input format and ffmpeg is not installed: $INPUT_ABS"
    SOURCE_AUDIO="$OUTPUT_DIR_ABS/$STEM.source.wav"
    ffmpeg -y -i "$INPUT_ABS" -vn -ar 16000 -ac 1 "$SOURCE_AUDIO" >/dev/null 2>&1
    CONVERTED_INPUT="yes"
    ;;
esac

RAW_PREFIX="$OUTPUT_DIR_ABS/$STEM.raw"
RAW_TXT="$RAW_PREFIX.txt"
RAW_JSON="$RAW_PREFIX.json"
RAW_SRT="$RAW_PREFIX.srt"
RAW_VTT="$RAW_PREFIX.vtt"

CMD=(
  "$WHISPER_CLI"
  -m "$MODEL"
  -l "$LANGUAGE"
  -otxt
  -oj
  -osrt
  -ovtt
  -of "$RAW_PREFIX"
  -np
  "$SOURCE_AUDIO"
)

if [[ -n "$THREADS" ]]; then
  CMD=(
    "$WHISPER_CLI"
    -t "$THREADS"
    -m "$MODEL"
    -l "$LANGUAGE"
    -otxt
    -oj
    -osrt
    -ovtt
    -of "$RAW_PREFIX"
    -np
    "$SOURCE_AUDIO"
  )
fi

"${CMD[@]}"

[[ -f "$RAW_TXT" ]] || die "expected output not found: $RAW_TXT"
[[ -f "$RAW_JSON" ]] || die "expected output not found: $RAW_JSON"
[[ -f "$RAW_SRT" ]] || die "expected output not found: $RAW_SRT"
[[ -f "$RAW_VTT" ]] || die "expected output not found: $RAW_VTT"

cat <<EOF
WHISPER_CLI=$WHISPER_CLI
MODEL=$(abspath "$MODEL")
LANGUAGE=$LANGUAGE
INPUT=$INPUT_ABS
SOURCE_AUDIO=$SOURCE_AUDIO
CONVERTED_INPUT=$CONVERTED_INPUT
OUTPUT_DIR=$OUTPUT_DIR_ABS
RAW_PREFIX=$RAW_PREFIX
RAW_TXT=$RAW_TXT
RAW_JSON=$RAW_JSON
RAW_SRT=$RAW_SRT
RAW_VTT=$RAW_VTT
EOF
