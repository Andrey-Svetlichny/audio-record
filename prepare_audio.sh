#!/bin/bash

# Trim silences + mono + compress
# Add metadata

INPUT="joined.flac"
OUTPUT="joined.m4a"

ffmpeg -i "$INPUT" -i metadata.txt \
	-af "silenceremove=start_periods=1:start_threshold=-35dB:stop_periods=-1:stop_duration=7:stop_threshold=-35dB:stop_silence=7" \
	-c:a aac -b:a 48k \
	-map_metadata 1 \
	"$OUTPUT"
