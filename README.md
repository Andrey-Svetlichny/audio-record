# audio-record

A small collection of scripts for recording long lectures (or any long-form audio) on macOS, cleaning the recording up into a single tagged `.m4a` file, and optionally transcribing it to subtitles.

The pipeline: **record → concatenate → prepare → transcribe**.

## TL;DR

- `record.sh` — records audio into `record_<DATE_TIME>.flac`, splitting into 1-hour files.
- `concat_flac.sh` — concatenates all `record_*.flac` files together.
- `prepare_audio.sh` — shrinks pauses to 7 seconds, converts to `.m4a`, adds metadata.
- `make_subtitles.py` — transcribes the audio to `.srt` subtitles using Whisper.

## Why

Long recordings (8–10 hours) are awkward to capture and process as one giant file. This toolkit:

- Records in rolling 1-hour, mono `.flac` chunks so a crash or interruption doesn't cost you the whole session.
- Joins the chunks back into a single lossless file.
- Trims long silences and compresses to a small, tagged AAC file for listening or archiving.
- Optionally transcribes the result to subtitles for a searchable/readable text version.

## Requirements

- macOS
- [SoX](https://sox.sourceforge.net/) (`brew install sox`) — used for recording via CoreAudio
- [FFmpeg](https://ffmpeg.org/) (`brew install ffmpeg`) — used for concatenation and processing
- A CoreAudio input device. The scripts default to a device named `"Portable Grand"` — change this in `record.sh` to match your own audio interface (check available devices with `sox -V6 -t coreaudio dummy dummy 2>&1 | grep -i coreaudio`, or via Audio MIDI Setup).
- For subtitles: Python 3 with [openai-whisper](https://github.com/openai/whisper) and `nltk` installed (`pip install openai-whisper nltk`). On first run, uncomment the `nltk.download(...)` lines in `make_subtitles.py` to fetch the tokenizer models, then comment them back out.

## Scripts

### `record.sh`

Records mono audio from the configured input device into `record_<DATE>_<TIME>.flac`, automatically splitting into a new file every hour so no single recording exceeds ~1 hour.

```bash
./record.sh
```

Stop recording with `Ctrl+C`. `caffeinate` keeps the Mac awake for the duration.

### `concat_flac.sh`

Run in the same directory as your `record_*.flac` files. Sorts them in natural/version order, builds a concat list, and joins them into a single `joined.flac`.

```bash
./concat_flac.sh
```

### `prepare_audio.sh`

Takes `joined.flac`, shrinks silences longer than 7 seconds down to 7 seconds, encodes to AAC at 48 kbps, and embeds metadata from `metadata.txt`. Outputs `joined.m4a`.

```bash
./prepare_audio.sh
```

### `metadata.txt`

FFmpeg metadata template used by `prepare_audio.sh`. Edit the placeholder fields before running:

```
;FFMETADATA1
title=<Put Title Here>
artist=<Put Artist Here>
album=<Album>
track=1
date=2026
```

### `make_subtitles.py`

Transcribes `joined.m4a` to subtitles using [Whisper](https://github.com/openai/whisper). Defaults to Russian (`language = "ru"`) and the `medium` model, writing an `.srt` file. Edit the top of the script to change:

- `path_audio` — input audio file (default `joined.m4a`)
- `language` — transcription language code
- `models` — list of Whisper model sizes to run (multiple entries produce one `.srt` per model, e.g. `joined.model-medium.srt`)

```bash
python make_subtitles.py
```

> Note: runs on CPU (`fp16=False`), so a multi-hour recording can take a while, especially with `large`. The author notes `medium` produced better transcripts than `large` for both English audiobooks and Russian lectures — worth trying both models on a short sample before committing to a full run.

## Typical workflow

```bash
# 1. Start recording (leave running for the duration of the lecture)
./1-record.sh

# 2. Once done, join all the hourly chunks
./2-concat_flac.sh

# 3. Fill in metadata.txt with the real title/artist/album

# 4. Trim silence, compress, and tag the final file
./3-prepare_audio.sh
# Result: joined.m4a

# 5. (Optional) Transcribe to subtitles
python make_subtitles.py
# Result: joined.model-medium.srt
```
## Monitoring during recording
```
sox -V3 -t coreaudio "Portable Grand" -c 2 -t coreaudio default
```


## Design notes

- **Recording uses SoX, not FFmpeg.** FFmpeg can record directly from CoreAudio and looks like the simpler option, but in practice it introduced audible noise into the recording. SoX doesn't have this problem, hence the split: SoX for capture, FFmpeg for everything downstream (concatenation, silence trimming, encoding).
- **`concat_flac.sh` re-encodes instead of stream-copying.** FFmpeg's concat demuxer supports a `-c copy` flag to join files without re-encoding, but it produced incorrect output here (misaligned/corrupted audio). Re-encoding is slower but reliable, so that's the default.

## Notes & limitations

- All scripts assume they're run from the directory containing the audio files.
- `record.sh` is hardcoded to the `"Portable Grand"` input device and 1-hour (3600s) chunks — adjust the `sox` command if you need a different device or chunk length.
- The silence threshold/duration in `prepare_audio.sh` (`-35dB`, 7s) can be tuned for noisier or quieter source material.
- `make_subtitles.py` hardcodes the input filename, language, and model list — edit the script rather than passing arguments.

## License

No license specified.

## Andrei Svetlichny 2026
