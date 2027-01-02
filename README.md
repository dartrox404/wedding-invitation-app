# 💍 Wedding Invitation App

A premium, animated digital wedding invitation app built with **Flutter**. It opens with an immersive 3D door animation, reveals a beautiful wedding invitation with a live countdown, and lets guests explore memories, view photos, and RSVP.

The experience combines elegant typography, cinematic animations, golden visual effects, ambient audio, haptic feedback, and persistent user preferences.

![Flutter](https://img.shields.io/badge/Flutter-3.10%2B-blue?logo=flutter)
![Dart](https://img.shields.io/badge/Dart-3.0%2B-blue?logo=dart)
![License](https://img.shields.io/badge/License-MIT-green)
![Phase](https://img.shields.io/badge/Phase-2%20Complete-gold)
![Platform](https://img.shields.io/badge/Platform-Android-success?logo=android)

[View Repository](https://github.com/dartrox404/wedding-invitation-app) · [Report an Issue](https://github.com/dartrox404/wedding-invitation-app/issues)

---

## ✨ Features

### Phase 1 — Wedding Invitation Experience

#### 🚪 Door Intro

- Two **3D-rotating door panels** using `Matrix4` and perspective.
- **Breathing golden light** that pulses behind the door.
- **Particle burst** of gold sparks when the door opens.
- **Hero transition** — the `A & M` monogram flies from the door to the header.
- **Cinematic page transition** using fade and scale animations.

#### 💛 Invitation Screen

- **Live countdown** displaying days, hours, minutes, and seconds with animated digit flips.
- **Falling rose petals and golden confetti** using a custom particle system.
- **Ambient floating sparkles** for visual depth.
- **Background parallax** — gradients scroll at 35% speed.
- **Shimmering gold gradient sweep** on the couple's names.
- **3D flip photo cards** — tap to reveal the story behind each photo.
- **Curved scroll timeline** with a golden rail that draws itself as you scroll.
- **RSVP bottom sheet** with accept/decline feedback.
- **Full-screen photo viewer** with pinch-to-zoom support.

#### 🎬 Animation Techniques

| Effect            | Implementation                          |
| ----------------- | --------------------------------------- |
| 3D door rotation  | `Matrix4.rotateY` + perspective         |
| Particle burst    | `CustomPainter` radial sparks           |
| Petals / confetti | `CustomPainter` + `AnimationController` |
| Sparkles          | `CustomPainter` + `MaskFilter.blur`     |
| Gold sweep        | Looping `ShaderMask` + `LinearGradient` |
| 3D flip card      | `Matrix4.rotateY` + `Transform`         |
| Hero monogram     | `Hero` + `flightShuttleBuilder`         |
| Scroll timeline   | `CustomPainter` + `ScrollController`    |
| Scroll reveal     | Custom `Reveal` widget                  |
| Page transition   | `PageRouteBuilder` (fade + scale)       |

---

### Phase 2 — Audio, Haptics & Preferences

Phase 2 adds sound effects, ambient background music, tactile feedback, and persistent settings to make the invitation experience more immersive.

#### 🔔 What Was Added

| #   | Feature                          | Implementation                                     |
| --- | -------------------------------- | -------------------------------------------------- |
| 2.1 | Ambient background music         | `audio_service.dart`                               |
| 2.2 | Door creak and golden bell chime | `audio_service.dart` + `wav_synth.dart`            |
| 2.3 | Haptic feedback on interactions  | `haptic_service.dart`                              |
| 2.4 | Optional countdown tick haptic   | `haptic_service.dart` + `_CountdownState`          |
| 2.5 | Persistent user preferences      | `preferences_service.dart` + `settings_sheet.dart` |

#### 🎵 Audio — No Audio Files Required

All three sounds are synthesized in memory as real WAV audio bytes and played using `audioplayers` and `BytesSource`.

- Ambient pad music.
- Door creak sound.
- Golden bell chime.

**No downloads, external audio assets, or internet connection are required** for the synthesized sounds.

The audio service also supports loading real audio assets first, with automatic synthesis fallback when an asset is missing.

#### 📳 Haptic Feedback

Haptic feedback makes interactions feel more natural and responsive.

The app includes seven haptic patterns:

- `doorTap`
- `doorOpened`
- `selection`
- `light`
- `success`
- `declined`
- `countdownTick`

Haptics are connected to the door interaction, flip cards, photo viewer, RSVP actions, and other interactive elements.

#### ⚙️ Persistent Settings

A settings sheet allows users to control their experience.

| Setting         | Default | Description                               |
| --------------- | ------- | ----------------------------------------- |
| Ambient Music   | On      | Enable or disable background music        |
| Haptic Feedback | On      | Enable or disable interaction haptics     |
| Countdown Ticks | Off     | Enable or disable countdown tick feedback |

Preferences are stored using `SharedPreferences` and remain saved after the app is closed and reopened.

#### 🎧 Optional: Use Real Audio Files

You can replace synthesized sounds with your own audio files.

1. Create an `assets/audio/` directory.
2. Add the following files:
   - `ambient_pad.wav` (or `.mp3`)
   - `door_chime.wav`
   - `door_creak.wav`

3. Uncomment the `assets:` section in `pubspec.yaml`.
4. Run `flutter pub get`.
5. If using MP3 files, update the corresponding `_warm(...)` asset paths in `audio_service.dart`.

The audio service will load available assets first and fall back to synthesized audio if a file is missing.

#### 🧪 How to Test Phase 2

1. Launch the app — the doors appear silently.
2. Tap a door — feel the haptic feedback and hear the creak.
3. Wait for the doors to open — feel another haptic and hear the golden chime.
4. When the invitation loads, ambient music begins looping.
5. Open the settings icon in the top-right corner.
6. Disable Ambient Music — the music stops immediately.
7. Disable Haptic Feedback — interaction haptics stop.
8. Enable Countdown Ticks — a light haptic plays when the countdown seconds change.
9. Close and relaunch the app — your preferences remain saved.

---

## 🛠️ Tech Stack

| Technology              | Purpose                                        |
| ----------------------- | ---------------------------------------------- |
| Flutter                 | Cross-platform UI framework                    |
| Dart                    | Application programming language               |
| Material Widgets        | UI components                                  |
| AnimationController     | Animation management                           |
| Tween / CurvedAnimation | Smooth animation transitions                   |
| CustomPainter           | Particles, sparkles, petals and visual effects |
| Matrix4                 | 3D transformations                             |
| Hero                    | Shared-element transitions                     |
| ScrollController        | Scroll-driven effects                          |
| audioplayers            | Audio playback                                 |
| SharedPreferences       | Persistent user settings                       |
| Custom WAV synthesis    | In-memory audio generation                     |
| Haptic feedback         | Tactile interaction feedback                   |

---

## 🎨 Design System

The app uses a luxurious wedding-inspired color palette with deep plum shades, wine tones, warm cream, and elegant gold accents.

| Color      | Hex       | Usage                   |
| ---------- | --------- | ----------------------- |
| Plum       | `#1A0511` | Primary background      |
| Dark Plum  | `#10030A` | Deep background         |
| Wine       | `#3B0C22` | Secondary surfaces      |
| Light Wine | `#5A1233` | Accent surfaces         |
| Gold       | `#D4AF37` | Primary highlights      |
| Light Gold | `#F5E1A4` | Gradient highlights     |
| Rose       | `#E8C7A0` | Soft accents            |
| Cream      | `#F7F1E8` | Text and light surfaces |

---

## 📸 Screenshots

Add your app screenshots inside the `screenshots/` directory and update the paths below.

| Door Intro                              | Invitation                                | Countdown                               | RSVP                          |
| --------------------------------------- | ----------------------------------------- | --------------------------------------- | ----------------------------- |
| ![Door Intro](screenshots/entrance.png) | ![Invitation](screenshots/invitation.png) | ![Countdown](screenshots/countdown.png) | ![RSVP](screenshots/rsvp.png) |

---

## 📁 Project Structure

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
├── main.dart
│
android/
test/
pubspec.yaml
README.md
```

> The structure above shows the main application layout. Add the actual service and widget paths as your project structure evolves.

---

## 🏗️ Architecture Overview

The application is organized around the wedding invitation experience, with separate responsibilities for the entrance animation, invitation screen, reusable widgets, and supporting services.

**Phase 1**

- Door screen handles the entrance animation and transition.
- Invitation screen presents the wedding details and interactive content.
- Custom widgets and painters handle reusable visual effects.

**Phase 2**

- Audio service manages ambient music and sound effects.
- WAV synthesis generates audio when required.
- Haptic service manages interaction feedback.
- Preferences service stores user settings.
- Settings sheet provides controls for the available preferences.

---

## 🚀 Getting Started

### Requirements

- Flutter SDK
- Dart SDK
- Android Studio or VS Code
- Android device or emulator

### Installation

**1. Clone the repository**

```bash
git clone https://github.com/dartrox404/wedding-invitation-app.git
```

**2. Navigate to the project**

```bash
cd wedding-invitation-app
```

**3. Install dependencies**

```bash
flutter pub get
```

**4. Run the application**

```bash
flutter run
```

### Build APK

```bash
flutter build apk --release
```

---

## 📦 Dependencies

Phase 1 focuses on custom Flutter animations and UI implementation. Phase 2 introduces packages for audio playback and persistent settings.

| Package              | Purpose                |
| -------------------- | ---------------------- |
| `audioplayers`       | Audio playback         |
| `shared_preferences` | Persistent preferences |

Check `pubspec.yaml` for the exact dependency versions used by the project.

---

## 🔧 Customization

You can personalize the invitation by updating:

- **Wedding details:** Update the invitation screen with the couple's names, date, venue, and event information.
- **Color palette:** Modify `colors.dart` to change the visual theme.
- **Door animation:** Customize the door screen and its animation parameters.
- **Photos:** Replace the sample images with your own wedding photos.
- **Audio:** Add your own ambient music, door creak, and chime files.
- **Preferences:** Extend the settings sheet with additional user options.

---

## 🗺️ Future Improvements

- [ ] Customizable wedding invitation details.
- [ ] Real wedding photo gallery.
- [ ] Backend integration for RSVP submissions.
- [ ] Google Maps venue integration.
- [ ] Invitation sharing through WhatsApp and other platforms.
- [ ] Additional themes and color palettes.
- [ ] Accessibility improvements.
- [ ] More audio and animation options.

---

## 🤝 Contributing

Contributions, suggestions, and feature requests are welcome!

1. Fork the repository.
2. Create a feature branch.
3. Commit your changes.
4. Push your branch.
5. Open a Pull Request.

For major changes, please open an issue first to discuss what you would like to change.

---

## 👨‍💻 Author

**Arslan Javed**

- GitHub: [@dartrox404](https://github.com/dartrox404)
- LinkedIn: [Arslan Javed](https://www.linkedin.com/in/arslan-javed-060aaa35b/)

---

## 📄 License

This project is licensed under the MIT License.

---

<p align="center">
  Made with ❤️ and Flutter
  <br/>
  ⭐ If you like this project, consider giving it a star!
</p>
