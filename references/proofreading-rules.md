# Proofreading Rules

## Goal

Turn the raw Memo Whisper output into a cleaner transcript and subtitle set without changing what the speaker meant.

## Transcript Rules

- Preserve meaning, sequence, and scope.
- Fix obvious ASR mistakes, punctuation, spacing, casing, and repeated filler caused by decoding noise.
- Preserve technical terms, brand names, URLs, command names, and mixed Chinese-English phrases.
- Do not summarize.
- Do not rewrite into a more formal article.
- Do not invent missing content.
- If a phrase is uncertain, prefer the raw wording over an aggressive correction.

## Subtitle Rules

- Keep timestamps unchanged.
- Keep cue numbering unchanged.
- Only modify cue text.
- Keep each cue close in length to the raw cue.
- If the raw cue is too ambiguous, keep it as-is.

## Common Fixes Worth Applying

- `A` in Chinese tech context often means `AI`.
- Restore obvious punctuation around enumerations, examples, and quoted terms.
- Normalize spaces around English words embedded in Chinese sentences.
- Keep product names consistent across the transcript and subtitles.

## Output Policy

Always keep both versions:
- raw
- proofread

Do not overwrite the raw files unless the user explicitly asks for in-place replacement.
