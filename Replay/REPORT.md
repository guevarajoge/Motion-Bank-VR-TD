# Motion Bank mocap → TouchDesigner: how to replay a recording

## Goal
Replay old Captury/BVH recordings into `showcase.7.toe` without Captury or Unity.

## How it works
- The original chain was Captury → Unity → OSC → TouchDesigner.
- `replay_chunks_osc.py` replaces Captury and Unity. It reads a recording folder (`metadata.json` + `chunk-*`) and sends one OSC message per joint over UDP to port 6161.
- Each message looks like `/h:Hips x y z`.
- TouchDesigner's `osc/oscin1` listens on 6161 and the rig reads it.

## The two things that made it work
1. **Prefix `h:`**: the .toe selects channels named `h:<Bone>`. Without the prefix the data arrives, but the rig ignores it and stays static.
2. **Scale `0.001`**: the recordings are in millimetres (hips about 900). The rig is built in metres. Raw values put the rig far off-screen, so it looked empty.

## What I changed
- **The rig / .toe: nothing.** The fix was only in the data sent to it.
- **Script:** `replay_chunks_osc.py`, with these options:
  - `--prefix h:` (default)
  - `--scale` (multiplies every value)
  - `--loop`
  - `--speed`
  - It also renames the BVH end sites: `Head_ENDSITE` → `HeadEE`, `LeftHand_ENDSITE` → `LeftFingerBase`, and so on.
- `--scale` currently defaults to 1.0, so you must pass `0.001` yourself.

## How to run it again
1. Open `Motion-Bank-VR-TD/Showcase/showcase.7.toe` in TouchDesigner and let the timeline play.
2. In Terminal:
   ```
   cd ~/Development/Ai/Claude-CLI/motionbank-mocap-td-test-01
   python3 replay_chunks_osc.py "$HOME/Motion Bank/Data/MoCap/test" --prefix "h:" --scale 0.001 --loop
   ```
3. Swap `test` for any other recording folder, for example `Jorge/week1/jorge3`.
4. Stop it with Ctrl+C.

## If the rig doesn't show
- **Rig static:** the prefix is wrong. Check the channel names in `osc/oscin1`.
- **Rig missing or huge:** the scale is wrong. Try 0.001, then 1.0.
- **Nothing at all:** check that TouchDesigner is running and listening on port 6161.

## Letting Claude see the screen
- Turn on Terminal in System Settings → Privacy & Security → Screen & System Audio Recording.
- To let Claude press keys, turn on Terminal under Accessibility as well.
- Quit and reopen Terminal.
- Resume the saved chat with `claude --continue` from `~/Development/Ai/Claude-CLI`.
