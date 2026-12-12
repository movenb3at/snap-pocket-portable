> P.S. Before using this repository, copy `checkpoints.example.json` to the Git-ignored `checkpoints.json`, then update the local file and `templates/index.html` to match the Stable Diffusion models installed in the portable bundle.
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
- Per-device coin balances with prepayment, administrator locks, and remote balance controls
- Instant attachment downloads through QR codes
- Password-protected monitoring of devices, captures, previews, and finalized images on the admin page
- Automated startup for Redis, Celery, Flask, and a Cloudflare Quick Tunnel
- Optimized for festivals, events, weddings, brand promotions, and more

---

## Features

| Feature | Description |
| --- | --- |
| Camera Shooting Web Page | Waits for camera metadata, preserves the camera's full aspect ratio without cropping or stretching, and limits high-resolution captures to 2,073,600 pixels without upscaling lower-resolution cameras |
| AI Image Style Transformation | Stable Diffusion + img2img |
| YOLO Face Mosaic | Detects every face locally with Ultralytics YOLO and pixelates padded face boxes without calling Stable Diffusion |
| Photo Framing | Optional `SNAP POCKET` frame with ten color presets and framed original/result comparison or result-only output |
| Per-device Coin Control | Accepts prepayment from the camera or download page, consumes one coin only when a capture continues to style selection, and keeps retakes free |
| QR Download | QR codes point directly to an attachment response optimized for mobile downloads |
| Admin System | Shows each device's first-seen time, balance, and lock state; provides remote coin controls; and replaces an intermediate transform preview with the finalized result automatically |
| LAN & Public Access | Supports same-network access and an automatically managed Cloudflare Quick Tunnel |
| Folder Monitoring | Real-time reflection of image generation (watchdog) |
| Portable Job Processing | Starts bundled Redis and a solo Celery worker that queues independent client tasks and processes GPU work sequentially |
| Explicit Failure Handling | Reports upload, queue, Stable Diffusion, and finalization failures instead of silently returning the original photo |

---

## System Architecture

```text
[Camera Clients] → [Flask API] → [Celery Queue / Bundled Redis]
       │                  │                       ├──→ [Stable Diffusion API] → [AI Preview]
[Browser UUID]      [In-memory Coin State]        └──→ [Local YOLO + OpenCV] → [Mosaic Preview]
       │                  │                                         │
[Retake-safe Upload]  [Status Polling] ← [Task State] ←─────────────┘
       │                  │
       └────────────→ [Finalize PNG + QR] → [Download Page]
                              │
          [Protected Admin: Devices, Coins, Preview → Final Result]
```

## Tech Stack

| Area | Technology |
| --- | --- |
| Backend | Python, Flask, Watchdog |
| AI Engine | Stable Diffusion (API: Automatic1111 img2img) and Ultralytics YOLO face detection |
| Job Processing | Bundled Redis server and Celery worker |
| QR | qrcode(Python) |
| UI | HTML / CSS / JavaScript |
| Image Processing | OpenCV for mosaic pixelation, Pillow (PIL), and a local DenkiChip font with Arial fallback for watermarks |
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
   ├─ checkpoints.example.json # Public style configuration template
   ├─ checkpoints.json    # Local style configuration (Git-ignored)
   ├─ models/
   │   └─ mosaic/         # Local face_yolov8*.pt weights (Git-ignored)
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
   └─ tunnel_url.txt      # Runtime-only Cloudflare or LAN fallback base URL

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

[Download the portable setup's `face_yolov8m.pt` model here.](https://huggingface.co/Bingsu/adetailer/blob/main/face_yolov8m.pt)

From the `main` directory, place the model in the local mosaic directory:

```powershell
New-Item -ItemType Directory -Force models\mosaic
Copy-Item "D:\path\to\face_yolov8m.pt" models\mosaic\
```

The local mosaic filter and ADetailer load models independently. If you also use ADetailer, keep a compatible copy in the corresponding Stable Diffusion WebUI model directory. Model weights are not distributed with this repository; download and use them under the upstream project's terms.

Create the private local style configuration from the public template, then enter the real model names and prompts in `checkpoints.json`:

```powershell
Copy-Item checkpoints.example.json checkpoints.json
```

Keep `checkpoints.example.json` limited to shareable placeholders and commit style-key changes such as `mosaic_filter` there. The real `checkpoints.json` is intentionally excluded from Git.

Local filter behavior can be tuned directly in `checkpoints.json`. When a key is omitted, SnapPocket uses the listed default:

| Filter | Key | Default | Accepted range or value |
| --- | --- | --- | --- |
| Convex mirror | `radial_power` | `2.0` | `0.01` to `10.0` |
| Concave mirror | `radial_power` | `0.5` | `0.01` to `10.0` |
| Color inversion | `inversion_strength` | `1.0` | `0.0` for the original image to `1.0` for full inversion |
| Mosaic | `yolo_confidence` | `0.3` | `0.01` to `1.0` |
| Mosaic | `yolo_iou` | `0.5` | `0.01` to `1.0` |
| Mosaic | `yolo_imgsz` | `640` | Integer from `320` to `2048` |
| Mosaic | `yolo_device` | `auto` | CUDA GPU first, CPU otherwise; explicit device strings remain supported |
| Mosaic | `face_padding_ratio` | `0.12` | `0.0` to `0.5` |
| Mosaic | `mosaic_scale` | `0.08` | `0.01` to `1.0`; smaller values create larger mosaic blocks |
| Canny | `canny_threshold_low` | `50` | `0.0` to `255.0`; must be lower than the high threshold |
| Canny | `canny_threshold_high` | `150` | `0.0` to `255.0`; must be higher than the low threshold |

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

The script first checks the bundled Cloudflare executable, then checks the bundled Python environment, installs missing requirements, and starts the bundled Redis server, Celery worker, Flask server, and Cloudflare Quick Tunnel. A missing executable or failed version check stops startup before package installation or any services are launched. Keep the opened service windows running during a session.

#### Local-only mode (without Stable Diffusion)

Edit `main/run.bat` before launching:

```bat
set "skip_stable_diffusion=True"
```

With this setting, the camera page hides the Stable Diffusion styles (anime, watercolor, and comic) and the Canny edge filter. Original return, convex and concave mirrors, color inversion, and the local YOLO mosaic filter remain available. The server and worker reject requests for the hidden styles as well. Stable Diffusion WebUI, its checkpoints, ControlNet, and ADetailer are not needed in this mode; the local configuration and Python dependencies are still required, and mosaic requires a compatible `face_yolov8*.pt` model. Set `yolo_device` to `cpu` in the mosaic configuration to force CPU inference.

The default is `False`, which retains the normal style menu. Stop the Flask and Celery processes, relaunch `run.bat`, and refresh the camera page after changing the setting.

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

### 3. Automatically Managed Cloudflare or LAN Access

No manual URL copy is required. `run.bat` passes the bundled `cloudflared.exe` to `start_tunnel.ps1`. The helper removes any stale URL and starts a tunnel for `http://localhost:5000`. Within a shared 30-second startup limit, it waits for the temporary address and an HTTP 200 response from that address's `/main_page`. Each HTTP check takes at most two seconds and is capped by the remaining startup time. Once confirmed, the helper atomically saves the base URL to `tunnel_url.txt` in the UTF-16 format expected by `app.py`.

If Cloudflare cannot issue an address, exits before becoming ready, or the public camera page remains unreachable within that limit, the helper stops its tunnel process and tries LAN fallback. It first checks that the local Flask camera page responds, then detects the host IPv4 using the same network route as `app.py`. It saves `http://<host-ipv4-address>:5000` to the same file, without `/main_page`. Existing download links and QR codes use that LAN base URL automatically. Redis, Celery, and Flask remain running, and the launcher reports a successful LAN fallback.

The console prints the selected mode, saved base URL, and full camera-page URL. Executable discovery, version-check or process-launch failures, an unavailable local Flask page, and failed LAN IP detection remain errors rather than successful fallbacks.

Append `/main_page` to the displayed address to open the public camera page:

```text
https://<generated-address>.trycloudflare.com/main_page
```

Keep the tunnel process running in Cloudflare mode. When an established tunnel stops, the helper removes `tunnel_url.txt` so an expired public address is not reused. A successfully saved LAN fallback address is kept after the helper exits and refreshed on the next startup.

Fallback is decided only during startup. There is no ongoing outage monitoring or automatic switch back to Cloudflare; restart `run.bat` to try Cloudflare again after a LAN fallback. LAN access requires clients to reach the host on the same network, and the existing HTTP camera-access requirements below still apply.

Use the Cloudflare HTTPS address for camera clients because browser camera APIs may be unavailable on a plain HTTP LAN origin. **Back to Start** uses the relative path `/main_page`, preserving whichever origin opened the download page. Pages opened through an older Quick Tunnel address cannot discover a new random address after a restart, so keep one tunnel running throughout an event or use a named tunnel for a stable origin.

---

## Client Camera and Coin Setup

- Use a modern browser with camera and `localStorage` support and a browser-compatible webcam of any orientation or resolution.
- SnapPocket waits until the browser reports the camera's actual dimensions before enabling capture. It preserves the complete source frame without cropping, padding, or stretching.
- Captures at or below 2,073,600 pixels keep their native resolution. Larger captures are reduced proportionally to that pixel limit instead of being forced into a 16:9 shape.
- Press `Ctrl+Alt+P` on either the camera page or the download page whenever a coin is inserted. Coins may be registered before capture and accumulate for that browser device.
- The photo confirmation dialog shows the current balance. **Continue** consumes one coin; **Retake** is free and removes the discarded capture's temporary session folder.
- Devices are locked by default, allowing keyboard coin input only. An administrator can unlock a device from `/admin` to expose an on-screen coin-add button before capture begins.

---

## Usage Flow

User:

1. Open the Cloudflare HTTPS camera page, allow camera access, and register one or more coins with `Ctrl+Alt+P` at any time on the camera or download page
2. Wait for camera metadata, then capture a photo. The preview uses the camera's actual aspect ratio and the mobile confirmation dialog remains scrollable
3. Review the remaining coin count. **Retake** is free and deletes the discarded temporary session; **Continue** atomically consumes one coin
4. Select a style and gender, then enable only the available ADetailer, frame, color, and result-only options
5. Run the AI transformation and frame composition. Queue wait time is excluded, and the 10-minute limit starts when the Celery worker begins the Stable Diffusion task; a timeout or backend failure is shown as an error instead of silently returning the original photo
6. Scan the QR code to download the finished PNG attachment on a mobile phone
7. Use **Back to Start** to open `/main_page` on the same origin as the current download page

### YOLO Mosaic Behavior

- Choose **`[필터] 모자이크`** and select a gender because the shared transform form currently requires both fields. Gender does not change the local mosaic result.
- The filter runs locally through Ultralytics YOLO and OpenCV, does not call Stable Diffusion, and does not expose the ADetailer option.
- Every detected face bounding box is expanded by the configured padding ratio before the complete region is pixelated.
- The default `yolo_device: "auto"` uses a CUDA-capable GPU when PyTorch can access one, otherwise CPU. Automatic mode retries once on CPU if GPU inference fails. A CUDA-enabled PyTorch build and compatible driver are required for GPU execution; `"cpu"` can still be set explicitly to force CPU processing.
- Missing `checkpoints.json`, missing `face_yolov8*.pt` weights, zero detected faces, or PNG encoding failure produces an explicit error. SnapPocket does not return an unprotected original image as a successful mosaic result.

### Denoising Strength

Stable Diffusion styles expose four guest-facing levels: Low, Default, High, and Ultra. The guest UI shows only the level names. Each new photo starts at Default; the initial strengths are 0.3, 0.45, 0.6, and 0.75 respectively. Original return and local filters do not expose this control.

Administrators can change Default, High, and Ultra independently for each SD style. Valid input is saved automatically after 1500 ms of inactivity and must satisfy `0.3 < default < high < ultra <= 1`. Low remains fixed at 0.3. Failed saves keep the draft visible and offer a retry.

Settings are persisted in `checkpoints.<style>.denoising_presets` in the local configuration. Styles without this object use the initial strengths above. The legacy style-level `denoising_strength` field is no longer needed. Older task calls without an explicit strength use the style's Default preset. The presets do not change ADetailer's separate face-correction strength.

`POST /transform` accepts `denoising_level` (`low`, `default`, `high`, or `ultra`), defaulting to `default`. The server resolves the current per-style strength at submission and passes that snapshot to Celery. Later admin edits affect subsequent submissions, including clients whose selection modal is already open, without changing accepted jobs. Changing the slider does not generate previews automatically. Restart both Flask and Celery after upgrading the task code.

Authenticated administrators read `denoising_presets` through `GET /admin_data` and save a style through `POST /admin_denoising_presets` with `{style, values: {default, high, ultra}}`. Existing model and prompt configuration is preserved when saving.

### Frame Output Modes

| Frame | Style | Result only | Final PNG |
| --- | --- | --- | --- |
| Off | No transform | Not available | Original image without a SnapPocket frame |
| Off | Transform or filter | Not available | Transformed result without a SnapPocket frame |
| On | No transform | Not available | Framed original image |
| On | Transform or filter | Off | Framed original + transformed result comparison |
| On | Transform or filter | On | Framed transformed result only |

ADetailer is hidden when the selected style does not support it. **Result only** appears only when a transform or filter other than **No transform** and a frame are both enabled. The transform button remains visible while disabled until the required style and gender selections are complete.

Admin:

1. Access `/admin` and enter the password printed by `run.bat`, or the value supplied through `SNAP_POCKET_ADMIN_PASSWORD`
2. Identify each connected browser by its UUID and first-seen timestamp, then review its balance and outline lock indicator
3. Enter the administrator password when locking or unlocking a device. Unlocking exposes that device's on-screen coin-add button; locking it again returns the device to keyboard-only coin input
4. Add or subtract one coin remotely. The affected camera or download page shows a green add notification or red subtract notification with the remaining balance
5. Review automatically sorted captures and the recorded style, gender, ADetailer, frame color, and frame output mode. Frame state is displayed as `미사용`, `사용/단일출력`, or `사용/복수출력`
6. Select a thumbnail to open the full image. While processing, the card is labeled `변환 미리보기`; after finalization it automatically changes to `Result` and reloads the final framed PNG without a page refresh

Administrator authentication is verified by Flask. The admin list and original `raw.png` images are unavailable without a valid session; public result downloads continue to work through their QR links.

### Reliability and Multi-device Behavior

- Every browser keeps its own capture approval, upload session, and Celery task ID. One device cannot approve or overwrite another device's capture.
- Each browser origin stores a persistent UUID in `localStorage`, so closing and reopening the window on the same origin keeps the device identity. If a Cloudflare Quick Tunnel restarts with a different hostname, the new origin may create a new device identity.
- Coin balances, lock states, first-seen timestamps, and remote-notification history live only in the Flask server's memory. Restarting the server resets them to an empty state; a returning browser is recreated with zero coins and a locked state.
- One Flask server process can serve multiple independent devices. Coin state is not shared across multiple Flask server processes, so this in-memory design must not be scaled with separate web workers without adding a shared state store.
- Coin consumption and administrator balance changes use the same server lock, preventing simultaneous operations from spending the same coin or producing a negative balance.
- The default `--pool=solo` worker processes transformation tasks one at a time for GPU stability while additional tasks wait in Redis.
- Queue time in `PENDING` does not consume the timeout. The 10-minute limit starts when the worker reports `STARTED`.
- Stable Diffusion timeouts, invalid responses, queue failures, and missing result files are displayed as errors instead of being replaced with the original image.
- Mosaic model loading, face detection, and PNG encoding failures are also reported explicitly instead of returning an unprotected original image.
- Retaking a photo aborts the previous upload, ignores late responses, and requests deletion of the discarded session's `temp` folder.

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
- [26/08/31] Added aspect-ratio-safe camera capture, prepayment and per-device in-memory coin balances, administrator device locks and remote coin controls, free retake cleanup, result-only frame output, mobile confirmation scrolling, and automatic admin preview-to-final image refresh
- [26/09/01] Added local YOLO face mosaic filtering, Git-ignored `models/mosaic` weights, and a public `checkpoints.example.json` with private local configuration kept in `checkpoints.json`
- [26/09/04] Added convex and concave mirror filters, corrected edge-coordinate mapping, and documented the strict mirror-filter key migration
- [26/09/07] Added a local OpenCV color inversion filter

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
