# Local data guide

All content in Yalla Go lives in two JSON files inside the app. There is no server, no API key and no account:

| File | What it holds |
|---|---|
| `assets/data/cities.json` | The 6 cities: id, name, tagline, centre coordinates, photo and photo credit |
| `assets/data/places.json` | Every restaurant and café, with its menu |
| `assets/images/cities/`, `assets/images/places/`, `assets/images/menu/` | Photos (only licensed ones, see `IMAGE_SOURCES.md`) |

A full, commented example of one place is in [`example_place.json`](example_place.json). Every value in it is made up and marked EXAMPLE.

## The golden rules

1. **Never invent anything.** No made-up ratings, prices, hours, phone numbers, menus or coordinates. If you don't know it, leave it empty (`null`). The app then shows "No verified rating yet", "Prices not verified yet" or "Not available yet – check with the place".
2. **Every rating needs its source and date** (`ratingSource`, `ratingCheckedOn`). A rating you read on Google Maps is a *snapshot*, not a live rating. Write it by hand, with the date you read it.
3. **Every photo needs a credit** and must be yours or freely licensed. A photo that only shows the *kind* of food must have `"representative": true`. The app then labels it "Illustrative photo".
4. **Run the validator** before every build: `dart run tool/validate_data.dart`.

## Easiest way: the spreadsheet

```
dart run tool/data_csv.dart export
```

This creates `data_entry/places.csv` (one row per place, already filled with what we have) and `data_entry/menu_items.csv` (one row per menu item). Open them in Excel or Google Sheets and fill the empty cells:

- **rating / reviewCount / ratingSource / ratingCheckedOn**: e.g. `4.4`, `2310`, `Google Maps (read by hand)`, `2026-12-20`.
- **priceLevel**: 1 = Budget (under ~250 EGP per person), 2 = Moderate, 3 = Pricey, 4 = Luxury. **avgPrice**: EGP per person, from a real menu or bill.
- **openingHours**: `Sat–Thu: 9 AM – 11 PM | Fri: 1 PM – 11 PM` (separate rows with `|`).
- **phone**: international format `+20…`, or a 5-digit hotline like `19914`.
- **tags**: separated by `;`, e.g. `Seafood; Grill`.
- **lastVerified**: the date you checked the place, `yyyy-mm-dd`.
- An **empty cell keeps** the current value. Write `-` to **delete** a value.
- Rows that start with `EXAMPLE` are ignored.

Save as **CSV UTF-8** (keeps Arabic), then:

```
dart run tool/data_csv.dart import --dry-run   # shows the changes, writes nothing
dart run tool/data_csv.dart import             # writes places.json if everything is valid
```

The import refuses to save if anything is invalid. For example, it refuses a rating with no source, or coordinates in the wrong city.

## Adding a restaurant or café

1. Find the place on **openstreetmap.org** or check it in person. Copy its exact coordinates: right-click on the map → "Show address", or in Google Maps right-click → the first line is `lat, lng`. Make sure it is the **right branch**.
2. Choose an id: `<city prefix>-<short-name>`, lowercase, only `a-z 0-9 -`. City prefixes: `cai`, `giz`, `alx`, `man`, `hrg`, `ssh`.
3. Add a row to `places.csv` (or an object to `places.json`) with at least: `id, name, cityId, category (restaurant|cafe), address, lat, lng, description`.
4. Fill whatever else you verified, and set `lastVerified` and the source.
5. Run the import, then `flutter run` to look at it.

## Adding a city

1. Add an object to `cities.json`: `id`, `name`, `tagline`, `lat`, `lng` (city centre), `image` and `imageCredit`.
2. Places use the city's `id` in `cityId`. The validator checks that every place lies within 35 km of its city's centre.

## Photos

1. Use your own photos or freely licensed ones (Wikimedia Commons: CC0 / CC BY / CC BY-SA). A photo from Google, Instagram or a restaurant's website is **not** free to reuse.
2. Resize to about **1000 px wide**, JPEG, landscape (4:3 or 16:9). The app crops to fill and rounds the corners itself.
3. Save as `assets/images/places/<place-id>-1.jpg` (`-2`, `-3` for more).
4. In the place: add the path to `images` and a `photoCredits` entry (`path, author, license, sourceUrl, representative`).
5. Add a row to `docs/IMAGE_SOURCES.md`.

## Menus and prices

- Copy menus only from the place's **own** menu: printed, photographed by you, or its official website / QR menu. Write where it came from in `menuSource` and the date in `menuCheckedOn`.
- Write prices in EGP exactly as printed. If the menu says prices exclude tax or service, put that in `menuNote`.
- If an item has no price, leave it out.
- Menu item photos go in `assets/images/menu/` and follow the same licence rules.

## Validating

```
dart run tool/validate_data.dart
```

It checks: unique place and menu ids, required fields, that each `cityId` exists, coordinates inside Egypt and near the city, image files exist and have credits, ratings have a source and date, phone / URL / date formats, positive menu prices. `flutter test` also runs the same checks.
