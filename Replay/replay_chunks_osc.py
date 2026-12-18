#!/usr/bin/env python3
"""Replay a Motion Bank chunk recording as OSC, mimicking the Unity SendPositionOnUpdate.cs
sender: one message per joint, address "/<BoneName>", args x y z (float32), UDP port 6161.

Usage: replay_chunks_osc.py <recording_dir> [--host 127.0.0.1] [--port 6161]
                            [--scale 1.0] [--loop] [--speed 1.0]
Stdlib only.
"""
import argparse, ast, json, os, socket, struct, time


# BVH/Captury bone name -> OSC address name the showcase .toe expects
RENAME = {"Head_ENDSITE": "HeadEE", "LeftHand_ENDSITE": "LeftFingerBase",
          "RightHand_ENDSITE": "RightFingerBase", "LeftToeBase_ENDSITE": "LeftFootEE",
          "RightToeBase_ENDSITE": "RightFootEE"}


def pad(b):
    return b + b"\0" * (4 - len(b) % 4)


def osc(addr, *vals):
    return pad(addr.encode()) + pad(b"," + b"f" * len(vals)) + struct.pack(">%df" % len(vals), *vals)


def load(d):
    meta = json.load(open(os.path.join(d, "metadata.json")))
    bones = meta["boneNames"]
    if isinstance(bones, str):
        bones = ast.literal_eval(bones)
    bones = bones[0]
    size, n = meta["stateSize"], meta["frameCount"]
    frames = []
    for f in sorted(x for x in os.listdir(d) if x.startswith("chunk-")):
        b = open(os.path.join(d, f), "rb").read()
        k = len(b) // 4 // size
        v = struct.unpack("<%df" % (k * size), b[: k * size * 4])
        frames += [v[i * size : (i + 1) * size] for i in range(k)]
    return meta, bones, frames[:n]


def main():
    a = argparse.ArgumentParser()
    a.add_argument("dir")
    a.add_argument("--host", default="127.0.0.1")
    a.add_argument("--port", type=int, default=6161)
    a.add_argument("--scale", type=float, default=1.0)  # showcase.toe expects millimetres (+-2000 range)
    a.add_argument("--speed", type=float, default=1.0)
    a.add_argument("--prefix", default="h:")  # showcase.toe selects channels named h:<Bone>
    a.add_argument("--loop", action="store_true")
    a = a.parse_args()
    meta, bones, frames = load(os.path.expanduser(a.dir))
    fps = meta["fps"]
    print(f"{len(frames)} frames @ {fps}fps, {len(bones)} joints -> {a.host}:{a.port}")
    s = socket.socket(socket.AF_INET, socket.SOCK_DGRAM)
    while True:
        t0 = time.time()
        for i, fr in enumerate(frames):
            for j, name in enumerate(bones):
                x, y, z = (c * a.scale for c in fr[3 * j : 3 * j + 3])
                s.sendto(osc("/" + a.prefix + RENAME.get(name, name), x, y, z), (a.host, a.port))
            wait = t0 + (i + 1) / (fps * a.speed) - time.time()
            if wait > 0:
                time.sleep(wait)
        if not a.loop:
            break


if __name__ == "__main__":
    main()
