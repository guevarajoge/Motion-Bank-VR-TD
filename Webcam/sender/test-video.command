#!/bin/zsh
# Test mode: same as start.command, but plays a looping dance video instead of the webcam.
# Default: street-dancer.mp4 (Mixkit, free licence, downloaded on first run, not stored in git).
# Other file: ./test-video.command myclip.mp4   (file must be in web/videos/)
cd "$(dirname "$0")"
V=${1:-street-dancer.mp4}
if [ "$V" = street-dancer.mp4 ] && [ ! -f web/videos/$V ]; then
  echo "Downloading test video…"
  curl -sfL -o web/videos/$V "https://assets.mixkit.co/videos/3628/3628-360.mp4" || { echo "Download failed"; exit 1; }
fi
PAGE_QUERY="?video=videos/$V" exec ./start.command
