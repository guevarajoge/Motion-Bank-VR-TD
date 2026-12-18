# Roadmap

Goal: drive the TouchDesigner rig on the **Main MacBook** live, from cheap cameras, using the same
OSC format as the recordings (`/h:<Bone> x y z`, UDP 6161).

## v0.1: Webcam sender on Van Test ✅
- Chrome + MediaPipe pose (lite, CPU) + perl relay → OSC. Double-click `Webcam/sender/start.command`.

## v0.2: Rig moves live (next)
- [ ] First live test with `showcase.7.toe` on the Main MacBook.
- [ ] Tune scale / hip height / axis flips by eye; save the good values as defaults.
- [ ] Smooth jitter (simple filter on hands and feet).
- [ ] Fix any bones that look wrong (spine, shoulders, end sites).

## v0.3: Reliable for sessions
- [ ] Auto-reconnect and a clear "sending / not sending" status.
- [ ] Hold the last pose when the person leaves the frame.
- [ ] Short how-to for performers (light, distance, framing).

## v0.4: iPhone sender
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
