# keshin2d-linux-grok

Run the **[Keshin2D Unlimited](https://github.com/sa2kiryo/Keshin2D-Unlimited) partsgen** pipeline (one character illustration → a rigged, animated 2D streaming avatar) on **Linux**, using **Grok** for image generation instead of the Windows Codex app.

Upstream partsgen is built and verified on Windows with the Codex app's bundled `codex.exe`. This repo adds:

| File | What it does |
|---|---|
| `docker/Dockerfile` | `k2d-rt` image: Node 22, headless Chromium, Python (numpy/OpenCV/Pillow), Vulkan for Real-ESRGAN, Grok CLI, Codex CLI |
| `shim/codex` | A fake `codex` executable. partsgen calls `codex exec -C <job> -i ref.png ... -`; the shim sends the prompt and reference images to **Grok CLI image_edit**, then **chroma-keys** the result to a transparent PNG at the size the prompt asks for |
| `scripts/k2d.sh` | Runs any partsgen command inside the container with the right mounts |
| `docs/TIPS.md` | Prompt additions that fixed real failures, keying, environment gotchas |
| `examples/source_in_sample_style.txt` | Prompt for making a test character in the sample's art style (controlled variable) |
| `scripts/esrgan_remote` | Optional: forward Real-ESRGAN upscaling to a GPU on another machine over SSH (17 min → 8 s per image in our setup), with local fallback |

No changes to the Keshin2D engine or tools are needed — partsgen finds the shim through `CODEX_EXE`.

## Setup

```bash
git clone https://github.com/sa2kiryo/Keshin2D-Unlimited
git clone <this repo> keshin2d-linux-grok && cd keshin2d-linux-grok
docker build -t k2d-rt docker/

export K2D_REPO=$PWD/../Keshin2D-Unlimited K2D_WORK=$HOME/k2d_work GROK_HOME=$HOME/.k2d_grok
mkdir -p "$K2D_WORK" "$GROK_HOME"
scripts/k2d.sh 'grok login --device-code'          # once, confirm in your browser
scripts/k2d.sh 'python3 -m venv --system-site-packages .venv && ./.venv/bin/python -I partsgen/tools/pipeline.py install-upscaler'
scripts/k2d.sh './.venv/bin/python -I partsgen/tools/pipeline.py check'   # all ok
```

Then follow upstream `partsgen/MASTER_PROMPT.md` with your coding agent, replacing `./.venv/Scripts/python.exe` with `./.venv/bin/python` and prefixing commands with `scripts/k2d.sh`.

## How the shim works

1. Parses `-C` (job folder), `-i` (reference images) and the prompt from stdin.
2. Reads the output file name from the prompt (`XX_name.png という名前で保存`) and the canvas size (`1024×1536`, `幅 1536 × 高さ 1024`).
3. Prepends an English header: use image_edit with all references in order, **background must be flat #00FF00**, save to a fixed path.
4. After Grok finishes: center-crop to the requested aspect, resize, and key the green out.
   - Grok often paints a *dull* green (e.g. `66,107,73`) rather than `#00FF00`, so the key range is scaled from the median greenness of the image border.
   - Despill clamps G to max(R, B) so edges don't keep a green fringe. Avoid green in the character design itself.
5. `shim/codex --rekey raw.png out.png 1024x1536` re-keys an image without drawing again.

## What we observed (one full-body character, Dec 2026)

- Stage 0–5 of the pipeline ran end to end: full-body base, base, hairless base, front/back hair, neck-down body, ornaments, eye frame, brows, head, special irises, mouth key sheets, face landmark extraction and 3× upscaling.
- **Grok speed:** 2–12 min per image (independent jobs can run in parallel). Most outputs are 832×1248, upscaled to 1024×1536.
- **Systematic drift:** Grok redraws tend to move the face 3–7 px up and the skirt 2–4 px down versus the reference, even with "pixel-identical position" instructions. partsgen's alignment tools measure and absorb most of it.
- **Content drift:** occasionally adds things (twin-tail ribbons, dark inner hair streaks) or drops things (sleeves). Spell out what must stay ("the black puffy sleeves must remain, identical to 01") and what colors are allowed ("inner hair shading only in darker lavender/pink, no black/brown/grey").
- The hair key visual step barely restyles the hair with Grok; both candidates come out close to the base.
- Usage limits are the real bottleneck: a character needs ~40–50 generations plus retries.

## Not covered / known limits

- Not a full run to stage 7–8 yet (we hit the image-generation quota mid stage 5).
- Codex CLI is installed in the image but its Linux image generation was not verified.
- The Keshin2D engine, its tools and the bundled sample characters are © their authors (MIT for code; sample artwork has separate terms). This repo contains none of them.

## License

MIT
