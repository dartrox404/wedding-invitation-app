 <div align="center">

# 💍 Wedding Invitation App

### A Celebration of Love, Elegantly Designed.

An animated and interactive digital wedding invitation built with Flutter. Experience a beautiful entrance, elegant animations, a live countdown, wedding details, and an interactive RSVP experience.

<br/>

[![Flutter](https://img.shields.io/badge/Flutter-Framework-02569B?style=for-the-badge&logo=flutter&logoColor=white)](https://flutter.dev/)
[![Dart](https://img.shields.io/badge/Dart-Language-0175C2?style=for-the-badge&logo=dart&logoColor=white)](https://dart.dev/)
[![Platform](https://img.shields.io/badge/Platform-Android-3DDC84?style=for-the-badge&logo=android&logoColor=white)](https://developer.android.com/)
[![License](https://img.shields.io/badge/License-Not%20Specified-lightgrey?style=for-the-badge)](#)

[![GitHub Stars](https://img.shields.io/github/stars/dartrox404/wedding-invitation-app?style=social)](https://github.com/dartrox404/wedding-invitation-app/stargazers)
[![GitHub Forks](https://img.shields.io/github/forks/dartrox404/wedding-invitation-app?style=social)](https://github.com/dartrox404/wedding-invitation-app/network/members)

<br/>

**[Explore Repository](https://github.com/dartrox404/wedding-invitation-app) · [Report Bug](https://github.com/dartrox404/wedding-invitation-app/issues)**

</div>

---

## ✨ About The Project

Wedding Invitation App is a Flutter-based digital wedding invitation designed to make a special celebration feel memorable from the very first interaction.

Instead of a traditional static invitation, this app creates an immersive experience with animated opening doors, elegant typography, golden accents, and interactive invitation sections.

Every detail is designed around a luxurious wedding aesthetic, combining deep plum backgrounds with beautiful gold elements.

## 🌟 Features

| Feature                  | Description                                                         |
| ------------------------ | ------------------------------------------------------------------- |
| 🚪 Animated Entrance     | Interactive double doors with 3D rotation animation.                |
| ✨ Golden Glow           | Beautiful light effects during the door-opening experience.         |
| 💌 Digital Invitation    | Elegant wedding invitation with personalized names and details.     |
| ⏳ Live Countdown        | Real-time countdown showing days, hours, minutes and seconds.       |
| 🎉 Event Details         | Dedicated ceremony and reception information cards.                 |
| 🖼️ Photo Gallery         | Horizontally scrollable wedding gallery with graceful placeholders. |
| 💖 Interactive RSVP      | Accept or decline invitation through an interactive bottom sheet.   |
| 🎬 Scroll Animations     | Smooth fade and slide animations as sections become visible.        |
| 🎵 Ambient Music         | Synthesized background music with looping playback.                 |
| 🔔 Door Sound Effects    | Door creak and golden bell chime synthesized in memory.             |
| 📳 Haptic Feedback       | Contextual vibrations for interactive elements.                     |
| ⚙️ Persisted Preferences | Music, haptics and countdown settings survive app restarts.         |
| 🎨 Premium UI            | Custom plum, burgundy, rose and gold color palette.                 |

---

## 🔔 Phase 2 — Audio, Haptics & Preferences

<details open>
<summary><strong>✨ Phase 2.1 – 2.5: Implementation Details</strong></summary>

### What was added

| #   | Feature                                                           | File                                               |
| --- | ----------------------------------------------------------------- | -------------------------------------------------- |
| 2.1 | Ambient background music (loops when invitation opens)            | `audio_service.dart`                               |
| 2.2 | Door creak SFX + golden bell chime on open                        | `audio_service.dart` + `wav_synth.dart`            |
| 2.3 | Haptic feedback on every interaction (door, cards, buttons, RSVP) | `haptic_service.dart`                              |
| 2.4 | Opt-in countdown tick haptic (off by default)                     | `haptic_service.dart` + `_CountdownState`          |
| 2.5 | Persisted settings (music / haptics / countdown ticks)            | `preferences_service.dart` + `settings_sheet.dart` |

### 🎵 Audio — Zero Files Required

All three sounds (**ambient pad**, **door creak**, **golden bell chime**) are synthesized in-memory at app startup as real WAV bytes and played via `audioplayers`'s `BytesSource`.

No downloads, no assets, no internet required.

### 🎧 Optional: Use Real Audio Files

To replace the synthesized sounds with your own recordings:

1. Create `assets/audio/`.
2. Add files:
   - `ambient_pad.wav` (or `.mp3` — rename accordingly)
   - `door_chime.wav`
   - `door_creak.wav`
3. Uncomment the `assets:` section in `pubspec.yaml`.
4. Run `flutter pub get`.
5. If using `.mp3`, update the three `_warm(...)` paths in `audio_service.dart`.

The app will load assets first and fall back to synthesis if any file is missing.

### 🧪 How to Test Phase 2

1. Launch the app → doors appear silently.
2. **Tap the door** → feel a heavy haptic + hear the creak.
3. Doors finish opening → feel a medium haptic + hear the golden chime.
4. Invitation loads → ambient pad begins looping.
5. Tap the **⚙ settings icon** (top-right) → preferences sheet opens.
6. Toggle **Ambient Music** off → music stops immediately.
7. Toggle **Haptic Feedback** off → feel no haptics on any interaction.
8. Toggle **Countdown Ticks** on → feel a light tap every second.
9. Kill and relaunch → all toggles are preserved.

</details>

---

## 🛠️ Tech Stack

- **Framework:** Flutter
- **Programming Language:** Dart
- **UI:** Material-based widgets
- **Animations:** Flutter AnimationController, Tween, CurvedAnimation, AnimatedBuilder
- **State Management:** StatefulWidget and ValueNotifier
- **Audio:** audioplayers, in-memory WAV synthesis
- **Haptics:** Flutter HapticFeedback
- **Local Persistence:** SharedPreferences
- **Scrolling:** SingleChildScrollView and ScrollController

## 📱 App Screenshots

<div align="center">

<!-- Add your screenshots inside a screenshots/ folder -->

|               Animated Entrance                |                 Wedding Invitation                 |
| :--------------------------------------------: | :------------------------------------------------: |
| <!-- ![Entrance](screenshots/entrance.png) --> | <!-- ![Invitation](screenshots/invitation.png) --> |
|          _Interactive opening doors_           |            _Elegant invitation screen_             |

|                    Countdown                     |            RSVP Experience             |
| :----------------------------------------------: | :------------------------------------: |
| <!-- ![Countdown](screenshots/countdown.png) --> | <!-- ![RSVP](screenshots/rsvp.png) --> |
|             _Live wedding countdown_             |        _Interactive RSVP sheet_        |

</div>

> Screenshots will be added soon.

## 🎨 Design System

The application uses a luxurious dark wedding-inspired theme.

| Color      | Hex Code  | Purpose               |
| ---------- | --------- | --------------------- |
| Plum       | `#1A0511` | Main background       |
| Dark Plum  | `#10030A` | Deep background       |
| Wine       | `#3B0C22` | Accent background     |
| Light Wine | `#5A1233` | Secondary accent      |
| Gold       | `#D4AF37` | Primary highlights    |
| Light Gold | `#F5E1A4` | Gradients and details |
| Rose       | `#E8C7A0` | Secondary typography  |
| Cream      | `#F7F1E8` | Main text             |

## 📂 Project Structure

```text
lib/
├── app/
│   ├── app.dart
│   └── colors.dart
│
├── features/
│   └── home/
│       ├── presentation/
│       │   ├── door_screen.dart
│       │   └── invitation_screen.dart
│       │
│       └── widgets/
│           └── reveal.dart
│
android/
test/
pubspec.yaml
README.md
```

### Architecture Overview

- `app/` — Application configuration and shared theme colors.
- `features/home/presentation/` — Main application screens and invitation experience.
- `features/home/widgets/` — Reusable animated UI components.
- `main.dart` — Application entry point.

## 🚀 Getting Started

Follow these steps to run the project locally.

### Prerequisites

Make sure you have installed:

- [Flutter SDK](https://docs.flutter.dev/get-started/install)
- [Dart SDK](https://dart.dev/get-dart)
- [Android Studio](https://developer.android.com/studio) or VS Code
- An Android emulator or physical device

### 1. Clone the Repository

```bash
git clone https://github.com/dartrox404/wedding-invitation-app.git
```

### 2. Navigate to Project

```bash
cd wedding-invitation-app
```

### 3. Install Dependencies

```bash
flutter pub get
```

### 4. Run the Application

```bash
flutter run
```

## ⚙️ Customization

You can personalize the invitation by modifying the relevant values in:

- `lib/features/home/presentation/invitation_screen.dart` — Names, event details, countdown date, gallery and RSVP text.
- `lib/app/colors.dart` — Application color palette.
- `lib/features/home/presentation/door_screen.dart` — Door animations and entrance experience.

**Note:** The current project includes sample wedding information. Update names, dates, venue details and other content before using it for a real event.

## 🗺️ Future Improvements

- [ ] Add customizable wedding invitation details.
- [ ] Add real wedding photos and image management.
- [ ] Connect RSVP responses to a backend.
- [ ] Add Google Maps integration for venue directions.
- [ ] Add invitation sharing functionality.
- [ ] Add support for multiple wedding themes.
- [ ] Improve accessibility and responsive layouts.

## 🤝 Contributing

Contributions, ideas and suggestions are welcome!

1. Fork this repository.
2. Create a feature branch.
3. Commit your changes.
4. Push your branch.
5. Open a Pull Request.

## 👨‍💻 Author

<div align="center">

### Arslan Javed

Flutter Developer | Aspiring Software Engineer

[![GitHub](https://img.shields.io/badge/GitHub-dartrox404-181717?style=for-the-badge&logo=github)](https://github.com/dartrox404)
[![LinkedIn](https://img.shields.io/badge/LinkedIn-Arslan%20Javed-0A66C2?style=for-the-badge&logo=linkedin)](https://www.linkedin.com/in/arslan-javed-060aaa35b/)

</div>

---

<div align="center">

### Made with ❤️ and Flutter

**If you like this project, consider giving it a ⭐ on GitHub!**

[⬆ Back to Top](#-wedding-invitation-app)

</div>
