# 东方收藏集·浮生若梦

Default artwork is bundled from the user-supplied local `garb` export
(garb ID `1735549421001`, version `1735559463`). It loads offline and does
not depend on the exporting Android app's absolute file paths or account ID.

- `touhou/ambient_bg.webp`: a small, preblurred texture derived from the header,
  personal cover and navigation artwork. One continuous canvas fills the main
  pages, including their headers and the desktop sidebar. A theme surface tint
  keeps text readable in light and dark mode. Navigation surfaces are translucent.
  Standalone page routes use the same canvas, including their safe area padding.
  Regenerate it with `python tool/generate_garb_background.py` (requires Pillow).
- `touhou/head_bg.png`, `head_tab_bg.png` and `tail_bg.png`: original artwork
  retained as source material; the header and navigation no longer repeat sharp
  image strips over the ambient canvas.
- `touhou/tail_icon_*.png`: original navigation and publish button artwork.
- `touhou/head_myself_squared_bg.png`: still personal page cover.
- `touhou/head_myself_animated.webp`: personal page animation adapted from
  the supplied five-second MP4, at 622 × 538 and 15 fps, looping without audio.
  The still cover is used when the system requests reduced animation. The cover
  fades to transparency so its edges blend into the ambient canvas. Animation
  repaints are isolated from the surrounding profile controls and page background.
- `touhou/loading.webp`: the supplied loading equipment image.

Only the application's existing Home, Dynamics, and Mine destinations are
shown. The other supplied icons are retained as artwork; no new destinations
are added. Existing navigation ordering, unread badges, navigation style,
and explicit theme choices continue to apply. New settings use the garb's
color rather than system wallpaper colors by default.

Original artwork belongs to its respective rights holders.
