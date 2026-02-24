# Denoise Video

Remove background noise from your videos using AI — while keeping your voice crystal clear.

### Features

- **Works on any video format** — MOV, MP4, AVI, MKV, WebM, and anything else ffmpeg can read
- **Batch processing** — drag in multiple files and they all get cleaned in one go
- **AI-powered** — uses [DeepFilterNet3](https://github.com/Rikorose/DeepFilterNet), a neural network trained to separate speech from noise
- **Handles all kinds of noise** — fan hum, AC buzz, hiss, room echo, street noise
- **Video stays untouched** — only the audio is cleaned; video quality is never re-encoded
- **Fast** — processes ~50x faster than real-time (a 1-minute video takes ~1–2 seconds of AI time)
- **Keeps originals safe** — cleaned files go into a separate `cleaned/` folder, originals are never modified
- **One-click install** — single command sets up everything on your Mac
- **Completely free and offline** — runs locally on your Mac, no uploads, no accounts, no subscriptions

---

## Setup (one time only)

### What you need

- A Mac (Apple Silicon or Intel)
- An internet connection (for the first-time install)

### Install everything in one go

1. **Open Terminal**
   - Press `Cmd + Space`, type **Terminal**, press Enter

2. **Copy-paste this entire block** into Terminal and press Enter:

   ```
   cd ~/Downloads && curl -fsSL https://raw.githubusercontent.com/AiCuity/denoise-video/main/setup.sh -o setup.sh && curl -fsSL https://raw.githubusercontent.com/AiCuity/denoise-video/main/denoise-video -o denoise-video && bash setup.sh
   ```

   > It may ask for your Mac password — that's normal. Just type it (you won't see characters appear) and press Enter.

   The installer handles everything: Homebrew, ffmpeg, Python, and the AI model.

3. **Restart Terminal** when it's done (close the window, open a new one).

That's it — you're ready to go.

---

## How to use it

1. **Open Terminal**

2. **Type `denoise-video` followed by a space**, then **drag your video file** from Finder into the Terminal window. It will paste the file path for you. Press Enter.

   It looks something like this:
   ```
   denoise-video /Users/you/Downloads/recording.MOV
   ```

3. **Wait** — it takes about 10–30 seconds per minute of video.

4. **Find your cleaned video** in a `cleaned/` folder right next to the original file.

### Multiple files at once

Drag multiple files after `denoise-video`:

```
denoise-video /Users/you/Downloads/clip1.MOV /Users/you/Downloads/clip2.MOV
```

Or use a wildcard for files that share a name pattern:

```
denoise-video ~/Downloads/IMG_93*.MOV
```

---

## What it actually does

1. Pulls the audio out of your video
2. Runs it through [DeepFilterNet3](https://github.com/Rikorose/DeepFilterNet) — an AI trained to separate speech from noise
3. Puts the cleaned audio back onto the original video

Your video quality stays exactly the same — only the audio is touched.

---

## Troubleshooting

| Problem | Fix |
|---------|-----|
| `denoise-video: command not found` | Restart Terminal. If still broken, run the install command above again. |
| `Error: ffmpeg not found` | Run `brew install ffmpeg` in Terminal. |
| `Error: deepFilter not found` | Run the install command from the Setup section again. |
| Install asks for password | That's your Mac login password. Type it and press Enter (nothing will appear as you type — that's normal). |
| Video looks/sounds the same | Make sure you're opening the file from the `cleaned/` folder, not the original. |

---

## Advanced

<details>
<summary>Click to expand — manual install, ffmpeg-only denoising, managing DeepFilterNet</summary>

### Manual install (if you prefer doing it yourself)

```bash
brew install ffmpeg

brew install uv

uv tool install deepfilternet --python 3.11 \
  --with "torch==2.1.2" \
  --with "torchaudio==2.1.2" \
  --with soundfile
```

Then copy the `denoise-video` script to somewhere on your PATH (e.g. `~/.local/bin/`).

### Lighter denoising with ffmpeg only (no AI)

```bash
# FFT-based — decent for mild noise
ffmpeg -i input.mp4 -c:v copy -af afftdn -c:a aac -b:a 192k output.mp4

# Non-local means — good for steady hum
ffmpeg -i input.mp4 -c:v copy -af anlmdn -c:a aac -b:a 192k output.mp4
```

### Manage DeepFilterNet

```bash
uv tool upgrade deepfilternet   # update
uv tool uninstall deepfilternet  # remove
uv tool list                     # see installed tools
```

### Extract / replace audio manually

```bash
ffmpeg -i video.MOV -vn -acodec pcm_s16le audio.wav
ffmpeg -i video.MOV -i new_audio.wav -c:v copy -map 0:v:0 -map 1:a:0 -shortest output.MOV
```

</details>

---

## Alternatives

| Tool | Quality | Notes |
|------|---------|-------|
| **DeepFilterNet3** (this tool) | Excellent | Best for speech + fan noise |
| [Krisp](https://krisp.ai) | Excellent | Paid app, not command-line |
| [Adobe Podcast](https://podcast.adobe.com) | Excellent | Web-based, requires upload |
| ffmpeg `afftdn` | OK | Built-in but limited |
