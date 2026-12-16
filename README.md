# Notice 101

A single-screen, bilingual (English & Bangla) student notice board built with Flutter. Designed to be calm, clear, and scannable—unread notices stand out without relying on color alone, tap-to-expand reveals full details in place and marks items as read optimistically, and failed saves roll back gracefully with a retry action.

---

## 📱 Screenshots & Screen Recording

> **Note:** Replace the placeholder paths below with your actual screenshots and screen recording file inside a `docs/` (or `assets/docs/`) folder before pushing to GitHub.

### 30-Second Screen Recording
- **Demo Video (30s):** [Watch Screen Recording][(docs/demo_recording.mp4)](https://github.com/user-attachments/assets/d9c16406-9cc3-4d89-b108-a52823cfbb14) *(or drag & drop your `.mp4` directly into the GitHub README editor to embed a playable video)*

### Screenshots (Single Device)

| Notices Feed (Light) | Notices Feed (Dark) | Notice Expanded (In-Place) |
| :---: | :---: | :---: |
| ![Notices Light] <img width="1920" height="1080" alt="8" src="https://github.com/user-attachments/assets/d26bd495-803e-418c-b517-8a51b39a44c7" /> |

---

## 🚀 How to Run

### Prerequisites
- **Flutter SDK:** Latest stable (Dart 3)
- **IDE / CLI:** Android Studio, VS Code, or terminal with an Android/iOS emulator or physical device connected

### Steps
1. **Clone the repository:**
   ```bash
   git clone <your-repo-url>
   cd notice_101_app
   ```

2. **Install dependencies:**
   ```bash
   flutter pub get
   ```

3. **Run code generation (Freezed / JSON Serializable):**
   ```bash
   dart run build_runner build
   ```

4. **Run the app:**
   ```bash
   flutter run
   ```

5. **Verify code quality & build APK (optional):**
   ```bash
   dart format .
   flutter analyze
   flutter build apk --release
   ```

### Testing States & Rollback Behavior
- **Loading State:** Launches automatically with a 5-second mock API delay displaying shimmer skeleton placeholders.
- **Save Failure & Rollback:** Tap the **Bug icon** (`Debug fail next save`) in the top-right AppBar, then tap any unread notice or **Mark all read**. The UI updates optimistically, fails on the mock save, rolls the item back to unread, and shows a snackbar with **RETRY**.
- **Language & Theme Switch:** Use the **Translate** and **Sun/Moon** icons in the AppBar to toggle between **English / Bangla** and **Light / Dark** themes on the fly.

---

## 🧠 Key Decisions

- **Feature-First Layered Architecture:** Organized under `lib/features/notices/{data, domain, presentation}` so UI widgets never import data sources directly and business entities remain decoupled from serialization.
- **Dio Interceptor Mock API:** Implemented `NoticesMockApi` using a `Dio` `InterceptorsWrapper` serving `/notices`, `/notices?filter=unread`, `/notices/{id}/read`, and `/notices/read-all`. This keeps network contracts realistic without requiring external servers or API keys.
- **Optimistic UI with Safe Rollback & Double-Tap Protection:** Tapping an unread notice immediately updates local state, decrements the unread badge, and tracks in-flight IDs (`busyIds`) to prevent duplicate requests. If persistence throws, state reverts cleanly to its previous snapshot and surfaces a non-intrusive Retry snackbar.
- **Persistent Read State:** Synchronized in-memory mock state with `SharedPreferences` (`LocalReadStorage`) so read statuses persist across app restarts.
- **Accessible Visual Hierarchy:** Unread notices combine container tint (`#E6F6FA`), border emphasis (`#089182`), bold typography, and a `"New"` pill badge so unread items remain obvious without relying on color alone.
- **Zero Hard-Coded User Strings:** All labels, filter chips, empty views, and error prompts are localized via `easy_localization` (`assets/translations/en.json` and `bn.json`).

---

## ✂️ What Was Cut (Scope Trade-offs)

To ensure the core experience—loading skeletons, optimistic read, rollback, persistence, and localization—was rock-solid within time constraints, the following optional bonus items were intentionally deferred:
- **Swipe-to-Mark Read/Unread with Undo:** Kept interaction focused on single-tap in-place expansion to avoid gesture conflicts with vertical scrolling and pull-to-refresh.
- **Attachment Link Chips:** Focused the card layout on title, timestamp, category badge, and expandable body text for maximum scannability.
- **Dedicated Local JSON Asset File Loader:** Embedded the 12 bilingual mock notices directly inside the Dio mock interceptor so read mutations persist cleanly in memory alongside `SharedPreferences`.

---

## 🔮 What I Would Do With More Time

- **Unit & Widget Test Suite:** Add comprehensive tests for `NoticesController` (optimistic updates, rollback on failure, double-tap guard) and widget tests for all three states (Loading, Empty, Error).
- **Swipe Actions & Attachment Support:** Add dismissible swipe gestures with an Undo snackbar and clickable attachment chips for notices containing external links.
- **Search & Offline Sync Queue:** Introduce keyword search across Bangla/English titles and queue failed mark-as-read actions for automatic background retry when connectivity returns.


