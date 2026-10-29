#!/bin/bash

# Concat record audio files

printf "file '%s'\n" record*.flac | sort -V >list.txt
cat list.txt
ffmpeg -f concat -safe 0 -i list.txt joined.flac
rm list.txt
