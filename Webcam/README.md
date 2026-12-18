# Webcam mocap (work in progress)

Goal: drive the rig from a webcam instead of recorded mocap, using pose tracking only.

## The plugin is NOT stored in this repo
It uses [torinmb/mediapipe-touchdesigner](https://github.com/torinmb/mediapipe-touchdesigner) (MediaPipe.tox is ~180 MB, above GitHub's 100 MB file limit, and it is third-party code).

### Set it up locally
1. Download **release.zip** from the project's Releases page (not the "Source code" zip).
2. Unzip it into `Webcam/plugin/` so you get `Webcam/plugin/toxes/MediaPipe.tox` and `Webcam/plugin/MediaPipe TouchDesigner.toe`.
3. `Webcam/plugin/` is in `.gitignore`, so it is never committed.

Copy used during development: SHA-256 of `MediaPipe.tox` = `445d295a4c6ce1d0470c5de609136aaabc4e187a1921ed83fadb5a9f04f15c33` (file dated 2025-06-15).

## Running it on an old Mac
- Only turn **Pose tracking** on in the MediaPipe component. Every active tracker runs continuously.
- Quit the showcase project first. Two TouchDesigner windows at once is too heavy.
- When macOS asks for the Keychain password for "TouchDesigner Web Render", click **Deny**.

## Large files in this project
- Don't commit files over ~50 MB (GitHub rejects > 100 MB). Keep them local and document where to get them.
- If you must version big binaries later, use Git LFS (not installed here yet).
