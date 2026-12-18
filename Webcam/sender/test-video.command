#!/bin/zsh
# Test mode: same as start.command, but plays a looping dance video instead of the webcam.
# Default: dancer.webm (upright, tracks well). Alternative: ./test-video.command street-dancer.mp4
# (Mixkit, downloaded on first run, not in git; floor work, tracks worse). Any file in web/videos/ works.
cd "$(dirname "$0")"
V=${1:-dancer.webm}
if [ "$V" = street-dancer.mp4 ] && [ ! -f web/videos/$V ]; then
  echo "Downloading test video…"
  curl -sfL -o web/videos/$V "https://assets.mixkit.co/videos/3628/3628-360.mp4" || { echo "Download failed"; exit 1; }
fi
PAGE_QUERY="?video=videos/$V" exec ./start.command
