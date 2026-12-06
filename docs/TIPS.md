# Tips & troubleshooting (Grok + Linux)

## Prompt additions that fixed real failures

| What went wrong | Line that fixed it |
|---|---|
| Hairless base (01) / neck-down body (11) drawn a few px higher or lower than the base | Pass the base as an extra input (`job_inputs`) and add "keep every body part at the same pixel position and size as base.png". Drift shrinks but never reaches 0 — let `align.py` measure it. |
| Front hair (03) came back with dark brown/black inner streaks | "Inner hair and hair shadows use only darker shades of the same lavender/pink as 00_base. No black, dark brown or grey anywhere in the hair." |
| Front hair (03) came back without the sleeves (arms bare) | "The black puffy sleeves must remain exactly as in 01_base_nohair." State every large garment that must survive. |
| Invented accessories (twin-tail ribbons) | "Do not add anything that is not in the reference." + list what IS there. Run 2 candidates in parallel and keep the better one. |
| Small accessories lost or redesigned on full-body art | Build a zoomed item sheet (`refsheet.py`) and pass it with `job_inputs` — on a **grey** background, never green (the shim keys green out). |
| Canvas size ignored / center-cropped wrongly | Write the size as `1024×1536` or `幅 1536 × 高さ 1024`; the shim reads both. |

General: describe *what moves where* instead of emotions; ask for one image per job; never ask Grok to "fix" a keyed PNG — fix the reference and redraw.

## Keying quality

- Check every part on the green/checker previews partsgen writes to `_check/`.
- Thin single hairs at the silhouette become semi-transparent grey after despill — acceptable for avatars.
- If a whole image stays opaque, Grok used an unusual green; re-key without redrawing:
  `shim/codex --rekey <job>/_grok_raw.png <work>/<name>.png 1024x1536`

## Environment

- **Grok login is shared state.** If another container also uses the same `GROK_HOME`, stop it first (auth lock files).
- **Usage limits:** Grok returns `402 Payment Required ... usage balance exhausted` when the quota is gone; all later jobs fail. Plan ~40–50 generations + retries per character.
- **Files are created as root** inside the container; edit them through `k2d.sh` or fix ownership afterwards.
- **Real-ESRGAN on an Intel iGPU / lavapipe** works but takes ~15–20 min per image. Use `scripts/esrgan_remote` to borrow a real GPU (~8 s).
- **Headless Chrome** has no GPU here; partsgen's shots still work (software GL), just slower.
- **Timeouts:** bash/agent tool calls often time out at 10 min; run `pipeline.py draw` in the background and wait for completion instead of polling.
- The viewer itself needs nothing from this repo: `python3 -m http.server` in the Keshin2D folder is enough for the mouse/auto modes (camera/mic need HTTPS or localhost).
