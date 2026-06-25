---
name: crop
description: Crop images to specified dimensions or regions. Use when the user asks to crop, trim, cut, or extract a region from an image file.
argument-hint: <image_path> [left top right bottom]
allowed-tools: [Read, Bash, Write]
---

# Image Crop

Crop an image to a specified region.

## Arguments

The user invoked this skill with: $ARGUMENTS

## Instructions

1. Parse the arguments:
   - First argument: path to the source image (required)
   - Remaining arguments: crop coordinates as `left top right bottom` in pixels (optional)
   - If no coordinates provided, ask the user for the desired crop region

2. Validate the input image exists and is a supported format (PNG, JPG, JPEG, WEBP, BMP, TIFF)

3. Use Python with Pillow to perform the crop:

```python
from PIL import Image
import sys
import os

img_path = "INPUT_PATH"
img = Image.open(img_path)
w, h = img.size

# Validate crop box is within image bounds
left, top, right, bottom = CROP_BOX
assert 0 <= left < right <= w, f"Invalid horizontal range: {left}-{right}, image width is {w}"
assert 0 <= top < bottom <= h, f"Invalid vertical range: {top}-{bottom}, image height is {h}"

cropped = img.crop((left, top, right, bottom))

name, ext = os.path.splitext(img_path)
out_path = f"{name}_cropped{ext}"
cropped.save(out_path)
print(f"Saved cropped image: {out_path} ({cropped.size[0]}x{cropped.size[1]})")
```

4. Report the output file path, dimensions of the original and cropped image

## Notes

- Always preserve the original file; write to a new `_cropped` suffixed file
- If the user gives percentage-based coordinates, convert them to pixel values first
- Support interactive mode: if no box is given, print image dimensions and ask the user what region they want
