#!/bin/bash

# Record audio lecture from piano

caffeinate -id sox --buffer 65536 -V3 -t coreaudio "Portable Grand" -c 1 record_$(date +%F_%H-%M).flac trim 0 3600 : newfile : restart
