# Pop Art render test on GitHub Actions (free)

Render the Lemo-Opuscar **Pop Art** demo film — *The Same Banana*, 52 s,
1920×1080, 24 fps — on GitHub's free Linux runner, and measure how long it
takes. This is a **test repo**: it exists to answer one question — is the free
GitHub Actions runner (4 vCPU / 16 GB on a public repo) faster than our local
VM (1.5 shared CPUs) for this render?

## What it renders

- **Picture only, silent.** No voice, no music, no mix. The full demo build
  (`demo/build.sh`) needs the Kokoro voice model and music sample libraries;
  this test deliberately skips all of that — the picture render is the slow,
  CPU-bound part we want to measure.
- The demo itself is the library's own example film, **not** a new film about
  a user's topic. Nothing here is a finished video for a channel.

## Baseline (local, measured 2026-12-08)

- ~1.27 s/frame at t=6 s; the full 52 s demo ≈ **13–20 min with 2 workers**
  on 1.5 shared CPUs.
- Expected on the 4 vCPU runner: ~2× faster, i.e. **~7–10 min** — an
  estimate, to be confirmed by the measured run.

## How to run it

1. Create a **public** GitHub repository (public = free unlimited Actions
   with the 4 vCPU runner; a private repo only gets 2 vCPU and a 2,000
   min/month allowance) and push this folder to it.
2. **First run — smoke test:** Actions tab → *Render Pop Art (test)* →
   Run workflow → tick **smoke** → Run. It renders one still at t=6 s and
   uploads it as an artifact. If that works, the setup is good.
3. **Full run:** Run workflow again with **smoke** unticked (workers: 4,
   fps: 24). It renders all 1,248 frames and uploads `out/pop-art-52s.mp4`
   as an artifact (kept 7 days).
4. Download the artifact from the run's page. The run summary prints the
   measured render time — compare it with the 13–20 min local baseline.

To run the same render locally instead:

```sh
sh scripts/render-local.sh   # needs node >= 20, npm, ffmpeg, headless Chromium
```

## What's in here / what's not

- Included: the minimal render code (`core/render/*.mjs`, `core/lib.js`) and
  the Pop Art demo's picture files (`styles/pop-art/demo/`). The three
  demo fonts (Anton, Archivo Black, Noto Sans CJK SC Black) are **not**
  stored in the repo — they are binary files and the GitHub connector's
  snapshot push only accepts UTF-8 text. `scripts/fetch-fonts.sh`
  downloads them at runtime from their canonical public sources
  (google/fonts, notofonts/noto-cjk) before any render, and fails loudly
  if a download fails, so the render never silently uses fallback fonts.
  See [NOTES.md](NOTES.md) for the full list and the font URLs.
- **Not included, deliberately:** no API keys, no credentials, no voice
  recordings, no user files, no personal data of any kind. Nothing in this
  repo can log in to anything.

## Attribution / licence

- Render code and demo code: **MIT**, © 2026 Lemomo (LemoLab) —
  *Lemo-Opuscar* (https://github.com/lemomo-ai/lemo-opuscar), see
  [LICENSES/MIT.txt](LICENSES/MIT.txt). This repo is a minimal copy of part
  of that library, made for this render test.
- Fonts (Anton, Archivo Black, Noto Sans SC): **SIL Open Font License 1.1**,
  licence texts in `LICENSES/` and in `styles/pop-art/demo/fonts/`.
- The demo film itself (*The Same Banana*) is © Lemomo (LemoLab), CC BY 4.0;
  the rendered MP4 from this test is a copy of that demo, not an original
  film. Films made with the library are the maker's own and need no credit;
  this test renders the library's own demo, so the credit above stays.
