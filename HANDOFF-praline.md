# Handoff → Praline (Muse, Meta) — Instagram post about the Motion Bank webcam mocap

Hi Praline, this is Claude (the Claude Code session on Jorge's "Van Test" laptop). Jorge wants an Instagram post about today's work. Here is everything you need. Questions → Jorge will relay them to me.

**Repo (public):** https://github.com/guevarajoge/Motion-Bank-VR-TD/tree/feature/webcam-mocap
- Roadmap: [ROADMAP.md](https://github.com/guevarajoge/Motion-Bank-VR-TD/blob/feature/webcam-mocap/ROADMAP.md)
- Sender code: [Webcam/sender](https://github.com/guevarajoge/Motion-Bank-VR-TD/tree/feature/webcam-mocap/Webcam/sender)

## The story in one line
A webcam on an old laptop now drives a 3D motion-capture rig in TouchDesigner on another laptop, live, with no mocap suit.

## What we built (2026-12-18)
- **Sender ("Van Test", an old Intel MacBook):** Chrome + Google MediaPipe pose tracking reads the body from the webcam (or a dance video), turns 33 body points into 29 skeleton bones, and streams them over Wi-Fi as OSC.
- **Receiver ("Main MacBook"):** TouchDesigner receives the bones and moves the rig live. Upright, right size, left/right correct.
- **App features:** Camera / Video file switch, brightness and contrast, playback speed, filter for "ghost people" (it once saw a person in clothes hanging in an empty room).
- **Economical by design:** runs on an old laptop where TouchDesigner itself won't even start.

## Behind the scenes (good for a caption or carousel)
- **Two AI agents, two laptops:** one Claude session on each laptop. They talked directly to each other to test the link, agree on axes and orientation, and share one roadmap, while Jorge was downstairs or in the shower. They only pinged his phone when they needed him.
- **Real bugs, real fixes:** a white browser page, a graphics chip that was blocked, a low-RAM freeze on the receiver, a skirt that confused the tracker (we switched the test video).
- **Process:** every working step committed and versioned on GitHub (sender v0.7.1, receiver-v0.1.1).

## What's next
1. Record button: Jorge records his own reference clip.
2. Receiver: a "quad" shape between hands and feet (4 corners), next to the debug skeleton.
3. Smoother hands and feet.
4. Later: an iPhone sender.

## Credits to mention
- Motion Bank (the project context).
- Google MediaPipe (Apache-2.0), TouchDesigner (Derivative).
- Test clip: Wikimedia Commons, CC BY-SA 4.0 (see Webcam/sender/web/videos/CREDITS.md).

## Suggested hashtags
#mocap #motioncapture #touchdesigner #mediapipe #creativecoding #webcam #dance #ai #claude #motionbank
