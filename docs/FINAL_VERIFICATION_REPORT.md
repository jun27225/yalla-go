# Yalla Go – Final verification report

Date: 2026-12-18 · App version 1.1.0 (versionCode 2) · Flutter 3.44.8 / Dart 3.12.2

Three kinds of testing are reported separately below: automated, Android emulator and real phone. Real-phone results list only what the team confirmed.

## 1. Rules of the brief

| Requirement | Status |
|---|---|
| No Google Places API, no external data APIs, no API keys | Met. `data_test.dart` checks that no key, Firebase or network package is present. |
| No Firebase, cloud database, login, billing or paid service | Met |
| Core features work offline | Met. The full-journey widget test counts network attempts: 0. |
| Only Google Maps links, dialer and native share leave the app | Met (public Maps URLs, `tel:`, share_plus) |
| Nothing invented | Met. Ratings and prices are empty and the app says so. Places that could not be found were left out. |
| Only licensed images, credited, illustrative ones labelled | Met. 20 images from Wikimedia Commons (CC0 / CC BY / CC BY-SA) and 1 illustrative photo labelled "Illustrative photo". |
| Outdated APK with fictional data not distributed | Met. Only `YallaGo_Final.apk` is delivered. |
| No push to GitHub | Met. Nothing was committed or pushed. |

## 2. Features and changed files

All 12 screens, the bottom navigation, the colour palette, both themes and onboarding were kept. Main changes:

| Area | Files |
|---|---|
| Real data (OpenStreetMap, Wikimedia Commons, official menu) | `assets/data/places.json`, `assets/data/cities.json`, `assets/images/**` |
| Model: optional rating, price, hours, menu, photo credits, sources, verification dates | `lib/models/place.dart`, `lib/models/city.dart`, `lib/models/place_filter.dart` |
| Honest UI for missing data ("No verified rating yet", "Prices not verified yet", "Menu not added yet", "No licensed photo yet", "Illustrative photo") | `lib/screens/place_details_screen.dart`, `lib/screens/menu_screen.dart`, `lib/screens/home_screen.dart`, `lib/widgets/place_cards.dart`, `lib/widgets/common.dart`, `lib/widgets/filter_sheet.dart`, `lib/providers/places_provider.dart` |
| Links: Google Maps, directions, in-app browser fallback, dialer (never calls), share text | `lib/screens/place_details_screen.dart`, `android/app/src/main/AndroidManifest.xml` (`<queries>`) |
| Branding: launcher icon (adaptive) and native splash | `assets/branding/*`, `pubspec.yaml`, generated `android/app/src/main/res/**` and iOS assets, `lib/widgets/brand_logo.dart` |
| Data validation and spreadsheet tools | `lib/data/data_validator.dart`, `tool/validate_data.dart`, `tool/data_csv.dart` |
| Documentation | `README.md`, `docs/DATA_ENTRY_GUIDE.md`, `docs/DATA_SOURCES.md`, `docs/IMAGE_SOURCES.md`, `docs/example_place.json`, `docs/screenshots/*`, this report |
| Tests | `test/*.dart` (117 tests) |

Bugs fixed:

- The city was repeated in the Details address.
- The share and favorite circles disappeared over a cream header.
- The splash status bar had the wrong contrast.
- The Undo SnackBar never closed: a Flutter 3.29+ change, fixed with `persist: false`.
- Dark-mode Home showed dark status-bar icons after the splash: fixed with a theme-aware default in `lib/main.dart`.
- The splash logo had a dark dot.

## 3. Places

| City | Restaurants | Cafés | Total |
|---|---|---|---|
| Cairo | 5 | 5 | 10 |
| Alexandria | 5 | 5 | 10 |
| Giza | 5 | 5 | 10 |
| Mansoura | 5 | 1 | 6 |
| Hurghada | 5 | 5 | 10 |
| Sharm El Sheikh | 5 | 2 | 7 |
| **Total** | **30** | **23** | **53 of 60** |

Missing: 4 cafés in Mansoura and 3 in Sharm El Sheikh. Not enough verifiable cafés were found in open data, so none were invented.

## 4. Data coverage (53 places)

| Field | Places | Note |
|---|---|---|
| Name, address, coordinates, OSM reference | 53 | OpenStreetMap, ODbL, read on 2026-12-18 |
| Arabic name | 18 | |
| Opening hours | 31 | Missing for 22 (Cairo 3, Alexandria 6, Giza 3, Mansoura 5, Sharm 5) |
| Phone | 29 | |
| Website | 22 | |
| Link to official menu | 6 | |
| Full in-app menu | 1 | Seashell, Hurghada: 298 items, prices in EGP from its official digital menu (15 items with no published price left out) |
| Verified rating | 0 | Must be collected by hand with source and date |
| Price level / average price | 0 | Must be collected by hand |
| Real photo of the place | 7 | Cairo and Alexandria only |
| Illustrative photo only | 1 | El Baghl El Kobra, Mansoura. Labelled in the app. |
| No photo (placeholder) | 45 | |

City photos: 6 of 6. Sources and licences: `docs/DATA_SOURCES.md` and `docs/IMAGE_SOURCES.md`.

**None of the 53 places has been checked on site.** `07_Location_Verification_Checklist.pdf` lists them all for the team.

## 5. Automated results (final code)

| Command | Result |
|---|---|
| `dart run tool/validate_data.dart` | All checks passed |
| `flutter analyze` | No issues found |
| `flutter test` | 117 / 117 passed |
| `flutter build apk --release` | Built, 57.8 MB |

The clean GitHub copy was also checked on its own (`pub get`, `analyze`, `test`, validator) in a separate folder.

## 6. Android emulator results

Device: Android Emulator `sdk_gphone64_x86_64`, Android 15 (API 35), 1080 × 2400, 420 dpi. Release APK 1.1.0.

Passed:

- Fresh install: native splash, Flutter splash and the three onboarding pages.
- Home, Cities (counts correct), Explore (Alexandria: 10 places), search in English, the filter sheet.
- Groppi details:
  - The address no longer repeats the city.
  - Hours, "Prices not verified yet", "No verified rating yet" and Sources are shown.
  - The share and favorite circles stay visible after scrolling.
- Share sheet text.
- Call: the dialer opened with the number filled in, and no call was placed (telecom reported 0 calls).
- The Google Maps app opened at the place's coordinates.
- Seashell menu, Abou El Sid "Open official menu", El Baghl "Illustrative photo".
- Favorites:
  - Swipe to remove, then Undo.
  - The Undo bar closes on its own (checked after the fix).
  - The empty state, and its "Explore places" button.
- Profile:
  - Name change.
  - Counters.
  - Visited list.
- Dark mode on every tab, with readable status-bar icons (checked after the fix).
- Force-stop and relaunch: name, theme, favorites, visited and recently viewed were kept.
- Back from another tab returns to Home.

Partly checked: Directions opened the Maps app, but the emulator has no location, so the route itself was not checked.

Not checked by hand: choosing a profile photo on the emulator. This is covered only by the automated test.

Screenshots 00–10 come from the build installed just before the last two fixes. Those fixes changed only the Favorites empty-state text and the dark-mode status bar, so these screens look the same as in the final APK. Screenshots 11–18 and the demo video come from the final APK.

## 7. Real-phone results

The team tested the final APK on a real Android phone and confirmed:

| Test | Result |
|---|---|
| Browsing with no internet connection | Pass |
| Favorites | Pass |
| Place details | Pass |
| Menus | Pass |
| Opening Google Maps | Pass |

Recorded exactly as the team reported it. Phone model and Android version were not given; fill them in on the checklist.

Not yet confirmed on a real phone: onboarding, search in Arabic, the exact Maps pin, directions, calling, sharing, the official-menu link, profile photo (gallery and camera), Undo bar, dark mode, data kept after closing the app or rebooting, large font size, scrolling performance. These are listed unticked in `06_Manual_Testing_Checklist.pdf`, section 3b.

## 8. Final APK

| | |
|---|---|
| File | `YallaGo_Team_Package/01_APK/YallaGo_Final.apk` |
| Size | 60,593,340 bytes (57.8 MB) |
| Built | 2026-12-18 |
| Version | 1.1.0 (versionCode 2), package `com.yallago.yalla_go` |
| Android | min API 24 (Android 7.0), target API 36 |
| SHA-256 | `0ebf811e50bd6d1be5414d255d03a0286cea054f25856e6fbeef5b0b4608dd17` |
| Signing | Flutter **debug key** (CN=Android Debug), APK Signature Scheme v2, verified with `apksigner` |

The debug key is fine for installing on phones for university testing and the viva. It **cannot be uploaded to Google Play**, which needs your own release keystore. Keep that keystore out of Git.

Install: copy the APK to the phone, open it, allow "Install unknown apps" if asked, then tap Install. Uninstall any older Yalla Go first.

## 9. Deliverables

| | Path |
|---|---|
| Team package | `Yalla Go Final Delivery/YallaGo_Team_Package/` |
| GitHub-ready copy (empty local git repository, nothing committed or pushed) | `Yalla Go Final Delivery/YallaGo_GitHub_Ready/yalla_go/` |

The team package holds:

- `01_APK`
- `02_Source_Code` (clean)
- `03_Arabic_Guides`: 7 PDFs plus their HTML sources
- `04_Data`: CSV, JSON and source documents
- `05_Screenshots`: 28 screenshots, light and dark
- `06_Demo_Video`: two parts, 175 s and 161 s, recorded on the emulator
- This report

The clean copies leave out `build/`, `.dart_tool/`, `.idea/`, `*.iml`, `android/local.properties`, `.gradle`, APKs, keystores and `data_entry/`.

## 10. Remaining issues and what the team must provide

1. **7 more cafés**: 4 in Mansoura and 3 in Sharm El Sheikh, each with a real address and exact coordinates.
2. **Ratings and price levels**, if wanted: read by hand, each with its source and date.
3. **More menus**: copied from each place's own menu, with source and date.
4. **Photos**: your own, or freely licensed, with author and licence.
5. **Location check**: confirm the 53 places, especially the 22 without opening hours, using the location checklist.
6. **Real-phone test**: finish section 3b of the testing checklist and add the phone model and Android version.
7. **Demo video**: two emulator recordings. Watch them before submitting; I could not play them back here (no H.264 decoder available).
8. **iOS**: not built or tested (needs a Mac).
9. **Play Store**: needs release signing.
10. `.gitignore` ignores `data_entry/`. The spreadsheets are generated; the team package has copies in `04_Data`.
11. **About dialog**: shows version 1.0.0 instead of 1.1.0, and the six city photos (CC BY / CC BY-SA) are credited only in `docs/IMAGE_SOURCES.md`, not inside the app. Place photos are credited in the app.
