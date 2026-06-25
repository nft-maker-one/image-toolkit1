---
name: rotate
description: Rotate images by a specified angle. Use when the user asks to rotate, turn, flip, or change the orientation of an image file.
argument-hint: <image_path> <angle> [--expand] [--fill <color>]
allowed-tools: [Read, Bash, Write]
---

# Image Rotate

Rotate an image by a given angle.

## Arguments

The user invoked this skill with: $ARGUMENTS

## Instructions

1. Parse the arguments:
   - First argument: path to the source image (required)
   - Second argument: rotation angle in degrees, counter-clockwise (required)
   - `--expand`: if present, expand the output canvas to fit the entire rotated image (default: no expansion, image is clipped)
   - `--fill <color>`: background fill color for exposed regions (default: white for RGB, transparent for RGBA)

2. Validate the input image exists and is a supported format (PNG, JPG, JPEG, WEBP, BMP, TIFF)

3. Handle common shortcuts:
   - "left" or "ccw" → 90 degrees
   - "right" or "cw" → -90 degrees (or 270)
   - "flip" or "180" → 180 degrees

4. Use Python with Pillow to perform the rotation:

```python
from PIL import Image
import os

img_path = "INPUT_PATH"
angle = ANGLE
expand = EXPAND_FLAG

img = Image.open(img_path)

if img.mode == "RGBA":
    fill_color = (255, 255, 255, 0)
else:
    fill_color = FILL_COLOR or (255, 255, 255)

rotated = img.rotate(angle, expand=expand, fillcolor=fill_color, resample=Image.BICUBIC)

name, ext = os.path.splitext(img_path)
out_path = f"{name}_rotated{ext}"
rotated.save(out_path)
print(f"Saved rotated image: {out_path} ({rotated.size[0]}x{rotated.size[1]})")
```

5. Report the output file path and final dimensions

## Notes

- Always preserve the original file; write to a new `_rotated` suffixed file
- Use BICUBIC resampling for quality
- For 90/180/270 degree rotations, `Image.transpose()` is faster and lossless — prefer it when the angle is exact
