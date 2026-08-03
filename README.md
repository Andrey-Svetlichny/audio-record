# audio-record

## TLDR;

# Record and prepare audio lectures

- record.sh - records audio from the piano into record\_<DATE_TIME>.flac splitting into 1-hour files.
- concat_flac.sh - concatenates all record\*...flac together
- prepare_audio.sh - shrink pauses to 7 seconds, converts to .m4a, adds metadata
- make_subtitles.py - extract text (make subtitles) from audio

A small collection of shell scripts for recording long lectures (or any long-form audio) on macOS, then cleaning the recording up into a single, silence-trimmed, tagged `.m4a` file ready for listening or archiving.

The pipeline is built around three steps: **record → concatenate → prepare**.

## Why

Long recordings (8–10 hours) are awkward to capture and process as one giant file. This toolkit:

- Records in rolling 1-hour `.flac` chunks so a crash or interruption doesn't cost you the whole session.
- Joins the chunks back into a single lossless file.
- Trims long silences, downmixes to mono, compresses to a small AAC file, and writes ID3-style metadata — producing a compact `.m4a` you can drop straight into a podcast/audiobook player.

## Requirements

- macOS
- [SoX](https://sox.sourceforge.net/) (`brew install sox`) — used for recording via CoreAudio
- [FFmpeg](https://ffmpeg.org/) (`brew install ffmpeg`) — used for concatenation and processing
- A CoreAudio input device. The scripts default to a device named `"Portable Grand"` — change this in `record.sh` to match your own audio interface (check available devices with `sox -V6 -t coreaudio dummy dummy 2>&1 | grep -i coreaudio` or via Audio MIDI Setup).

## Scripts

### `record.sh`

Records audio from the configured input device into `record_<DATE>_<TIME>.flac`, automatically splitting into new files every hour so no single recording exceeds ~1 hour.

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

Takes `joined.flac`, removes long silences (gaps longer than 7 seconds are shrunk down to 7 seconds), downmixes to mono, encodes to AAC at 48 kbps, and embeds metadata from `metadata.txt`. Outputs `joined.m4a`.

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

## Typical workflow

```bash
# 1. Start recording (leave running for the duration of the lecture)
./record.sh

# 2. Once done, join all the hourly chunks
./concat_flac.sh

# 3. Fill in metadata.txt with the real title/artist/album

# 4. Trim silence, compress, and tag the final file
./prepare_audio.sh

# Result: joined.m4a
```

## Notes

- All scripts assume they're run from the directory containing the audio files.
- `record.sh` is hardcoded to the `"Portable Grand"` input device and 1-hour (3600s) chunks — adjust the `sox` command if you need a different device or chunk length.
- The silence threshold/duration in `prepare_audio.sh` (`-35dB`, 7s) can be tuned for noisier or quieter source material.

## License

No license specified.
