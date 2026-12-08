# Notes — GitHub Actions Pop Art render test

Prepared 2026-12-08. Nothing has been pushed anywhere yet; this folder is a
ready-to-push bundle. GitHub is not connected yet — the push happens once the
user connects GitHub via OAuth.

## Exactly what is included

```
.github/workflows/render.yml   the Actions workflow (manual trigger)
package.json / package-lock.json
core/lib.js                     seeded-random / easing helpers (imported by main.js)
core/render/
  browser.mjs  page.mjs  serve.mjs  slot.mjs  video.mjs  still.mjs
styles/pop-art/demo/
  index.html  main.js  banana.js  engine/pop.js  timeline.json  CREDITS
  fonts/  (OFL licence texts only — the TTF/OTF files themselves are NOT
    in the repo; scripts/fetch-fonts.sh downloads them at runtime, see
    "Fonts are fetched at runtime" below)
LICENSES/MIT.txt  (+ the three font OFL texts)
scripts/render-local.sh         same render command, for a local run
README.md  NOTES.md (this file)  .gitignore
```

Total size: ~470 KB (see `du -sh` in the report). The `out/` video is NOT
in the repo — it is produced by the workflow and uploaded as an artifact.

## Fonts are fetched at runtime (updated 2026-12-08)

The three demo fonts are binary TTF/OTF files, and the GitHub connector's
snapshot push rejects non-UTF-8 content for the whole snapshot — so the
fonts were removed from the bundle and are downloaded at runtime by
`scripts/fetch-fonts.sh`, which the workflow runs right after checkout
(and `scripts/render-local.sh` runs before a local render). The script is
idempotent (skips fonts already on disk) and fails loudly — exit 1 with a
clear error — if any download fails, is too small, or is not a real
TrueType/OpenType file, so a render never silently runs with fallback
fonts.

| Font | Download URL (verified 200, 2026-12-08) | Size |
|---|---|---|
| Anton Regular | https://raw.githubusercontent.com/google/fonts/main/ofl/anton/Anton-Regular.ttf | ~171 KB |
| Archivo Black Regular | https://raw.githubusercontent.com/google/fonts/main/ofl/archivoblack/ArchivoBlack-Regular.ttf | ~91 KB |
| Noto Sans CJK SC Black | https://raw.githubusercontent.com/notofonts/noto-cjk/main/Sans/OTF/SimplifiedChinese/NotoSansCJKsc-Black.otf | ~17.8 MB |

Notes on the Noto font: the file the demo used to ship with was a custom
**subset** of Noto Sans SC Black (~28 KB, only the glyphs the demo uses).
The runtime download is the **full static Black OTF** from the notofonts
Noto CJK repo — same Black weight, same family, wider glyph coverage
(superset of the subset), so the Chinese lines render at the same weight
and the smoke still should look the same. The alternative (the variable
font `NotoSansSC[wght].ttf` from google/fonts) was rejected because the
demo's canvas code requests the font without a weight, which would have
rendered at Regular weight instead of Black. The OFL licence texts for
all three fonts stay in the repo (they are plain text).

## Deliberately NOT included

- No secrets of any kind: no API keys, no tokens, no credentials, no
  `.env`, no private keys.
- No voice files, no music/sample libraries, no Kokoro model — the test is
  picture-only, so none of that is needed. (That is also why the full
  `demo/build.sh` is NOT in the repo: it would need the voice + music tiers.)
- No user files, no personal data, no uploads from `~/workspace/user/`.
- No `node_modules/` (installed by the workflow with `npm ci`).
- Not the whole `~/lemo-opuscar` library — only the 6 render files + 1
  helper + the Pop Art demo's picture files that `video.mjs` actually needs.
  `mix.py`, `timeline.py`, `tools/`, `voice/`, `stills/`, `FACTS.md`,
  `DEMO.md`, `STYLE.md` and `events.json` were left out on purpose.
- The demo's end card carries a "LemoLab × Claude Opus 5.5" sign-off (it is
  the library's own demo); per the library's own rules, a user's own film
  carries no LemoLab credit — this test renders the demo itself, so the
  card stays as-is and the README credits it.

## Render facts (so the measurement is honest)

- Size is **1920×1080 landscape, 24 fps, 52.0 s = 1,248 frames** — the demo
  hard-codes a 1920×1080 canvas (`main.js`: `W = 1920, H = 1080`). It is
  NOT a 1080×1920 portrait Short; the point of the test is CPU speed on the
  same frames as the local baseline, not a deliverable video.
- Local baseline (2026-12-08): ~1.27 s/frame, full 52 s ≈ 13–20 min with
  2 workers on 1.5 shared CPUs. Expected on the runner: ~2× (7–10 min).
  That is an estimate — the workflow prints the real time into the run
  summary, and that number is the result.
- GitHub limits that apply: 6 h max per job (we expect ~10 min), 500 MB
  artifact storage (one MP4 ≈ 15–40 MB at this size/quality is fine;
  artifact retention is set to 7 days), 20 concurrent jobs.
- The runner is a virtualised CPU; Chrome will run on software rendering
  (SwiftShader) there, same as locally. Pop Art is 2D Canvas drawing, so
  that is fine — the win comes from 4 vCPUs / parallel workers, not a GPU.
  (The render code warns about software GL but does not fail on it.)

## Exact steps after the push

1. Connect GitHub (OAuth, in the main chat) and create a **public**
   repository. Public is required: a private repo gets only a 2 vCPU
   runner and a 2,000-minute monthly allowance. (Repo
   `Hurichii/pop-art-render-test` was created by the user on 2026-12-08.)
2. Push this folder as the repo root via the GitHub connector's snapshot
   push (the connector only accepts UTF-8 text files — that is why the
   fonts are fetched at runtime instead of committed). Do NOT push
   `node_modules/` or `out/` — `.gitignore` already excludes them, and
   the downloaded fonts in `styles/pop-art/demo/fonts/` are also
   git-ignored (see `.gitignore`) so a local fetch never leaks into a
   later push.
3. In GitHub: Actions tab → *Render Pop Art (test)* → Run workflow →
   tick **smoke** → Run. Check the smoke still artifact appears.
4. Run again with **smoke** unticked (workers 4, fps 24) for the full 52 s.
5. Read the measured time from the run summary, download the
   `pop-art-52s` artifact, and compare with the 13–20 min local baseline.
6. If the measured time is ~2× faster, the runner is worth using for
   Pop Art / Halftone renders; if it is the same or slower, drop the idea —
   the local VM is already the better option for these 2D styles.

## If the workflow fails

- `npm ci` fails: the lockfile may be out of sync — delete
  `package-lock.json` and change the workflow step to `npm install`.
- `scripts/fetch-fonts.sh` fails: a font URL may have moved — the step
  prints which font and URL failed. Check the URLs in NOTES.md; the
  google/fonts paths are `ofl/anton/Anton-Regular.ttf` and
  `ofl/archivoblack/ArchivoBlack-Regular.ttf`, Noto CJK Black is in
  `notofonts/noto-cjk` under `Sans/OTF/SimplifiedChinese/`. Do NOT commit
  the downloaded fonts as a workaround — the connector push will reject
  the snapshot.
- `playwright-core install chromium-headless-shell` fails: the install
  command varies by playwright version; try
  `npx playwright install chromium-headless-shell` (full Playwright
  package) or pin `playwright-core` to the version in the lockfile.
- `ffmpeg` missing: the workflow already falls back to
  `sudo apt-get install -y ffmpeg`.
- Blank/black frames: check the run log for a WebGL-context-lost message;
  Pop Art is 2D Canvas, so this is unlikely — report the log instead of
  re-running blindly.
