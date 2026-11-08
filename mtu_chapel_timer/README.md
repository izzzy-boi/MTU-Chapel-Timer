# Chapel Timer & Service Management System (MTU Chapel Timer)

> **Production-Grade Flutter Desktop Application for Live Chapel Services & Programme Management**

---

## 1. Executive Summary & Core Objective

The **Chapel Timer & Service Management System** is an enterprise-grade desktop application engineered specifically for live chapel services, collegiate assemblies, conferences, and ceremonial events where **timing accuracy, operator privacy, simplicity, and rock-solid reliability** are critical.

Live events operate in high-pressure, public-facing environments. A malfunctioning countdown timer, an exposed private operator note, or an unexpected OS notification on the projector screen immediately disrupts the reverent atmosphere of a service.

### Primary Operational Architecture: Strict Screen Separation

The application enforces a strict physical and logical separation between two distinct presentation surfaces:

```
┌──────────────────────────────────────────────────────────────────┐
│                   PRIMARY MONITOR (OPERATOR)                     │
│                                                                  │
│  [Chapel Timer Operator Dashboard]                               │
│  - Programme & Order of Service Management (Drag & Drop)          │
│  - High-Precision Monotonic Playback Controls (Start, Pause...)  │
│  - Real-Time Service Metrics (Allocated, Completed, Remaining)   │
│  - PRIVATE Autosaved Notes (Per-Activity & General Run-Sheet)    │
│  - Target Monitor Selection & Display Synchronization            │
└─────────────────────────────────┬────────────────────────────────┘
                                  │
                                  │ Real-Time IPC (Unidirectional)
                                  ▼
┌──────────────────────────────────────────────────────────────────┐
│                 SECONDARY MONITOR / PROJECTOR                    │
│                                                                  │
│  [Congregation Display - Dedicated Native Sub-Window]            │
│  - Large High-Contrast Sans-Serif Countdown Timer (HH:MM:SS)     │
│  - Active Activity Title & Chapel Branding                       │
│  - Visual Warning & Critical Threshold Indicator                 │
│  - Subtly Paused State Notice                                    │
│  - ZERO Private Notes, Edit Controls, or Operator Clutter        │
└──────────────────────────────────────────────────────────────────┘
```

1. **Operator Dashboard (Private Screen):** Kept exclusively on the operator's private console. Gives the chapel administrator complete oversight: full order of service sequencing, duration editing, quick drag-and-drop reordering, active countdown inspection, private autosaved notes, and full timeline clearance (deleting any activity down to 0 or one-click clearing the entire timeline).
2. **Congregation Display (Public Screen):** A separate, native desktop OS window spawned onto a secondary monitor or projector. It displays *only* high-contrast countdown numerals, the current activity title, optional chapel branding, and subtle status notices. It contains **zero** buttons, notes, or administrative controls.

---

## 2. System Architecture & Clean Domain Separation

The application is architected following strict Clean Architecture principles, ensuring that timing accuracy and persistence rules are completely decoupled from UI rendering.

```
mtu_chapel_timer/lib/
├── core/
│   ├── constants/
│   │   ├── app_colors.dart            # Standard high-contrast dark, light & warning palette
│   │   └── app_constants.dart         # IPC channel names, thresholds, default timeouts
│   ├── errors/
│   │   └── app_exceptions.dart        # Typed domain and storage exceptions
│   └── utils/
│       └── time_formatter.dart        # Anti-drift formatting & natural string parsing
│
├── domain/
│   ├── models/
│   │   ├── chapel_event.dart          # Activity entity (title, duration, notes, order, status)
│   │   ├── chapel_programme.dart      # Ordered service aggregate with metric calculators
│   │   ├── display_config.dart        # Themes, thresholds, branding, auto-progression flags
│   │   ├── timer_snapshot.dart        # Immutable DTO broadcasted across the IPC bridge
│   │   └── timer_state.dart           # Explicit states (idle, running, paused, completed)
│   └── services/
│       ├── timer_engine.dart          # Monotonic Stopwatch timekeeper (source of truth)
│       └── audio_service.dart         # Subtle, audible chime generation on completion
│
├── data/
│   ├── persistence/
│   │   ├── storage_service.dart       # Abstract asynchronous storage contract
│   │   └── local_file_storage_service.dart # Atomic temp-write & corruption-quarantine engine
│   └── repositories/
│       ├── programme_repository.dart  # CRUD, default Sunday Service seeding, templates
│       └── settings_repository.dart   # Persisted display and audio preferences
│
├── application/
│   ├── programme_controller.dart      # Run-sheet state, drag reordering, notes autosave
│   ├── timer_controller.dart          # Central orchestrator: Engine, Windows, Audio, Run-Sheet
│   └── window_manager_service.dart    # Native sub-window spawning & monitor discovery
│
└── presentation/
    ├── operator/                      # Private operator dashboard screens and dialogs
    │   ├── operator_dashboard_screen.dart
    │   └── widgets/
    │       ├── active_timer_card.dart # Responsive hero countdown & controls
    │       ├── display_control_bar.dart# Monitor picker, open/close, fullscreen toggle
    │       ├── event_edit_dialog.dart # Activity title, duration & notes editor
    │       ├── event_timeline.dart    # ReorderableListView with drag-and-drop
    │       ├── notes_panel.dart       # Tabbed autosaving notes (Activity & General)
    │       ├── operator_sidebar.dart  # Clean desktop sidebar navigation
    │       ├── programme_manager_dialog.dart # Templates, duplication & switching
    │       ├── service_header.dart    # Aggregate service metrics bar
    │       └── shortcut_manager_wrapper.dart # Keyboard shortcut isolation wrapper
    ├── congregation/                  # Public display window (secondary screen)
    │   ├── congregation_display_app.dart
    │   ├── congregation_display_screen.dart
    │   └── widgets/
    │       ├── congregation_timer_display.dart # Massive readable numerals
    │       ├── progress_bar_display.dart       # Non-distracting progress line
    │       └── warning_overlay.dart            # Subtle amber/red border accents
    └── settings/
        └── settings_dialog.dart       # Configuration for thresholds, colors & chapel name
```

---

## 3. High-Precision Monotonic Timer Engine

Standard desktop countdown implementations often fail due to periodic integer decrementing (`remaining--` inside a 1-second `Timer`). When the OS suspends background threads or stalls during window dragging or system load, integer decrement timers experience **accumulated clock drift**.

### The Solution: Monotonic Stopwatch Calculation

The `TimerEngine` uses Dart's monotonic `Stopwatch` backed by hardware high-resolution timers (`QueryPerformanceCounter` on Windows):

$$\text{Elapsed} = \text{AccumulatedElapsed} + \text{Stopwatch.elapsed}$$
$$\text{Remaining} = \max(0, \text{TotalDuration} - \text{Elapsed})$$

- **Zero Drift:** UI rendering is driven by a lightweight 50ms periodic ticker. The ticker *never* modifies the remaining time; it merely inspects the monotonic calculation and broadcasts an immutable `TimerSnapshot`.
- **Decoupled from UI Jitter:** If the window is resized, minimized, or moved across monitors, the elapsed time is always mathematically exact.
- **Explicit Finite State Machine:**
  - `TimerState.idle`: Ready with loaded activity duration.
  - `TimerState.running`: Active countdown ticking with monotonic verification.
  - `TimerState.paused`: Stopwatch halted; elapsed time frozen down to the millisecond.
  - `TimerState.completed`: Reached zero; fires audio alert and visual warning overlay.

### Real-Time Session Extension (Adding Minutes On-The-Fly)

During live services, speakers or musical ministrations frequently require additional time. The system provides instantaneous live countdown extension without stopping or resetting the active session:

- **One-Click Extension Chips:** `+1m`, `+2m`, `+5m`, `+10m` immediately increase the active countdown.
- **Custom Time Dialog:** `+ Custom...` enables the operator to enter any arbitrary number of minutes (e.g. 3, 7, 15 minutes) with immediate calculation.
- **Dynamic State Support:** Works whether the timer is currently **Running**, **Paused**, **Idle**, or **Completed** (adding time to a completed 00:00:00 timer revives it back to active countdown).
- **Instant Congregation Sync:** Both the operator dashboard and the congregation display window update in real time.

---

## 4. Multi-Window IPC & Multi-Monitor Support

The application uses `desktop_multi_window` and `screen_retriever` to deliver genuine multi-window desktop behavior on Windows:

1. **Sub-Window Native Spawning:** Clicking **START TIMER** or **OPEN DISPLAY** checks if the secondary window is active. If closed, it spawns a native window running a dedicated lightweight entrypoint (`CongregationDisplayApp`).
2. **Unidirectional High-Performance IPC:** State is communicated via `WindowMethodChannel(AppConstants.ipcChannelName)`. The Operator sends immutable snapshots containing:
   - `eventTitle`: Active activity name.
   - `remainingSeconds`: Formatted remaining time.
   - `isWarning` / `isCritical`: Color threshold states.
   - `isPaused`: Paused indicator flag.
   - `progress`: Clamped ratio $(0.0 \dots 1.0)$.
3. **Monitor Discovery & Targeting:** The `DisplayControlBar` queries all attached physical screens. The operator can choose the target monitor (e.g., Secondary Projector) and click **FULLSCREEN [F11]** to lock the display into borderless presentation mode without stealing focus from the operator dashboard.

---

## 5. Offline Data Persistence & Corruption Quarantine

Live chapel venues frequently suffer from unreliable Wi-Fi or zero internet connectivity. The entire data layer is **100% offline**:

- **Location:** Stored locally in `%APPDATA%\MTUChapelTimer\chapel_timer_data.json`.
- **Atomic Two-Stage Commits:** All writes first stream to a temporary sibling file (`chapel_timer_data.json.tmp`). Once flushed and closed, it atomically renames over the active file. A system crash or abrupt power cut mid-write *never* corrupts the database.
- **Automatic Quarantine:** If an unreadable or malformed JSON payload is detected, the storage engine does not crash. It automatically quarantines the corrupted file (`chapel_timer_data_corrupt_[timestamp].json`) for forensics, and transparently initializes a clean default Sunday Chapel Service template.
- **Debounced Autosave:** Operator notes typed during a live service are debounced by 500ms and written in the background.

---

## 6. Operator Keyboard Shortcuts & Focus Safety

Rapid control without reaching for the mouse is essential during live events:

| Key Binding | Action | Operational Behavior |
|:---:|:---|:---|
| <kbd>Space</kbd> | **Start / Pause / Resume** | Toggles countdown playback immediately. |
| <kbd>R</kbd> | **Reset Timer** | Prompts for confirmation if running; restores original duration if paused. |
| <kbd>N</kbd> | **Next Event** | Concludes current activity; moves to next activity in timeline. |
| <kbd>P</kbd> | **Previous Event** | Steps back to the previous activity. |
| <kbd>F11</kbd> | **Toggle Fullscreen** | Switches congregation window between windowed and borderless fullscreen. |

### Text-Input Isolation Protection
When the operator is typing in a notes field, activity title dialog, or search box, the global shortcut listener **automatically suspends itself**. Pressing the spacebar while writing notes enters a space character rather than pausing the congregation countdown.

---

## 7. Verification & Automated Test Suite

The system includes a 30-test automated verification suite covering domain models, time formatting, drift-free timing, atomic persistence, and widget rendering.

```
test/
├── unit/
│   ├── models_test.dart            # Serialization, progress clamping, metrics (4 tests)
│   ├── persistence_test.dart       # CRUD, seeding, corruption recovery (5 tests)
│   ├── time_formatter_test.dart    # Natural token parsing & formatting (4 tests)
│   └── timer_engine_test.dart      # Monotonic accuracy, transitions, thresholds (9 tests)
└── widget/
    ├── active_timer_card_test.dart # Hero timer, buttons, safety dialogs (3 tests)
    ├── congregation_display_test.dart # Privacy audit & public UI visibility (3 tests)
    └── widget_test.dart            # Full dashboard smoke test & autosave (2 tests)
```

### Running Tests and Analysis

```bash
# Run all 30 automated tests
flutter test

# Run static analysis (0 warnings, 0 errors)
flutter analyze
```

---

## 8. Host Build & Execution Instructions

### Prerequisites
- **Flutter SDK:** Version 3.44+ (tested on Dart 3.12+).
- **Operating System:** Windows 10/11 (64-bit).
- **C++ Build Tools:** Visual Studio 2022/2026 with the **"Desktop development with C++"** workload.

> [!NOTE]
> If `flutter doctor` displays:
> `[!] Visual Studio - develop Windows apps: The current Visual Studio installation is incomplete.`
> Open the **Visual Studio Installer** on your Windows PC, select your installed version, and click **Resume** or **Repair** for the **Desktop development with C++** component.

### Running the Application

```powershell
# Navigate into the project directory
cd mtu_chapel_timer

# Install dependencies
flutter pub get

# Run natively on Windows Desktop
flutter run -d windows
```

### Packaging a Production Release

```powershell
# Compile optimized native Windows binary
flutter build windows --release
```
The compiled, standalone portable release executable is located at:
`mtu_chapel_timer\build\windows\x64\runner\Release\mtu_chapel_timer.exe`

---

## 9. Live Service Operator Checklist (QA Run-Sheet)

Prior to starting any chapel service or assembly:

1. [ ] **Monitor Verification:** Connect projector/external HDMI cable. Open *Display & Settings* and verify that the external screen appears in the monitor dropdown.
2. [ ] **Load Programme:** Select the desired programme template from *Programmes* or create a new order of service.
3. [ ] **Pre-Service Notes Review:** Verify that prayer points, speaker names, and hymn numbers are noted in the private *Activity Notes* panel.
4. [ ] **Congregation Display Test:** Click **OPEN DISPLAY** and move the window to the projector screen. Press <kbd>F11</kbd> for fullscreen. Confirm the congregation display shows only the title and timer, with zero notes visible.
5. [ ] **Audio Chime Check:** Verify audio alerts are toggled on in settings if an audible signal is desired when an activity ends.
6. [ ] **Commence Service:** Highlight the first event (*Opening Prayer*) and press <kbd>Space</kbd> or click **START TIMER**.
