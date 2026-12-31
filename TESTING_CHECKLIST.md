# Minuteva — Testing & Verification Checklist

Since `flutter` was not available on PATH in the automated environment, run the commands below locally inside `Source-Code/`:

```powershell
cd Source-Code
flutter pub get
flutter analyze
flutter test
flutter run
```

## Manual Feature Test Checklist

- [ ] **Theme (#3):** Blue (`#1565C0`) and teal (`#00897B`) Material 3 palette renders in both light and dark modes with `Roboto` font.
- [ ] **Splash & Onboarding (#4–#5):** Splash displays Minuteva name & icon placeholder, then 3 onboarding slides appear on first launch only.
- [ ] **Auth & Roles (#7–#9):** Sign-up, login, forgot password, and logout work with input validation; Profile screen shows name, community, role, and edit dialog.
- [ ] **Role Permissions (#8):** `Secretary` sees **New Minutes**, **Edit**, **Delete**, and **Schedule** controls; `Member` has read-only minutes access and can check off action items.
- [ ] **Dashboard (#10):** Shows stats (Meetings, Finalized, Open Actions), recent minutes, and quick-create CTA.
- [ ] **Minutes CRUD (#11–#15):** Create, view, edit, save as draft, publish as finalized, and delete with confirmation dialog.
- [ ] **Search & Filters (#16–#17):** Search by title, summary keyword, venue, or attendee; filter by `Water`, `Safety`, `Events`, `Finance`, `Maintenance`, `General`; sorted newest first.
- [ ] **Action Items (#18–#19):** Add owner, due date, and status inside a meeting; mark done in the cross-meeting checklist screen.
- [ ] **Upcoming Meetings (#20):** Scheduled meetings appear in ascending date order.
- [ ] **Export (#22):** PDF export preview dialog opens from `MeetingDetailScreen` and formats all sections cleanly.
- [ ] **Sample Data (#23):** Three `[Sample]` meetings appear on first launch.
- [ ] **Offline Banner (#25):** `OfflineBanner` displays cleanly when offline mode is active.
- [ ] **Firestore Security Rules (#26):** Paste `Source-Code/firestore.rules` into Firebase Console and verify with the Rules Playground.
