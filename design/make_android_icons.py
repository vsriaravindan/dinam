#!/usr/bin/env python3
"""Generate Android vector drawables + PNG previews for the Naal mark.

Source of truth: design/logo.svg (1024 geometry). Writes:
  android/app/src/main/res/drawable/ic_launcher_foreground.xml
  android/app/src/main/res/drawable/ic_launcher_monochrome.xml
  android/app/src/main/res/drawable/ic_notification.xml
  android/app/src/main/res/drawable/splash_mark.xml
  android/app/src/main/res/drawable-night/splash_mark.xml
  design/icon-1024.png, design/icon-512.png
Run with the project tools venv (cairosvg):
  /home/ubuntu/tools/dinam-venv/bin/python design/make_android_icons.py
"""
import os
import cairosvg

ROOT = os.path.dirname(os.path.dirname(os.path.abspath(__file__)))
RES = os.path.join(ROOT, "android", "app", "src", "main", "res")
CRESCENT = "M373.0 254.1 A300 300 0 1 0 810.2 552.7 A268 268 0 1 1 373.0 254.1 Z"
SUN = "M610 556 A110 110 0 1 0 390 556 A110 110 0 1 0 610 556 Z"
STAR = "M752 226 C757 252 764 259 788 262 C764 265 757 272 752 298 C747 272 740 265 716 262 C740 259 747 252 752 226 Z"

HEADER = ('<?xml version="1.0" encoding="utf-8"?>\n'
          '<vector xmlns:android="http://schemas.android.com/apk/res/android"\n'
          '    android:width="{w}dp" android:height="{h}dp"\n'
          '    android:viewportWidth="{vw}" android:viewportHeight="{vh}">\n')
FOOTER = '</vector>\n'


def vector(path, width, height, vw, vh, tx, ty, scale, crescent, sun, star):
    body = (f'  <group android:translateX="{tx}" android:translateY="{ty}"\n'
            f'      android:scaleX="{scale}" android:scaleY="{scale}">\n'
            f'    <path android:fillColor="{crescent}" android:pathData="{CRESCENT}" />\n'
            f'    <path android:fillColor="{sun}" android:pathData="{SUN}" />\n'
            f'    <path android:fillColor="{star}" android:pathData="{STAR}" />\n'
            '  </group>\n')
    with open(path, "w") as f:
        f.write(HEADER.format(w=width, h=height, vw=vw, vh=vh) + body + FOOTER)
    print("wrote", os.path.relpath(path, ROOT))


def main():
    # Adaptive foreground: 83% scale in the 108dp viewport, inside the safe zone.
    vector(os.path.join(RES, "drawable/ic_launcher_foreground.xml"), 108, 108, 108, 108,
           11.504, 10.504, 0.083, "#fff7e8c8", "#fff4b24a", "#fff0a63e")
    vector(os.path.join(RES, "drawable/ic_launcher_monochrome.xml"), 108, 108, 108, 108,
           11.504, 10.504, 0.083, "#ff000000", "#ff000000", "#ff000000")
    vector(os.path.join(RES, "drawable/ic_notification.xml"), 24, 24, 24, 24,
           2.556, 2.334, 0.018444, "#ffffffff", "#ffffffff", "#ffffffff")
    for d in ("drawable", "drawable-night"):
        vector(os.path.join(RES, d, "splash_mark.xml"), 108, 108, 108, 108,
               11.504, 10.504, 0.083, "#fff7e8c8", "#fff4b24a", "#fff0a63e")
    svg = os.path.join(ROOT, "design", "logo.svg")
    cairosvg.svg2png(url=svg, write_to=os.path.join(ROOT, "design", "icon-1024.png"), output_width=1024, output_height=1024)
    cairosvg.svg2png(url=svg, write_to=os.path.join(ROOT, "design", "icon-512.png"), output_width=512, output_height=512)
    print("rendered icon-1024.png, icon-512.png")


if __name__ == "__main__":
    main()
