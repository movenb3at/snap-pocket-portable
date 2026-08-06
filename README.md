> P.S. Before using this repository, update `checkpoints.json` and `templates/index.html` to match the Stable Diffusion models installed in the portable bundle. Model names, paths, and visible style options must agree.
>
---

# SnapPocket Portable — A Portable AI Photobooth System

---

> A snap, straight into your pocket.
> 
> SnapPocket — Capture. Transform. Save.
> 

SnapPocket is a style photobooth system that **automatically processes** camera shooting → AI style transformation → QR download via a web-based platform.

- AI style transformation based on Stable Diffusion
- Optional branded photo frames with ten color presets and a live preview
- Instant attachment downloads through QR codes
- Password-protected monitoring of shooting records on the admin page
- Automated startup for Redis, Celery, Flask, and a Cloudflare Quick Tunnel
- Optimized for festivals, events, weddings, brand promotions, and more

---

## Features

| Feature | Description |
| --- | --- |
| Camera Shooting Web Page | Browser-based capture with stale-upload protection after a retake |
| AI Image Style Transformation | Stable Diffusion + img2img |
| Photo Framing | Optional `SNAP POCKET` frame with five solid and five two-tone color presets |
| QR Download | QR codes point directly to an attachment response optimized for mobile downloads |
| Admin System | Server-side session authentication, taller 4:3 previews, and a full-image viewer for original and transformed photos |
| LAN & Public Access | Supports same-network access and an automatically managed Cloudflare Quick Tunnel |
| Folder Monitoring | Real-time reflection of image generation (watchdog) |
| Portable Job Processing | Starts bundled Redis and a solo Celery worker that queues independent client tasks and processes GPU work sequentially |
| Explicit Failure Handling | Reports upload, queue, Stable Diffusion, and finalization failures instead of silently returning the original photo |

---

## System Architecture

```text
[Camera Clients] → [Flask API] → [Celery Queue / Bundled Redis] → [Stable Diffusion API]
       │                  │                       │                       │
[Retake-safe Upload]  [Status Polling] ← [Task State] ← [Generated Preview]
       │                  │
       └────────────→ [Finalize PNG + QR] → [Download Page]
                              │
                   [Protected Admin Dashboard]
```

## Tech Stack

| Area | Technology |
| --- | --- |
| Backend | Python, Flask, Watchdog |
| AI Engine | Stable Diffusion (API: Automatic1111 img2img) |
| Job Processing | Bundled Redis server and Celery worker |
| QR | qrcode(Python) |
| UI | HTML / CSS / JavaScript |
| Image Processing | Pillow (PIL), local DenkiChip font with Arial fallback for watermarks |
| Deployment | Cloudflared (public QR), Local LAN access |

---

## Project Structure

> Keep the directory names and relative locations exactly as shown below because `run.bat` resolves the bundled executables from these paths.
```text
python/
   │ ...                  # (omitted below)
   └─ python.exe          # Python 3.10.6 file, make sure NOT to check ADD to PATH settings while installing
git/
   │ ...                  # (omitted below)
   └─ git-bash.exe        # Portable Git launcher
stable-diffusion-webui/   # Stable diffusion webui folder
   │ ...                  # (omitted below)
   └─ webui-user.bat      # --api --xformers required.
redis/         
   │ ...                  # (omitted below)
   └─ redis-server.exe    # Redis (no memurai required)
cloudflared/              # Cloudflared 
   └─ cloudflared.exe     # Cloudflared executable file
main/
   ├─ app.py              # Flask backend server and frame composition
   ├─ checkpoints.json    # Style configuration
   ├─ fonts/              # Pillow watermark font and its OFL license
   ├─ templates/
   │   ├─ index.html      # Main UI
   │   ├─ download.html   # Download page UI
   │   └─ admin.html      # Admin UI
   ├─ static/
   │   ├─ fonts/          # Browser UI font and its OFL license
   │   ├─ preview/        # Temporary AI result images
   │   └─ qr/             # Generated QR codes
   ├─ public/             # Final user-accessible images
   ├─ temp/               # Raw image storage
   ├─ run.bat             # Automated service startup
   ├─ start_tunnel.ps1    # Quick Tunnel URL discovery and cleanup
   ├─ requirements.txt    # Python library requirements
   └─ tunnel_url.txt      # Runtime-only Cloudflare Quick Tunnel URL

```

---

## Installation & Setup

### 1. Prerequisite Downloads and Running Stable Diffusion WebUI
[Download Python 3.10.6 here.](https://www.python.org/downloads/release/python-3106/)

[Download GIT-Portable edition here.](https://git-scm.com/install/windows)

[Download `cloudflared-windows-amd64.exe` here, rename it to `cloudflared.exe`, and place it in the `cloudflared` directory shown above.](https://github.com/cloudflare/cloudflared/releases/latest)

[Download redis-x.x.x-windows-x64-msys2.zip here.](https://github.com/redis-windows/redis-windows/releases/latest)

[Download A1111 here and continue with the steps below.](https://github.com/AUTOMATIC1111/stable-diffusion-webui)

[Download the Controlnet model here and place it in the corresponding stable diffusion folder.](https://huggingface.co/lllyasviel/sd-controlnet-canny/blob/main/diffusion_pytorch_model.safetensors)

[Download the Adetailer model here and place it in the corresponding stable diffusion folder.](https://huggingface.co/Bingsu/adetailer/blob/main/face_yolov8m.pt)

Run AUTOMATIC1111:
```bat
webui-user.bat
```

Requires including API and xformers activation options:
```bat
--api --xformers --reinstall-xformers
```

### 2. Install Python Dependencies and Automate Server Execution

From the `main` directory, run:

```bat
run.bat
```

The script checks the bundled Python environment, installs missing requirements, and starts the bundled Redis server, Celery worker, Flask server, and Cloudflare Quick Tunnel. Keep the opened service windows running during a session.

If `SNAP_POCKET_ADMIN_PASSWORD` is not already set, `run.bat` generates a temporary administrator password and prints it once in the launcher console. To use a fixed password for the current Command Prompt session, set it before launching:

```bat
set SNAP_POCKET_ADMIN_PASSWORD=choose-a-strong-password
run.bat
```

`run.bat` also generates `SNAP_POCKET_SECRET_KEY` when it is not already defined. The key signs Flask administrator sessions and is regenerated for a new launcher session unless you provide a fixed value.

Web Access:

```text
http://127.0.0.1:5000/main_page
```

Other devices on the same reachable LAN can use:

```text
http://<host-ipv4-address>:5000/main_page
```

### 3. Public Access via the Automated Cloudflare Quick Tunnel

No manual URL copy is required. `run.bat` passes the bundled `cloudflared.exe` to `start_tunnel.ps1`. The helper removes any stale URL, starts a tunnel for `http://localhost:5000`, waits up to 30 seconds for the temporary address, and writes it to `tunnel_url.txt` in the UTF-16 format expected by `app.py`.

Append `/main_page` to the displayed address to open the public camera page:

```text
https://<generated-address>.trycloudflare.com/main_page
```

Keep the tunnel process running. When it stops, the helper removes `tunnel_url.txt` so an expired address is not reused.

Use the Cloudflare HTTPS address for camera clients because browser camera APIs may be unavailable on a plain HTTP LAN origin. **Back to Start** uses the relative path `/main_page`, preserving whichever origin opened the download page. Pages opened through an older Quick Tunnel address cannot discover a new random address after a restart, so keep one tunnel running throughout an event or use a named tunnel for a stable origin.

---

## Usage Flow

User:

1. Open the Cloudflare HTTPS camera page and allow camera access
2. Click the capture button. A retake cancels the previous upload and ignores any stale response
3. Select a style and optionally enable a frame and one of ten color presets
4. Run the AI transformation and frame composition. Queue wait time is excluded, and the 10-minute limit starts when the Celery worker begins the Stable Diffusion task; a timeout or backend failure is shown as an error instead of silently returning the original photo.
5. Scan the QR code to download the finished PNG attachment on a mobile phone
6. Use **Back to Start** to open `/main_page` on the same origin as the current download page

Admin:

1. Access `/admin` and enter the password printed by `run.bat`, or the value supplied through `SNAP_POCKET_ADMIN_PASSWORD`
2. Auto-sort newly generated images
3. Select a thumbnail to open the original or result image in the full-image viewer
4. Compare original + result images

Administrator authentication is verified by Flask. The admin list and original `raw.png` images are unavailable without a valid session; public result downloads continue to work through their QR links.

### Reliability and Multi-device Behavior

- Every browser keeps its own capture approval, upload session, and Celery task ID. One device cannot approve or overwrite another device's capture.
- The default `--pool=solo` worker processes AI transformations one at a time for GPU stability while additional tasks wait in Redis.
- Queue time in `PENDING` does not consume the timeout. The 10-minute limit starts when the worker reports `STARTED`.
- Stable Diffusion timeouts, invalid responses, queue failures, and missing result files are displayed as errors instead of being replaced with the original image.
- Retaking a photo aborts the previous upload and clears the old session before a new capture can continue.

---

## Use Cases

| Event Environment | Use Case Example |
| --- | --- |
| School Festivals | Automated student photo zones |
| Weddings | Real-time sharing of photobooth pictures |
| Brand Promotions | Encouraging event snap sharing |
| Arcade Type | Permanent installation and operation |

---

## Roadmap

- [26/07/11] Project development started
- [26/07/12] Project development completed
- [26/08/04] Added configurable photo frames, orientation-aware collages, direct QR downloads, full-image admin previews, local fonts, and automatic Cloudflare Quick Tunnel URL management
- [26/08/06] Added server-side administrator sessions, explicit transform failure handling, retake race protection, queue-aware 10-minute limits, taller admin previews, and same-origin **Back to Start** navigation
---

## Future Vision

SnapPocket aims for a UX where the end of a photoshoot is **saving and sharing.**

By connecting AI to offline spaces, we **instantly digitize memories.**

---

## License

AGPL-3.0 License

---

## Credits

Made by: **moveNb3at | SnapPocket Dev Team**

AI Powered by: **Stable Diffusion WebUI (A1111)**

---

🧡 **A snap, straight into your pocket — SnapPocket**
