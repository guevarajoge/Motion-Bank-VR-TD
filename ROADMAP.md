# Roadmap

Goal: drive the TouchDesigner rig on the **Main MacBook** live, from cheap cameras, using the same
OSC format as the recordings (`/h:<Bone> x y z`, UDP 6161).

Milestones are named; release tags (v0.x.y) follow semver separately.

## 1. Webcam sender on Van Test ✅
- Chrome + MediaPipe pose (lite, CPU) + perl relay → OSC. Double-click `Webcam/sender/start.command`.

## 2. Rig moves live (in progress)
- [x] Data reaches the Main MacBook rig (rig moves).
- [x] Ignore false detections (empty room).
- [x] Test fixture: looping dance video instead of the webcam (`test-video.command`).
- [ ] First live test with `showcase.7.toe` on the Main MacBook.
- [ ] Tune scale / hip height / axis flips by eye; save the good values as defaults.
- [ ] Smooth jitter (simple filter on hands and feet).
- [ ] Fix any bones that look wrong (spine, shoulders, end sites).

## 3. Reliable for sessions
- [ ] Auto-reconnect and a clear "sending / not sending" status.
- [ ] Hold the last pose when the person leaves the frame.
- [ ] Short how-to for performers (light, distance, framing).

## 4. Application
- [x] Source switch: **Camera** or **Video file** (mp4, webm, mov; drag-and-drop).
- [ ] One window app: start/stop, target IP field, status, tuning sliders (no Terminal).
- [ ] Package it (double-click app on macOS).

## 5. iPhone sender
- [ ] iPhone as the camera, sending the same OSC to the Main MacBook.
- [ ] Options to compare:
  - **Web page** (MediaPipe in iPhone Safari), served from the Main MacBook over HTTPS
    (iPhone needs HTTPS for the camera). Nothing to install on the phone.
  - **Native app with ARKit body tracking**: true 3D skeleton, much better depth.
    Needs Xcode and an iPhone with A12 or newer.
- [ ] Pick one after a quick test; keep the bone names and OSC format identical.

## Later
- [ ] More than one person (`p1`, `p2` prefixes).
- [ ] Record live sessions in the same chunk format as the archive, for replay.
