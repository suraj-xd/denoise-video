# Denoise Video

Remove background noise from your videos using AI — while keeping your voice crystal clear.

### Features

- **Works on any video format** — MOV, MP4, AVI, MKV, WebM, and anything else ffmpeg can read
- **Batch processing** — drop in multiple files and they all get cleaned in one go
- **AI-powered** — uses [DeepFilterNet3](https://github.com/Rikorose/DeepFilterNet), a neural network trained to separate speech from noise
- **Handles all kinds of noise** — fan hum, AC buzz, hiss, room echo, street noise
- **Video stays untouched** — only the audio is cleaned; video quality is never re-encoded
- **Fast** — processes ~50x faster than real-time (a 1-minute video takes ~1–2 seconds of AI time)
- **Keeps originals safe** — cleaned files go into a separate `cleaned/` folder, originals are never modified
- **Cross-platform** — works on macOS, Windows, and Linux
- **One-command install** — single command sets up everything on your machine
- **Completely free and offline** — runs locally, no uploads, no accounts, no subscriptions

---

## Setup (one time only)

Pick your operating system:

### macOS

1. **Open Terminal** — press `Cmd + Space`, type **Terminal**, press Enter

2. **Copy-paste this** and press Enter:

   ```
   cd ~/Downloads && curl -fsSL https://raw.githubusercontent.com/suraj-xd/denoise-video/main/setup.sh -o setup.sh && curl -fsSL https://raw.githubusercontent.com/suraj-xd/denoise-video/main/denoise-video -o denoise-video && bash setup.sh
   ```

3. **Restart Terminal** when done.

> It may ask for your Mac password — that's normal. Type it (nothing will appear) and press Enter.

### Windows

1. **Open PowerShell** — press `Win + X`, click **Terminal** or **PowerShell**

2. **Copy-paste this** and press Enter:

   ```powershell
   cd $HOME\Downloads; Invoke-WebRequest -Uri "https://raw.githubusercontent.com/suraj-xd/denoise-video/main/setup.bat" -OutFile "setup.bat"; Invoke-WebRequest -Uri "https://raw.githubusercontent.com/suraj-xd/denoise-video/main/denoise-video.bat" -OutFile "denoise-video.bat"; Invoke-WebRequest -Uri "https://raw.githubusercontent.com/suraj-xd/denoise-video/main/denoise-video" -OutFile "denoise-video"; .\setup.bat
   ```

3. **Close and reopen** your terminal when done.

### Linux (Ubuntu / Debian / Fedora / Arch)

1. **Open a terminal**

2. **Copy-paste this** and press Enter:

   ```bash
   cd ~/Downloads && curl -fsSL https://raw.githubusercontent.com/suraj-xd/denoise-video/main/setup.sh -o setup.sh && curl -fsSL https://raw.githubusercontent.com/suraj-xd/denoise-video/main/denoise-video -o denoise-video && bash setup.sh
   ```

3. **Restart your terminal** when done.

> It may ask for your sudo password — that's normal.

---

## How to use it

1. **Open a terminal** (Terminal on Mac, PowerShell on Windows, any terminal on Linux)

2. **Type `denoise-video` followed by a space**, then **drag your video file** from your file manager into the terminal window — it pastes the path for you. Press Enter.

   ```
   denoise-video /path/to/your/recording.MOV
   ```

   On Windows it looks like:
   ```
   denoise-video C:\Users\you\Downloads\recording.mp4
   ```

3. **Wait** — it takes about 10–30 seconds per minute of video.

4. **Find your cleaned video** in a `cleaned/` folder right next to the original file.

### Multiple files at once

Drag multiple files after `denoise-video`:

```
denoise-video clip1.MOV clip2.mp4 clip3.avi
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
| `denoise-video: command not found` | Close and reopen your terminal. If still broken, run the install command again. |
| `Error: ffmpeg not found` | **Mac:** `brew install ffmpeg` · **Linux:** `sudo apt install ffmpeg` · **Windows:** `winget install Gyan.FFmpeg` |
| `Error: deepFilter not found` | Run the install command from the Setup section again. |
| Install asks for password | That's your system password. Type it and press Enter (nothing appears as you type — that's normal). |
| Video looks/sounds the same | Make sure you're opening the file from the `cleaned/` folder, not the original. |

---

## Advanced

<details>
<summary>Click to expand — manual install, ffmpeg-only denoising, managing DeepFilterNet</summary>

### Manual install

**macOS:**
```bash
brew install ffmpeg uv
```

**Linux (Ubuntu/Debian):**
```bash
sudo apt install ffmpeg
curl -LsSf https://astral.sh/uv/install.sh | sh
```

**Windows:**
```powershell
winget install Gyan.FFmpeg
powershell -ExecutionPolicy ByPass -c "irm https://astral.sh/uv/install.ps1 | iex"
```

**Then on all platforms:**
```bash
uv tool install deepfilternet --python 3.11 \
  --with "torch==2.1.2" \
  --with "torchaudio==2.1.2" \
  --with soundfile
```

Copy the `denoise-video` script (or `denoise-video.bat` on Windows) to somewhere on your PATH.

### Lighter denoising with ffmpeg only (no AI)

```bash
ffmpeg -i input.mp4 -c:v copy -af afftdn -c:a aac -b:a 192k output.mp4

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
