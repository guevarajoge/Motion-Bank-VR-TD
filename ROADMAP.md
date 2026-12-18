# Roadmap

Goal: drive the TouchDesigner rig on the **Main MacBook** live, from cheap cameras, using the same
OSC format as the recordings (`/h:<Bone> x y z`, UDP 6161).

**Principle: as economical as possible.** Both laptops are old: minimal CPU/GPU/RAM, no heavy patches.

**Roles:** **Sender** = captures pose and sends OSC (now: Van Test laptop; later iPhone).
**Receiver** = listens on UDP 6161 and renders (now: Main MacBook).

**What is rendered:** a **quad** between LeftHand, RightHand, RightFoot, LeftFoot. Plus a **debug view**
(toggle): every joint as a sphere and the bone lines between them.

Milestones are named; release tags (v0.x.y) follow semver separately.

## 1. Webcam sender on Van Test ✅
- Chrome + MediaPipe pose (lite, CPU) + perl relay → OSC. Double-click `Webcam/sender/start.command`.

## 2. Rig moves live (in progress)
- [x] Data reaches the Main MacBook rig (rig moves).
- [x] Ignore false detections (empty room).
- [x] Test fixture: looping dance video instead of the webcam (`test-video.command`).
- [x] First live test on the Main MacBook (receiver moves; upright, Y-up, hips 0.95 m).
- [x] Axes/scale checked against a replayed recording: left = +x on both, no flip needed; defaults kept.
- [ ] Smooth jitter (simple filter on hands and feet).
- [ ] Record button in the sender: record 20–30 s of Jorge (standing, fitted contrasting clothes, plain wall) as the reference test clip. Stock clips tried: belly dancer (skirt, but upright: current default), street dancer (floor work: worse).
- [ ] Fix any bones that look wrong (spine, shoulders, end sites).

## Next steps (as of 2026-12-18)
1. Sender: Record button + Jorge's own reference clip.
2. Receiver: commit `Receiver/receiver-v0.1.0.toe`, show the quad (hands + feet) next to the debug skeleton.
3. Sender: smoothing for hands and feet (they drive the quad).
4. Then open a PR `feature/webcam-mocap` → `main`.

## 3. Lightweight Receiver
- [ ] Step 1: standalone TouchDesigner file (`Receiver/receiver.toe`), not the full showcase: OSC In on 6161 →
      quad (hands + feet) + debug toggle (joint spheres + bone lines). Desktop window, no VR render.
- [ ] Step 2: decide if TouchDesigner is overkill; if so, replace it with a tiny app that draws the same
      quad + debug skeleton (e.g. a browser page or small native app), same OSC input.

## 4. Reliable for sessions
- [ ] Auto-reconnect and a clear "sending / not sending" status.
- [ ] Hold the last pose when the person leaves the frame.
- [ ] Short how-to for performers (light, distance, framing).

## 5. Sender application
- [x] Source switch: **Camera** or **Video file** (mp4, webm, mov; drag-and-drop).
- [x] Playback controls for video files: pause/play, speed 0.1×–1.5×.
- [x] Image controls: brightness + contrast (cheap 2D canvas filter on the model input), saved.
- [ ] One window app: start/stop, target IP field, status, tuning sliders (no Terminal).
- [ ] Package it (double-click app on macOS).

## 6. iPhone sender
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
