# Minuteva

> **Platform:** Android (Flutter)  
> **Version:** `v1.0.0`  
> **Architecture:** Clean feature-based folder structure  
> **Status:** In Progress

---

## Description

**Minuteva** is a Flutter Android app for managing community meeting minutes, decisions, and follow-up action items. Built with a clean feature-based architecture and Material 3 (blue & teal palette, light & dark modes), it helps community Secretaries record and publish structured minutes while Members search past records, view upcoming meetings, and check off assigned action items.

---

## Key Features

- **Material 3 Theme & Accessibility:** Blue (`#1565C0`) and teal (`#00897B`) palette with `Roboto` font, light/dark modes, and large touch targets.
- **Splash & Onboarding:** Branded Minuteva splash screen and 3-step onboarding explaining recording, searching, and tracking minutes.
- **Auth & Role-Based Access:** Sign-up, login, logout, forgot password, profile editing, and `Secretary` vs `Member` permissions.
- **Meeting Minutes Management:** Create, edit, save as draft, publish as finalized, and delete with confirmation.
- **Search & Category Filtering:** Search by title, summary keyword, venue, or attendee name; filter by `Water`, `Safety`, `Events`, `Finance`, `Maintenance`, and `General`; sorted newest first.
- **Action Items Checklist:** Assign owners and due dates inside each meeting; track and complete tasks across all meetings.
- **Upcoming Meetings Scheduler:** Date-sorted schedule of upcoming meetings (Secretary can add new entries).
- **PDF Export & Offline Ready:** Printable minutes export preview, offline cache banner, reminder service abstraction, and `firestore.rules` for Firebase security.

---

## Documentation

- [Firebase Setup Guide](FIREBASE_SETUP.md)
- [Testing & Verification Checklist](TESTING_CHECKLIST.md)
- [Firestore Security Rules](Source-Code/firestore.rules)

---

## Project Structure

```text
Source-Code/lib/
├── main.dart
├── app.dart
├── core/
│   ├── constants/
│   ├── services/
│   ├── theme/
│   └── widgets/
└── features/
    ├── actions/
    ├── auth/
    ├── dashboard/
    ├── meetings/
    ├── onboarding/
    └── settings/
```

---

## Running Locally

```powershell
cd Source-Code
flutter pub get
flutter analyze
flutter test
flutter run
```
