#!/bin/zsh
# Test mode: same as start.command, but plays a looping dance video instead of the webcam.
# Uses the first video in web/videos/ (or pass a file name: ./test-video.command myclip.mp4).
cd "$(dirname "$0")"
V=${1:-$(ls web/videos | grep -iE '\.(mp4|webm|mov)$' | head -1)}
[ -z "$V" ] && { echo "Put a video in web/videos/ first."; exit 1; }
PAGE_QUERY="?video=videos/$V" exec ./start.command
