---
name: memo-local-transcribe
description: "Use Memo's bundled Whisper CLI to transcribe local media into raw text, proofread transcript files, and subtitle files. Trigger this skill when the user wants offline transcription on this Mac, especially if they mention Memo, local Whisper, automatic transcript cleanup, or SRT/VTT subtitles."
---

# Memo Local Transcribe

## Overview

Use this skill to transcribe local media with the Memo app already installed on this Mac. The skill runs Memo's bundled `whisper-cli` directly, defaults to `ggml-large-v3-turbo.bin`, writes raw transcript artifacts first, and then creates proofread transcript and subtitle files without requiring the Memo app UI to stay open.

The preferred shell entrypoint is:

```bash
memo-local-transcribe --input "/absolute/path/to/media"
```

This command is intentionally tool-agnostic so the same workflow can be reused from Codex, Claude Code, Gemini CLI, Antigravity, and OpenCode.

Read these resources as needed:
- `references/runtime-notes.md`
- `references/proofreading-rules.md`
- `scripts/memo_transcribe.sh --help`

## When To Use

Trigger this skill when the user asks for any of the following:
- transcribe a local audio or video file with Memo or local Whisper
- generate `txt`, `json`, `srt`, or `vtt` from media
- automatically proofread the transcript after transcription
- create a subtitle version in addition to plain text

Do not use this skill when the user only wants a summary, translation, or TTS output.

## Workflow

### 1. Resolve the media file

If the user already provided a path, use it directly. If the file format is not one of `flac`, `mp3`, `ogg`, or `wav`, use the helper script and let it convert the media with `ffmpeg` before transcription.

### 2. Prefer direct CLI mode

Default to Memo's bundled `whisper-cli`, not Memo's HTTP local service. This avoids needing the Memo desktop UI to stay open. Only use the `/inference` HTTP service if the user explicitly asks for that path or if the CLI path is unavailable.

### 3. Run the helper script

Use:

```bash
memo-local-transcribe --input "/absolute/path/to/media"
```

Defaults:
- model: `ggml-large-v3-turbo.bin`
- language: `zh`
- output directory: `/Users/wanglingwei/Library/Mobile Documents/com~apple~CloudDocs/~Vibe-Coding/transcribe`

Optional override:
- set `MEMO_TRANSCRIBE_OUTPUT_DIR` when the machine should write somewhere else by default

The script prints a manifest containing the raw output paths. Read those files after the command completes.

### 4. Keep the raw outputs

The script writes these files first:
- `<stem>.raw.txt`
- `<stem>.raw.json`
- `<stem>.raw.srt`
- `<stem>.raw.vtt`

Never delete or overwrite the raw outputs unless the user explicitly asks for replacement.

### 5. Create proofread outputs

After raw transcription, create:
- `<stem>.proofread.txt`
- `<stem>.proofread.srt`
- `<stem>.proofread.vtt`

Use `references/proofreading-rules.md`.

Hard rules:
- preserve meaning, order, and speaker intent
- fix obvious ASR mistakes, punctuation, spacing, casing, and clearly wrong homophones
- preserve technical terms and mixed-language terms such as `AI`, `GPT`, `Claude`, `OpenAI`, product names, and URLs
- do not summarize, condense, or paraphrase for style
- if uncertain, keep the raw wording

### 6. Handle subtitles conservatively

For subtitle correction:
- keep cue timestamps unchanged
- keep cue numbering unchanged
- only rewrite cue text
- keep cue count unchanged whenever possible
- if a cue is too ambiguous to repair safely, keep the raw cue text

`SRT` is the primary subtitle handoff format. Also keep `VTT` unless the user asks to skip it.

### 7. Return the result

If the transcript is short and the user asked for inline text, paste the corrected transcript in the response. Otherwise, report:
- corrected transcript path
- subtitle paths
- raw output directory
- model and language used

## Failure Handling

- If `whisper-cli` is missing, report that the local Memo bundle is unavailable.
- If the default model is missing, follow `references/runtime-notes.md` and fall back to the next installed Memo model.
- If the input format is unsupported and `ffmpeg` is unavailable, stop and tell the user that conversion is required.

## Examples

> "帮我转写这个 mp3，并自动校对，给我字幕"

1. Run `memo_transcribe.sh` on the input file.
2. Read `.raw.txt` and `.raw.srt`.
3. Write `.proofread.txt`, `.proofread.srt`, and `.proofread.vtt`.
4. Return the output paths and a short quality note.

> "transcribe this lecture with Memo local model and keep raw + corrected versions"

1. Run direct CLI mode with the default Memo model.
2. Preserve all raw artifacts.
3. Create corrected transcript and subtitle files next to them.
4. Summarize where the files were written.
