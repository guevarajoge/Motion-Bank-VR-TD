# Webcam pose → OSC sender

Double-click **start.command**. The first time, type the main laptop's IP address.
A Chrome window opens with the webcam and a green skeleton. Close the Terminal window to stop.

**Test without a person:** double-click **test-video.command**. It plays a looping dance video
(`dancer.webm`; alternative `./test-video.command street-dancer.mp4`, downloaded on first run) instead of the webcam. In the window, the **Camera** / **Video file…** buttons switch the source (mp4, webm, mov), or drop a video on it.
**Playback** (video files): Pause/Play and speed 0.1×–1.5× (default 0.5×, remembered).
**Image** sliders (brightness, contrast) correct dark or overexposed footage; they apply to what the model sees and are remembered.

- Sends `/h:<Bone> x y z` (metres) to `<IP>:6161`, 29 bones, same names as `replay_chunks_osc.py`.
- Change the IP: delete `target.txt`, or run `./start.command 192.168.x.x`.
- Tuning goes in the page address, e.g. `http://localhost:8765/?scale=1.2&hip=1.0&fx=-1`:
  `minvis` (0.7), `minsize` (0.18, torso length: ignores small false detections), `scale`, `hip` (height offset), `fx`/`fy`/`fz` (axis flips), `maxfps` (default 20).

**Is it sending?** `cat status.txt` (updated every 5 s by the relay).

Files: `relay.pl` (perl, built into macOS), `web/index.html` (page, bone mapping),
`web/mediapipe/` (MediaPipe pose lite model, works offline).

MediaPipe files in `web/mediapipe/` are from Google (@mediapipe/tasks-vision 1.4.0, pose_landmarker_lite), Apache-2.0.
