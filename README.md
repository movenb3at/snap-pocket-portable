> P.S. Before using this repository, you must modify `checkpoints.json` and `index.html` according to the stable diffusion model you have downloaded. Please keep this in mind when running.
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
- Instant photo download via QR code
- Real-time monitoring of shooting records on the admin page
- Optimized for festivals, events, weddings, brand promotions, and more

---

## Features

| Feature | Description |
| --- | --- |
| Camera Shooting Web Page | User Interface (UI) based shooting |
| AI Image Style Transformation | Stable Diffusion + img2img |
| QR Download | Optimized for mobile downloads |
| Admin System | Real-time listing of all shooting results |
| LAN & Public Access | Supports both same Wi-Fi + external access |
| Folder Monitoring | Real-time reflection of image generation (watchdog) |

---

## System Architecture

```
[Camera UI] → [Flask Server] → [Stable Diffusion API]
     ↓                                ↓
 QR Generation & Share ← Save Transformation Result ← Admin Page
```

## Tech Stack

| Area | Technology |
| --- | --- |
| Backend | Python, Flask, Watchdog |
| AI Engine | Stable Diffusion (API: Automatic1111 img2img) |
| QR | qrcode(Python) |
| UI | HTML / CSS / JavaScript |
| Image Processing | Pillow (PIL) |
| Deployment | Cloudflared (public QR), Local LAN access |

---

## Project Structure

> Make sure the name of the file and the location is exactly same to the structure below.
```
python/
   │ ...                  # (omitted below)
   └─ python.exe          # Python 3.10.6 file, make sure NOT to check ADD to PATH settings while installing
git/
   │ ...                  # (omitted below)
   └─ git.bash.exe        # Portable git should be installed here.
stable-diffusion-webui/   # Stable diffusion webui folder
   │ ...                  # (omitted below)
   └─ webui-user.bat      # --api --xformers required.
redis/         
   │ ...                  # (omitted below)
   └─ redis-server.exe    # Redis (no memurai required)
cloudflared/              # Cloudflared 
   └─ cloudflared.exe     # Cloudflared executable file
main/
   ├─ app.py              # Flask backend server
   ├─ checkpoints.json    # Style configuration
   ├─ templates/
   │   ├─ index.html      # Main UI
   │   ├─ download.html   # Download page UI
   │   └─ admin.html      # Admin UI
   ├─ static/
   │   ├─ preview/        # Temporary AI result images
   │   └─ qr/             # Generated QR codes
   ├─ public/             # Final user-accessible images
   ├─ temp/               # Raw image storage
   ├─ run.bat             # Automated Start Process
   ├─ requirements.txt    # Python library requirements
   └─ tunnel_url.txt      # Cloudflared public domain

```

---

## Installation & Setup

### 1. Prerequisite Downloads and Running Stable Diffusion WebUI
[Download Python 3.10.6 here.](https://www.python.org/downloads/release/python-3106/)

[Download GIT-Portable edition here.](https://git-scm.com/install/windows)

[Download cloudflared-windows-amd64.msi here.](https://github.com/cloudflare/cloudflared/releases/latest)

[Download redis-x.x.x-windows-x64-msys2.zip here.](https://github.com/redis-windows/redis-windows/releases/latest)

[Download A1111 here and continue with the steps below.](https://github.com/AUTOMATIC1111/stable-diffusion-webui)

[Download the Controlnet model here and place it in the corresponding stable diffusion folder.](https://huggingface.co/lllyasviel/sd-controlnet-canny/blob/main/diffusion_pytorch_model.safetensors)

[Download the Adetailer model here and place it in the corresponding stable diffusion folder.](https://huggingface.co/Bingsu/adetailer/blob/main/face_yolov8m.pt)

Run AUTOMATIC1111::
```
webui-user.bat
```

Requires including API and xformers activation options:
```
--api --xformers --reinstall-xformers
```

### 2. Install Python Dependencies and Automate Server Execution

```
run.bat
```

Web Access:
```
http://127.0.0.1:5000/main_page
```

### 4. Public Access (via Cloudflared)

Create tunnel:
```
run.bat
```

Upon success:
```
tunnel_url.txt → Save https://random-xxxx-xxxx.trycloudflare.com
```

---

## Usage Flow

User:

1. Allow camera permissions on the web page
2. Click the capture button
3. Select a style → Proceed with AI transformation
4. Scan the QR code → Download on your mobile phone

Admin:

1. Access /admin
2. Auto-sort newly generated images
3. Verify original + result images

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