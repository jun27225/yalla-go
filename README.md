# Yalla Go – Restaurants & Cafés Guide

**Find Your Next Favorite Spot.**

Yalla Go is a Flutter app for finding real restaurants and cafés in six Egyptian cities: Cairo, Giza, Alexandria, Mansoura, Hurghada and Sharm El Sheikh. You can browse by city, search and filter, open a place's details and menu, get directions in Google Maps, share a place, and save favorites.

- **Works offline.** All places, menus, photos and your saved data are bundled or stored on the phone. Only the outside links (Google Maps, directions, a place's website or official menu) need an internet connection.
- **No API keys, no Firebase, no cloud database, no login, no paid services.** The only links that leave the app are to Google Maps (normal public URLs), the phone dialer and the system share sheet.
- **Manually maintained data.** Places, addresses, coordinates, hours and phone numbers come from OpenStreetMap (ODbL). They were checked on the date shown in the app and **may change after that date**. Nothing is invented: when a rating, price or menu has not been verified, the app says so.

### What is in the app

**53 real places** (30 restaurants, 23 cafés), read from OpenStreetMap on 2026-12-18. None of them has been visited to confirm it in person yet.

| City | Restaurants | Cafés |
|---|---|---|
| Cairo | 5 | 5 |
| Alexandria | 5 | 5 |
| Giza | 5 | 5 |
| Mansoura | 5 | 1 |
| Hurghada | 5 | 5 |
| Sharm El Sheikh | 5 | 2 |

| Information | Places that have it |
|---|---|
| Address and map location | 53 |
| Opening hours | 31 |
| Phone number | 29 |
| Website | 22 |
| Full menu with prices inside the app | 1 (Seashell, Hurghada: 298 items) |
| Link to the official online menu only | 5 |
| Photo of the place itself | 7 |
| Illustrative photo, labelled as such | 1 |
| No photo (a placeholder is shown) | 45 |
| Verified rating | 0 |
| Verified price range | 0 |

<p>
<img src="docs/screenshots/05_home.png" width="200" alt="Home">
<img src="docs/screenshots/07_explore.png" width="200" alt="Explore">
<img src="docs/screenshots/09_details.png" width="200" alt="Place details">
<img src="docs/screenshots/10_menu.png" width="200" alt="Menu">
</p>

<p>
<img src="docs/screenshots/11_favorites.png" width="200" alt="Favorites">
<img src="docs/screenshots/12_profile.png" width="200" alt="Profile">
<img src="docs/screenshots/13_home_dark.png" width="200" alt="Home in dark mode">
<img src="docs/screenshots/09d_details_illustrative_photo.png" width="200" alt="Illustrative photo label">
</p>

All screens, in light and dark mode: [`docs/screenshots/`](docs/screenshots/). They were taken on the Android emulator (1080 × 2400).

## Install (Android)

The APK is not stored in this repository. Build it from source (below), or use `YallaGo_Final.apk` from the team's submission package.

1. Copy `YallaGo_Final.apk` to the phone.
2. Open it. If Android asks, allow "Install unknown apps" for your file manager or browser.
3. Tap **Install**, then **Open**.

The APK is signed with the Flutter debug key. That is fine for testing and university demos, but the Play Store needs a release signing key.

## Run from source

Requires Flutter 3.44+ (Dart 3.12+).

```
flutter pub get
dart run tool/validate_data.dart   # check the local data
flutter analyze
flutter test
flutter run                        # on an emulator or a phone
flutter build apk --release        # build/app/outputs/flutter-apk/app-release.apk
```

## Features

| # | Screen | What it does |
|---|---|---|
| 1 | Splash | Logo and tagline, then onboarding (first launch) or Home |
| 2–4 | Onboarding | Three intro pages, shown only once |
| 5 | Home | Greeting, categories, featured cities, recently viewed, featured spots |
| 6 | Cities | The six cities with photo and number of places |
| 7 | Explore | All places, filtered by city / type / tag, with sorting |
| 8 | Search & Filters | Search by name (English or Arabic), district or tag; filter by city and type. Rating and price filters exist, but no place has a verified rating or price yet, so they match nothing for now |
| 9 | Place Details | Photos with credits, verified rating or "No verified rating yet", address, hours, prices, phone (opens the dialer, never calls by itself), website, Google Maps, directions, share, mark as visited, sources |
| 10 | Menu | Menu by category with prices in EGP and their source, or a link to the official menu |
| 11 | Favorites | Saved places; swipe to remove, with Undo |
| 12 | Profile | Name, photo, light / dark theme, visited and recently viewed places |

## Architecture

```
lib/
  main.dart                 app entry: providers and theme mode
  models/                   Place, MenuItem, City, PlaceFilter (search / filter / sort)
  data/places_repository    loads assets/data/*.json from the app bundle
  data/local_storage        SharedPreferences (onboarding, name, photo, theme) + Hive (favorites, visited, recent)
  data/data_validator       checks the JSON data (used by tool/ and by the tests)
  providers/                PlacesProvider, UserProvider, NavigationProvider (Provider package)
  navigation/routes.dart    navigation helpers
  theme/app_theme.dart      colour palette, light and dark themes
  widgets/                  cards, images with placeholder, filter sheet, shared UI
tool/
  validate_data.dart        validates the data before a build
  data_csv.dart             spreadsheet export / import for data entry
assets/
  data/                     cities.json, places.json
  images/                   licensed photos (see docs/IMAGE_SOURCES.md)
  branding/                 logo, launcher icon and splash sources
test/                       unit and widget tests
docs/                       data guide, sources, image credits
```

**Technologies:** Flutter, Dart, Material 3, Provider, Hive, SharedPreferences, url_launcher, share_plus, image_picker, path_provider. Dev only: flutter_launcher_icons, flutter_native_splash.

## Data

- [`docs/DATA_ENTRY_GUIDE.md`](docs/DATA_ENTRY_GUIDE.md) – how to add or update places, photos, menus, ratings and hours (spreadsheet or JSON).
- [`docs/DATA_SOURCES.md`](docs/DATA_SOURCES.md) – where every piece of data comes from, and what is still missing for each place.
- [`docs/IMAGE_SOURCES.md`](docs/IMAGE_SOURCES.md) – author and licence of every photo.

## Credits and licences

- **Place data** © [OpenStreetMap contributors](https://www.openstreetmap.org/copyright), available under the [Open Database License (ODbL) 1.0](https://opendatacommons.org/licenses/odbl/). `assets/data/places.json` is a derived database and is shared under the same licence. Each place shows its OpenStreetMap reference in the app (Details → Sources).
- **Photos**: 20 photos from Wikimedia Commons (CC0, public domain, CC BY 2.0 / 4.0, CC BY-SA 2.0 / 3.0 / 4.0), resized only. The author and licence of each one are listed in [`docs/IMAGE_SOURCES.md`](docs/IMAGE_SOURCES.md). The resized CC BY-SA photos are shared under the same licence as the original.
- **Seashell menu**: copied from the restaurant's own public digital menu on 2026-12-18, with prices exactly as published.
- **Logo, launcher icon and splash**: made for this project (based on Material Icons shapes, Apache License 2.0).

## Known limitations

- 53 of the planned 60 places. Mansoura has 1 café, Sharm El Sheikh has 2: not enough verifiable cafés were found there.
- No ratings or price levels yet. They must be collected by hand with source and date. The app shows "No verified rating yet" and "Prices not verified yet" until then, and the rating and price filters match no places.
- Only one place (Seashell, Hurghada) has a full menu with prices. Five others link to their official online menu.
- Real photos exist for 7 places. One more has an illustrative photo, clearly labelled. The rest show a placeholder.
- Opening hours, phone numbers and websites are as listed on OpenStreetMap on 2026-12-18, and may have changed.
- The About dialog (Profile → About Yalla Go) still shows version 1.0.0; the app is 1.1.0. City photos are credited in `docs/IMAGE_SOURCES.md` but not inside the app.
- Tested with 117 automated tests and by hand on the Android emulator (Android 15, API 35). On a real Android phone the team confirmed offline browsing, favorites, place details, menus and opening Google Maps; other features (calling, sharing, directions, profile photo) have not yet been confirmed on a real phone. iOS was not built or tested.

## Testing

| Kind | Status |
|---|---|
| Automated (`flutter test`) | 117 tests pass: data rules, search / filter / sort, links, every screen at small and large phone sizes in light and dark mode, favorites with Undo, profile photo, persistence, no network use |
| Android emulator (Android 15) | All 12 screens, Maps, directions, dialer, share, swipe-to-remove with Undo, dark mode, and saved data after a restart: checked by hand |
| Real Android phone (by the team) | Confirmed: offline browsing, favorites, place details, menus, opening Google Maps. Not yet confirmed: calling, sharing, directions, profile photo, data kept after restart |

## Team Members

| Name | GitHub |
|---|---|
| Jana Ahmed Fouad | [@jun27225](https://github.com/jun27225) |
| Amira Saad | [@AmiraSaad747](https://github.com/AmiraSaad747) |
| Heba | [@iviy0550](https://github.com/iviy0550) |
