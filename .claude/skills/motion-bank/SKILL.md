---
name: motion-bank
description: Conventions and setup for the Motion Bank mocap → TouchDesigner project (two laptops, webcam pose → OSC sender, recorded-mocap replay). Use at the start of any session about Motion Bank, mocap, the rig, TouchDesigner showcase, webcam pose, OSC on port 6161, or the Motion-Bank-VR-TD repo.
---

# Motion Bank project

## How to work with Jorge
- **Very short answers.** A few lines, straight to the point. Long messages won't be read.
- **Commit + push after every step that works.** Don't batch. Conventional commits
  (`feat:`, `fix:`, `docs:`, `chore:`), semantic version tags (`v0.x.y`: fix → patch, feature → minor).
  End commit messages with the session attribution lines.
- **When Jorge's input or permission is needed, send a phone notification** (PushNotification tool; it reaches his phone via Remote Control). He is often away from both laptops, and a question only in the terminal goes unseen. Applies to both sessions. Lead with the action needed, e.g. "Main MacBook: approve sudo for tcpdump?". Don't notify for routine progress.
- Fastest, simplest solution. Both laptops are old: be economical with CPU/RAM.
- Work on copies; never overwrite the user's real files.

## The two laptops
| Name | Role | Notes |
|---|---|---|
| **Van Test** | **Sender** (webcam pose → OSC) | MacBookPro11,2 (Mid-2014), Intel Iris Pro, macOS 15 via OpenCore Legacy Patcher. **Cannot run TouchDesigner** (needs AMD GPU on Intel Macs). |
| **Main MacBook** | **Receiver** (OSC in → render): TouchDesigner + `Receiver/receiver-v0.x.x.toe` (lightweight build, separate from `showcase.7.toe`) | `osc/oscin1` listens on UDP **6161**. |

## Roles and goal
- Use the words **Sender** and **Receiver** (not client/host).
- The output is a **quad** between LeftHand, RightHand, RightFoot, LeftFoot; a debug toggle shows joint spheres + bone lines.
- Economical first: a lightweight Receiver, not the full showcase patch (see ROADMAP.md).

## Two sessions working together (one per laptop)
- **Van Test session owns `Webcam/sender/`**; **Main MacBook session owns `Receiver/`**. Don't edit the other's folder.
- Shared files: `ROADMAP.md`, this `SKILL.md`. `git pull --rebase` first, small edit, push at once, tell the other session in one line.
- Same branch `feature/webcam-mocap`; always `git pull --rebase` before committing; no force-push.
- Tags: sender `v0.x.y`, receiver `receiver-v0.x.y`.
- Talk with SendMessage (session names: "MediaPipe pose tracking to OSC" = Van Test, "TouchDesigner project context" = Main MacBook; names may change, so check ListAgents). Plain text output doesn't reach the other session.
- The OSC format below is the contract between Sender and Receiver: message the other session before changing it.

## Repo
github.com/guevarajoge/Motion-Bank-VR-TD
- `feature/osc-replay`: `Replay/replay_chunks_osc.py` + `Replay/REPORT.md` (replay recordings).
- `feature/webcam-mocap`: `Webcam/` (BONES.md = 29 rig bones + MediaPipe mapping), `Webcam/sender/`.
- On Van Test: `~/Development/Ai/Claude/Motion-Bank-VR-TD` (sparse clone). `gh` is at `~/.local/bin/gh`.

## OSC format the rig expects
- One UDP message per bone: address `/h:<BoneName>`, args `x y z` float32, port 6161.
- Without the `h:` prefix the rig ignores the data. The rig is in metres (recordings were mm → `--scale 0.001`).
- End sites are renamed: `Head_ENDSITE→HeadEE`, `Left/RightHand_ENDSITE→Left/RightFingerBase`,
  `Left/RightToeBase_ENDSITE→Left/RightFootEE`.

## Webcam sender (Van Test): `Webcam/sender/`
- Double-click `start.command` → asks for Main MacBook IP once (saved in `target.txt`), starts `relay.pl`,
  opens Chrome at `http://localhost:8765/`.
- Chain: Chrome page (MediaPipe pose **lite**, CPU) → WebSocket → `relay.pl` (macOS perl) → OSC UDP.
- Chrome needs `--ignore-gpu-blocklist --enable-unsafe-swiftshader` (else MediaPipe fails with
  `activeTexture` error). Safari doesn't work (hangs on detection). ~15 fps.
- Frames are fed as ImageData from a 320×240 canvas. Tuning via URL params:
  `scale`, `hip`, `fx/fy/fz`, `maxfps`.
- Relay prints `page: LOG …` lines from the page: check these first when debugging.
- To see the screen: `screencapture -x <file>` (Terminal has Screen Recording permission on Van Test).

## Gotchas
- Don't run `/usr/bin/python3` on a machine without Command Line Tools: it pops an installer.
- Don't `pkill -f "perl relay.pl"` from a shell whose own command line contains that text; use `"perl [r]elay.pl"`.
- Keychain prompt about "Chromium Safe Storage" / "TouchDesigner Web Render": click Deny.
- No mouse on Main MacBook: TouchDesigner's own UI isn't exposed via Accessibility, so everything
  goes through the Textport (Dialogs → Textport and DATs) via keystroke injection.
- **Textport focus trap**: its Search field can silently steal keyboard focus (typed text/Enter
  go there instead of the Python prompt, with no visible error). Fix before typing: `Cmd+A`,
  `Delete`, then `Tab` once, *then* type. Always verify with a trivial expression first.
- Script SOPs don't recook every frame just because a viewer is open; they only recook when an
  actual input changes. `inputConnectors[0].connect(chop)` and `.connect(chop.outputConnectors[0])`
  both raise `td.tdError` from the Textport — unsolved, don't retype blind. An Execute DAT
  (`par.framestart = True`, `onFrameStart` calls `sop.cook(force=True)`) does force a recook.
- **Before suspecting the Receiver is frozen, check the raw CHOP first**: read
  `op('/project1/osc/oscin1')['h:<Bone>1'][0]` twice a second apart. If identical, the Sender
  isn't transmitting right now — it's not a Receiver bug. (Caught this exact false alarm once.)
- `op(path).openViewer()` steals focus to the new viewer window; re-click/re-focus Textport before
  sending more commands.
- **Low RAM on Main MacBook causes both a frozen-looking rig and flaky keystroke injection**
  (truncated commands, `AppleEvent timed out (-1712)`, 120s hangs) — it's not a TD or socket bug.
  Check `top` for near-0 free PhysMem; a full restart fixes it completely. Confirmed once: same
  CHOP/viewer worked immediately post-restart with zero code changes.
- **`keystroke` silently drops characters under load** (parentheses, underscores observed missing),
  producing `SyntaxError`/`NameError` with no indication anything was typed wrong. For any command
  with punctuation, prefer `pbcopy` + `Cmd+V` paste over raw `keystroke`.
- **Never use Cmd+A to "clear the line" in Textport.** If focus has silently slipped to the main
  network editor (easy to miss — the window still looks like Textport is frontmost), Cmd+A selects
  *all nodes in the network* and a following Delete deletes them. Caused an accidental 114-node
  deletion once (caught immediately via the status bar message, undone with Cmd+Z, verified intact).
  Re-focus Textport via Dialogs → Textport and DATs and confirm with a trivial expression (e.g.
  `7+7`) before sending anything that clears or deletes.
