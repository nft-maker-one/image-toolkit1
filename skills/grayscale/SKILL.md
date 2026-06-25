---
name: grayscale
description: Convert images to grayscale (black and white). Use when the user asks to make an image grayscale, black and white, monochrome, or desaturate an image.
argument-hint: <image_path> [--mode <L|1|dither>]
allowed-tools: [Read, Bash, Write]
---

# Image Grayscale

Convert an image to grayscale or pure black-and-white.

## Arguments

The user invoked this skill with: $ARGUMENTS

## Instructions

1. Parse the arguments:
   - First argument: path to the source image (required)
   - `--mode`: conversion mode (optional, default: `L`)
     - `L` — standard 8-bit grayscale (256 shades)
     - `1` — pure 1-bit black and white (threshold at 128)
     - `dither` — 1-bit with Floyd-Steinberg dithering for a halftone effect

2. Validate the input image exists and is a supported format (PNG, JPG, JPEG, WEBP, BMP, TIFF)

3. Use Python with Pillow to perform the conversion:

```python
from PIL import Image
import os

img_path = "INPUT_PATH"
mode = "MODE"

img = Image.open(img_path)

if mode == "L":
    result = img.convert("L")
elif mode == "1":
    result = img.convert("L").point(lambda x: 255 if x > 128 else 0, mode="1")
elif mode == "dither":
    result = img.convert("1")  # Pillow applies Floyd-Steinberg dithering by default
else:
    result = img.convert("L")

name, ext = os.path.splitext(img_path)
out_path = f"{name}_grayscale{ext}"

if ext.lower() in (".jpg", ".jpeg") and result.mode == "1":
    result = result.convert("L")

result.save(out_path)
print(f"Saved grayscale image: {out_path} (mode={result.mode}, size={result.size[0]}x{result.size[1]})")
```

4. Report the output file path, conversion mode used, and dimensions

## Notes

- Always preserve the original file; write to a new `_grayscale` suffixed file
- JPEG does not support 1-bit mode; auto-convert to `L` if the target format is JPEG
- For RGBA images, flatten alpha to white background before converting
