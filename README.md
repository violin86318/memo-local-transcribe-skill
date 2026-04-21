# Memo Local Transcribe Skill

Offline local transcription skill built on top of the Memo desktop app's bundled Whisper runtime.

It is designed for:
- Codex
- Claude Code
- Gemini CLI
- Antigravity
- OpenCode

Core capabilities:
- transcribe local media with Memo's bundled `whisper-cli`
- keep raw transcript artifacts
- generate subtitle files in `SRT` and `VTT`
- support post-transcription proofreading workflow

## Requirements

- macOS with `Memo.app` installed at `/Applications/Memo.app`
- a Memo Whisper model downloaded locally
- `ffmpeg` if you want automatic conversion from formats outside `flac`, `mp3`, `ogg`, or `wav`

Optional environment variables:

```bash
export MEMO_WHISPER_MODEL="$HOME/Library/Application Support/Memo/models/ggml-large-v3-turbo.bin"
export MEMO_TRANSCRIBE_OUTPUT_DIR="$HOME/Library/Mobile Documents/com~apple~CloudDocs/~Vibe-Coding/transcribe"
```

## Install

Clone the repo, then run:

```bash
./install.sh
```

This creates symlinks for:
- `~/.codex/skills/memo-local-transcribe`
- `~/.claude/skills/memo-local-transcribe`
- `~/.gemini/skills/memo-local-transcribe`
- `~/.gemini/antigravity/skills/memo-local-transcribe`
- `~/.opencode/.opencode/skills/memo-local-transcribe`
- `~/.local/bin/memo-local-transcribe`

## Command-Line Use

```bash
memo-local-transcribe --input "/absolute/path/to/file.mp3"
```

Optional flags:

```bash
memo-local-transcribe \
  --input "/absolute/path/to/file.mp3" \
  --language zh \
  --threads 8
```

## Default Output

If `MEMO_TRANSCRIBE_OUTPUT_DIR` is not set, files are written to:

```text
/Users/wanglingwei/Library/Mobile Documents/com~apple~CloudDocs/~Vibe-Coding/transcribe
```

Artifacts:
- `<stem>.raw.txt`
- `<stem>.raw.json`
- `<stem>.raw.srt`
- `<stem>.raw.vtt`

The skill workflow is intended to additionally create:
- `<stem>.proofread.txt`
- `<stem>.proofread.srt`
- `<stem>.proofread.vtt`

## Repo Layout

- `SKILL.md`: main skill instructions
- `agents/openai.yaml`: Codex/OpenAI skill metadata
- `scripts/`: shell entrypoints
- `references/`: runtime and proofreading guidance

## Reuse In Other Skills

If you want another Agent or another SKILL to reuse this transcription capability directly, read:

- `references/agent-reuse-manual.md`

That file contains:
- the exact command to run
- the manifest fields to read
- the naming rules for raw and proofread outputs
- the subtitle-safe proofreading rules
- a copy-ready block for another `SKILL.md`

## Notes

- The default model preference order is defined in `scripts/memo_transcribe.sh`.
- The top-level shell entrypoint resolves symlinks, so the same install can be reused across multiple agent tools.
