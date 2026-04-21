# Runtime Notes

## Preferred Runtime

This skill uses Memo's bundled CLI directly:

- `whisper-cli`: `/Applications/Memo.app/Contents/Resources/addon/whisper/bin/1.8.2/whisper-cli`

This avoids depending on Memo's local HTTP service or the Memo desktop UI staying open.

## Default Model Order

Use the first existing file in this order unless the user explicitly overrides it:

1. `$MEMO_WHISPER_MODEL`
2. `~/Library/Application Support/Memo/models/ggml-large-v3-turbo.bin`
3. `~/Library/Application Support/Memo/models/ggml-large-v3.bin`
4. `~/Library/Application Support/Memo/models/Memo-large.zh.bin`
5. `~/Library/Application Support/Memo/models/ggml-distil-large-v3.bin`

## Supported Direct Input Formats

`whisper-cli` accepts:
- `flac`
- `mp3`
- `ogg`
- `wav`

If the source is another format such as `mp4`, `m4a`, or `mov`, convert it with `ffmpeg` first. The helper script does this automatically when `ffmpeg` is available.

## Default Output Layout

If no output directory is supplied, write to:

```text
/Users/wanglingwei/Library/Mobile Documents/com~apple~CloudDocs/~Vibe-Coding/transcribe
```

If `MEMO_TRANSCRIBE_OUTPUT_DIR` is set, use that path instead.

Raw files:
- `<stem>.raw.txt`
- `<stem>.raw.json`
- `<stem>.raw.srt`
- `<stem>.raw.vtt`

Corrected files should be written next to the raw files:
- `<stem>.proofread.txt`
- `<stem>.proofread.srt`
- `<stem>.proofread.vtt`
