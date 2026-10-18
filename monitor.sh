#!/bin/bash

# Monitor audio diring recording

# sox -V3 -t coreaudio "Portable Grand" -c 2 -t coreaudio default

echo Monitoring started
sox -V0 -t coreaudio "Portable Grand" -t coreaudio "Multi-Output Device REDMI"
