# Memo Local Transcribe 复用说明书

这份说明书的目标不是介绍原理，而是让另一个 Agent 或另一个 SKILL 在收到本地媒体文件后，可以直接按固定流程完成：

- 转写
- 读取原始产物
- 按规则校对
- 生成字幕版
- 返回结果路径

## 一句话结论

如果另一个 Agent 需要复用这套能力，默认不要去启动 Memo 的界面，也不要优先走本地 HTTP 服务。最稳的方式是直接调用已经安装好的命令：

```bash
memo-local-transcribe --input "/absolute/path/to/file"
```

## 适用场景

当满足以下任一条件时，应优先使用这套能力：

- 用户发来本地音频或视频文件，并要求转写
- 用户要求生成字幕
- 用户要求先转写再校对
- 其他 SKILL 需要把媒体内容转成可读文本后再继续处理

不适用的场景：

- 用户只要摘要，不要原始转写
- 用户要的是 TTS、配音、语音合成
- 输入不是本地文件，且当前任务并不包含先下载媒体这一步

## 当前机器上的固定约定

默认约定如下：

- 命令入口：`memo-local-transcribe`
- 底层运行时：`/Applications/Memo.app` 自带的 `whisper-cli`
- 默认模型：`ggml-large-v3-turbo.bin`
- 默认语言：`zh`
- 默认输出目录：`/Users/wanglingwei/Library/Mobile Documents/com~apple~CloudDocs/~Vibe-Coding/transcribe`

可选环境变量：

- `MEMO_WHISPER_MODEL`
- `MEMO_TRANSCRIBE_OUTPUT_DIR`

如果没有额外指定，直接使用默认值，不要反复询问用户。

## 输入要求

推荐输入：

- 绝对路径
- 本地文件

`whisper-cli` 直接支持：

- `flac`
- `mp3`
- `ogg`
- `wav`

如果输入是 `mp4`、`m4a`、`mov` 等其他格式，这个命令会在本机有 `ffmpeg` 时自动转换后再转写。

## 标准操作流程

### 1. 拿到绝对路径

如果用户发来的是本地文件，优先直接使用绝对路径。

不要把文件复制到临时目录再转写，除非当前任务另有要求。

### 2. 执行统一命令

执行：

```bash
memo-local-transcribe --input "/absolute/path/to/file"
```

如果用户明确要求改语言、模型或输出目录，再附加参数。否则不要加。

### 3. 读取标准输出中的 manifest

命令执行完成后，会输出一组 `KEY=VALUE` 形式的字段。其他 Agent 必须读取这些字段，而不是猜文件名。

关键字段：

- `MODEL`
- `LANGUAGE`
- `INPUT`
- `SOURCE_AUDIO`
- `CONVERTED_INPUT`
- `OUTPUT_DIR`
- `RAW_PREFIX`
- `RAW_TXT`
- `RAW_JSON`
- `RAW_SRT`
- `RAW_VTT`

其中最常用的是：

- `RAW_TXT`
- `RAW_SRT`
- `RAW_VTT`
- `OUTPUT_DIR`

### 4. 保留原始产物

原始产物是基线，不要覆盖：

- `<stem>.raw.txt`
- `<stem>.raw.json`
- `<stem>.raw.srt`
- `<stem>.raw.vtt`

如果后续要做校对，应该新建：

- `<stem>.proofread.txt`
- `<stem>.proofread.srt`
- `<stem>.proofread.vtt`

### 5. 做校对时必须遵守的规则

校对目标是“修正 ASR 错误”，不是“改写成文章”。

必须遵守：

- 保留原意
- 保留信息顺序
- 修正明显识别错误、标点、大小写、空格
- 保护术语、品牌名、产品名、URL、命令名
- 不得总结
- 不得扩写
- 不得脑补缺失内容

### 6. 做字幕校对时的额外规则

字幕校对比文本校对更保守。

必须遵守：

- 不改时间轴
- 不改编号
- 只改每个 cue 的文本
- 尽量不改 cue 数量
- 如果某句无法确定，保留原文，不要强改

### 7. 向用户返回什么

如果用户要求内联展示文本，可以给出校对后的正文。

无论是否内联展示，都应该明确返回：

- 使用的模型
- 输出目录
- 原始文本路径
- 原始字幕路径
- 校对后文本路径
- 校对后字幕路径

## 命名约定

如果输入文件名是：

```text
/path/to/demo.mp3
```

那么默认产物应是：

- `demo.raw.txt`
- `demo.raw.json`
- `demo.raw.srt`
- `demo.raw.vtt`
- `demo.proofread.txt`
- `demo.proofread.srt`
- `demo.proofread.vtt`

这些文件都应放在默认输出目录，或命令显式指定的输出目录中。

## 推荐处理优先级

当另一个 Agent 接到“转写”任务时，推荐按这个优先级执行：

1. 先跑 `memo-local-transcribe`
2. 先确认 `RAW_TXT`、`RAW_SRT`、`RAW_VTT` 已生成
3. 再做文本校对
4. 再做字幕校对
5. 最后返回路径和必要摘要

不要一边猜文件名一边校对。先拿 manifest，再读文件。

## 失败处理

### 命令不存在

如果 `memo-local-transcribe` 不存在，先检查是否已经安装这套 skill。

常见安装结果应包括：

- `~/.local/bin/memo-local-transcribe`
- `~/.claude/skills/memo-local-transcribe`
- `~/.gemini/skills/memo-local-transcribe`
- `~/.gemini/antigravity/skills/memo-local-transcribe`
- `~/.opencode/.opencode/skills/memo-local-transcribe`
- `~/.codex/skills/memo-local-transcribe`

### 模型不存在

如果默认模型不存在，按脚本内置顺序回退其他 Memo 已安装模型。

如果一个都找不到，再报告“本机缺少 Memo Whisper 模型”。

### 输入格式不支持

如果输入格式不是 `flac/mp3/ogg/wav`，命令会尝试用 `ffmpeg` 自动转换。

如果本机没有 `ffmpeg`，再报错，不要伪造成功。

### 用户只给了文件，不给额外说明

默认按以下方式处理：

- 语言：`zh`
- 模型：`ggml-large-v3-turbo.bin`
- 输出到固定目录
- 生成原始文本与字幕
- 如果当前技能目标包含“校对”，再生成 proofread 版本

## 其他 SKILL 可直接抄用的模板

下面这段文字可以直接放进另一个 `SKILL.md` 的执行部分。

```markdown
当用户提供本地音频或视频文件，并且当前任务需要转写或字幕时，直接调用已安装的 Memo 本地转写能力，不要优先启动 Memo UI，也不要优先使用本地 HTTP 服务。

执行：

`memo-local-transcribe --input "/absolute/path/to/file"`

执行后读取命令输出中的 manifest，至少取出：
- `RAW_TXT`
- `RAW_SRT`
- `RAW_VTT`
- `OUTPUT_DIR`

始终保留 raw 产物，不覆盖：
- `<stem>.raw.txt`
- `<stem>.raw.json`
- `<stem>.raw.srt`
- `<stem>.raw.vtt`

如果当前任务要求校对，则在同目录新建：
- `<stem>.proofread.txt`
- `<stem>.proofread.srt`
- `<stem>.proofread.vtt`

校对规则：
- 保留原意，不总结，不扩写
- 修正明显识别错误、标点、空格、大小写
- 保护术语、品牌名、命令名、URL
- 字幕校对时不得修改时间轴和编号，只能修改 cue 文本

最后向用户明确返回：
- 模型
- 输出目录
- 原始文本路径
- 原始字幕路径
- 校对后文本路径
- 校对后字幕路径
```

## 其他 Agent 最小可执行版本

如果另一个 Agent 只需要一份最短说明，可以只看下面这段：

```text
收到本地媒体文件后，先执行 memo-local-transcribe --input "/absolute/path/to/file"。
执行完成后，从标准输出读取 RAW_TXT、RAW_SRT、RAW_VTT、OUTPUT_DIR。
raw 文件永远保留，不覆盖。
如果任务要求校对，则新建 proofread.txt、proofread.srt、proofread.vtt。
文本校对只修正识别错误，不总结不扩写。
字幕校对不能修改时间轴和编号，只能改文字。
默认模型是 ggml-large-v3-turbo.bin，默认输出目录是 iCloud Drive 下的 ~Vibe-Coding/transcribe。
```
