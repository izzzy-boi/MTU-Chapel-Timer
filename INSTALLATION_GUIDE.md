# Chapel Timer & Service Management System — Installation & Quick Start Guide

This guide provides step-by-step instructions for installing, configuring, and operating the **Chapel Timer & Service Management System** on any Windows 10 or Windows 11 computer.

---

## 1. System Requirements & Prerequisites

- **Operating System:** Windows 10 (64-bit) or Windows 11 (64-bit).
- **Hardware:** Any modern dual-core x64 CPU with 4GB+ RAM.
- **Display Setup:** 
  - Standard dual-monitor setup (e.g., Laptop screen + Chapel Projector / TV display).
  - Can also run on a single monitor for rehearsals and operator training.
- **Prerequisite Library:** **Microsoft Visual C++ 2015–2022 Redistributable (x64)**.
  - *Note:* Most Windows PCs already have this installed. If the application does not launch on a fresh machine, download and run the official Microsoft installer: [https://aka.ms/vs/17/release/vc_redist.x64.exe](https://aka.ms/vs/17/release/vc_redist.x64.exe).

---

## 2. Step-by-Step Installation

### Step 1: Extract the ZIP Archive (CRITICAL)
> [!IMPORTANT]
> **Do not run `mtu_chapel_timer.exe` directly from inside the ZIP file**, and **do not move the `.exe` file alone**. The `.exe` requires its sibling `.dll` files and the `data/` folder in the same directory to run.

1. Locate the downloaded `.zip` file (e.g., `mtu_chapel_timer_release.zip`).
2. Right-click the `.zip` file and select **Extract All...** (or use 7-Zip / WinRAR).
3. Choose a permanent directory for the application, such as:
   - `C:\Program Files\MTU Chapel Timer\` (requires administrator permission), or
   - `C:\MTU Chapel Timer\`, or
   - `C:\Users\<YourUser>\AppData\Local\Programs\MTU Chapel Timer\`
4. Click **Extract** and wait for all files to be uncompressed.

---

### Step 2: Create a Desktop Shortcut
To easily launch the timer every Sunday or service day without digging through folders:

1. Open the extracted folder.
2. Locate `mtu_chapel_timer.exe`.
3. Right-click `mtu_chapel_timer.exe` → **Show more options** → **Send to** → **Desktop (create shortcut)**.
4. Rename the shortcut on your desktop to **"MTU Chapel Timer"**.
5. *(Optional)* You can also right-click `mtu_chapel_timer.exe` and click **Pin to Start** or **Pin to Taskbar**.

---

### Step 3: First-Time Launch & Windows SmartScreen Notice
Because this is a freshly compiled bespoke binary without an expensive third-party enterprise signing certificate, Windows Defender SmartScreen may show a security notice on the very first launch:

1. Double-click the desktop shortcut or `mtu_chapel_timer.exe`.
2. If Windows shows a blue dialog saying **"Windows protected your PC"**:
   - Click the **"More info"** text link.
   - Click the **"Run anyway"** button that appears.
3. The application will launch. Windows will remember your choice and will never ask again.

---

## 3. Configuring Multi-Monitor / Projector Setup for Live Services

To keep private operator notes and controls on your console while projecting only the timer to the congregation:

```
                  ┌──────────────────────┐
                  │ Press [Windows] + [P]│
                  └──────────┬───────────┘
                             │
                             ▼
     ┌─────────────────────────────────────────────────┐
     │ Choose "EXTEND" (NOT Duplicate / Mirror)        │
     └─────────────────────────────────────────────────┘
                             │
        ┌────────────────────┴────────────────────┐
        ▼                                         ▼
┌──────────────────────────────┐        ┌──────────────────────────────┐
│       PRIMARY SCREEN         │        │    PROJECTOR / TV SCREEN     │
│   (Operator Dashboard)       │        │    (Congregation Display)    │
│                              │        │                              │
│ • Full Programme Timeline    │        │ • High-Contrast Countdown   │
│ • Private Autosaved Notes    │        │ • Active Activity Title      │
│ • Start/Pause/Reset Controls │        │ • Clean Minimal Branding     │
│ • Extend Time Quick Chips    │        │ • ZERO Controls or Notes     │
└──────────────────────────────┘        └──────────────────────────────┘
```

1. Connect your projector or external television via HDMI / DisplayPort / USB-C.
2. Press <kbd>Windows Key</kbd> + <kbd>P</kbd> on your keyboard.
3. Select **Extend** mode. *(Do not choose "Duplicate" — Extend allows two separate windows to show different content).*
4. Launch **MTU Chapel Timer**. The Operator Dashboard will open on your primary screen.
5. In the top-right control bar of the dashboard, click **"Open Display Window"** (or press <kbd>Space</kbd>).
6. A clean, independent Congregation Display window will appear:
   - Drag this window onto your projector/TV screen.
   - Press <kbd>F11</kbd> (or click the maximize button) to enter borderless full-screen projection.
7. Return your mouse to the Operator Dashboard on your primary screen. You can now manage the service, edit durations, reorder events, extend time, and view private instructions without the congregation ever seeing your operator dashboard!

---

## 4. Quick Operator Reference & Keyboard Shortcuts

| Shortcut | Action | Description |
|---|---|---|
| <kbd>Space</kbd> | **Start / Pause / Resume** | Starts the countdown, freezes it, or resumes from exact elapsed time. |
| <kbd>Ctrl</kbd> + <kbd>R</kbd> | **Reset Timer** | Restores active activity to its full allocated duration. |
| <kbd>Ctrl</kbd> + <kbd>→</kbd> | **Next Event** | Completes current activity and selects the next in sequence. |
| <kbd>Ctrl</kbd> + <kbd>←</kbd> | **Previous Event** | Moves back to the previous activity. |
| <kbd>F11</kbd> | **Toggle Fullscreen** | Toggles full-screen on the Congregation Display window. |
| <kbd>Esc</kbd> | **Exit Fullscreen** | Exits full-screen mode on the Congregation Display. |

### Real-Time Live Adjustments:
- **Add Extra Time on the Fly:** When an activity is running long, click any of the quick chips (`+1m`, `+2m`, `+5m`, `+10m`) or `+ Custom...` on the dashboard to immediately add minutes to the countdown in real time without pausing.
- **Select Any Activity:** Click on any card in the timeline to load and instantly synchronize that activity title and time to the projector screen.
- **Clear Entire Timeline:** Click the trash icon in the timeline header to wipe all activities when setting up a fresh service from scratch.

---

## 5. Troubleshooting & FAQ

#### Q: The application fails to launch or says a `.dll` file is missing.
- **Cause:** You ran `mtu_chapel_timer.exe` without extracting the ZIP, or you extracted only the `.exe` file without the rest of the folder.
- **Solution:** Right-click the `.zip` file, click **Extract All**, and run `mtu_chapel_timer.exe` from inside the fully extracted folder.
- If it still reports a runtime error, install the [Microsoft Visual C++ x64 Redistributable](https://aka.ms/vs/17/release/vc_redist.x64.exe).

#### Q: The congregation screen displays my private notes or dashboard.
- **Cause:** Your Windows display projection is set to "Duplicate" instead of "Extend".
- **Solution:** Press <kbd>Win</kbd> + <kbd>P</kbd> and select **Extend**. Then place the main dashboard on your laptop screen and drag the Congregation Display window onto the projector screen.

#### Q: Where are my programmes, templates, and notes saved?
- All service programmes, autosaved notes, and display settings are automatically persisted locally in your standard application directory (`%APPDATA%\mtu_chapel_timer\`). They remain intact even when updating or restarting the software.
