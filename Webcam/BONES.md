# Rig bone list and a MediaPipe pose mapping

## The 29 bones the showcase rig expects (as `h:<name>`)
```
0 Hips            8 Head_ENDSITE     16 RightForeArm      24 RightUpLeg
1 Spine           9 LeftShoulder     17 RightHand         25 RightLeg
2 Spine1          10 LeftArm        18 RightHand_ENDSITE  26 RightFoot
3 Spine2          11 LeftForeArm    19 LeftUpLeg          27 RightToeBase
4 Spine3          12 LeftHand       20 LeftLeg            28 RightToeBase_ENDSITE
5 Spine4          13 LeftHand_ENDSITE 21 LeftFoot
6 Neck            14 RightShoulder  22 LeftToeBase
7 Head            15 RightArm       23 LeftToeBase_ENDSITE
```
(Source: `metadata.json` of a recording under `~/Motion Bank/Data/MoCap/`, via `replay_chunks_osc.py`'s `load()`.)

## MediaPipe Pose landmarks (33, indices)
```
0 nose           9 mouth_left     18 right_pinky     27 right_ankle
1 left_eye_inner 10 mouth_right   19 left_index      28 left_heel
2 left_eye       11 left_shoulder 20 right_index     29 right_heel
3 left_eye_outer 12 right_shoulder 21 left_thumb      30 left_foot_index
4 right_eye_inner 13 left_elbow   22 right_thumb      31 right_foot_index
5 right_eye      14 right_elbow   23 left_hip
6 right_eye_outer 15 left_wrist   24 right_hip
7 left_ear       16 right_wrist
8 right_ear      17 left_pinky
```

## Suggested mapping (approximate; tune by eye once running)
| Bone             | From landmark(s)                              |
|------------------|------------------------------------------------|
| Hips             | midpoint(23 left_hip, 24 right_hip)             |
| Spine..Spine4    | interpolate Hips → chest (midpoint 11,12), 5 steps |
| Neck             | midpoint(11, 12), offset up slightly            |
| Head             | 0 (nose), or midpoint(7,8) ears                 |
| LeftShoulder     | 11 left_shoulder                                |
| LeftArm          | 11 → 13 direction                               |
| LeftForeArm      | 13 left_elbow                                   |
| LeftHand         | 15 left_wrist                                   |
| RightShoulder/Arm/ForeArm/Hand | mirror with 12, 14, 16            |
| LeftUpLeg        | 23 left_hip                                     |
| LeftLeg          | 25 left_knee                                    |
| LeftFoot         | 27 left_ankle                                   |
| LeftToeBase      | 31 left_foot_index                              |
| Right leg chain  | mirror with 24, 26, 28, 32                      |
| *_ENDSITE bones  | can be left static or extrapolated from the parent bone's direction |

Pose has no spine/root bones, so Hips and Spine* are derived, not measured directly — expect
to need manual offset/scale tuning once the rig is on screen.

## OSC format (matches replay_chunks_osc.py)
- address: `/h:<BoneName>`
- args: x, y, z as float32
- destination: `<main-laptop-ip>:6161`
- scale: unknown yet for MediaPipe's coordinate space — tune live against the rig (the
  recordings needed `0.001` to go from millimetres to the rig's metres).
