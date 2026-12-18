# Data sources and verification status

_Generated from `assets/data/places.json` on 2026-12-18._

## Where the data comes from

- **Names, locations (coordinates), addresses, opening hours, phone numbers and websites**: [OpenStreetMap](https://www.openstreetmap.org/) contributors, under the [Open Database License (ODbL) 1.0](https://opendatacommons.org/licenses/odbl/). Extracted once with the Overpass API on 2026-12-18 and saved inside the app. The app does **not** call OpenStreetMap or any other service while running. Each place shows its OpenStreetMap reference in the app (Details → Sources), and the link `https://www.openstreetmap.org/<ref>` opens the original entry.
- **Districts**: reverse-geocoded once with OpenStreetMap Nominatim (same licence), then checked by hand.
- **Menu (Seashell, Hurghada only)**: copied from the restaurant's own public digital menu on 2026-12-18. Prices are shown exactly as published, with its note that 14% tax and 12% service are not included. Items without a published price were left out.
- **Selection of places**: chosen by hand from OpenStreetMap entries with enough details. Well-known places were cross-checked with web searches and their official websites (where they exist).
- **Ratings, review counts and price levels**: **none yet**. Google Maps ratings cannot be copied automatically (its terms forbid scraping), and invented values are not allowed. The app shows "No verified rating yet" / "Price not verified". The team can add them by hand with source and date: see `docs/DATA_ENTRY_GUIDE.md`.
- **Photos**: see `docs/IMAGE_SOURCES.md`.

> Information can change after its verification date (shown in the app as "Last checked"). Always confirm opening hours and prices with the place before visiting.

## Counts

| City | Restaurants | Cafés | Total | Target | Missing |
|---|---|---|---|---|---|
| Cairo | 5 | 5 | 10 | 10 | – |
| Alexandria | 5 | 5 | 10 | 10 | – |
| Giza | 5 | 5 | 10 | 10 | – |
| Mansoura | 5 | 1 | 6 | 10 | 4 café(s) |
| Hurghada | 5 | 5 | 10 | 10 | – |
| Sharm El Sheikh | 5 | 2 | 7 | 10 | 3 café(s) |
| **Total** | **30** | **23** | **53** | **60** | **7** |

## Coverage of each field (53 places)

| Field | Places that have it |
|---|---|
| Coordinates + Google Maps link | 53 / 53 |
| Street address | 53 / 53 |
| District | 53 / 53 |
| Opening hours | 31 / 53 |
| Phone | 29 / 53 |
| Website | 22 / 53 |
| Official online menu link | 6 / 53 |
| Menu items with prices inside the app | 1 / 53 |
| Real photo of the place | 7 / 53 |
| Illustrative photo only | 1 / 53 |
| Verified rating | 0 / 53 |
| Price level / average price | 0 / 53 |

## Every place

✔ = present · – = missing. "OSM" opens the original OpenStreetMap entry.

| # | id | Name | City | Type | OSM | Hours | Phone | Web | Menu | Photos | Rating | Price |
|---|---|---|---|---|---|---|---|---|---|---|---|---|
| 1 | `cai-abou-el-sid` | Abou El Sid | Cairo | Restaurant | [node/3796625093](https://www.openstreetmap.org/node/3796625093) | ✔ | ✔ | ✔ | link | – | – | – |
| 2 | `cai-felfela` | Felfela | Cairo | Restaurant | [node/2789855480](https://www.openstreetmap.org/node/2789855480) | ✔ | ✔ | ✔ | link | – | – | – |
| 3 | `cai-abou-tarek` | Koshary Abou Tarek | Cairo | Restaurant | [way/767418990](https://www.openstreetmap.org/way/767418990) | – | – | – | – | – | – | – |
| 4 | `cai-maison-thomas` | Maison Thomas | Cairo | Restaurant | [node/366467852](https://www.openstreetmap.org/node/366467852) | ✔ | ✔ | ✔ | – | – | – | – |
| 5 | `cai-il-nilo` | il Nilo Garden City | Cairo | Restaurant | [node/14189270914](https://www.openstreetmap.org/node/14189270914) | ✔ | ✔ | ✔ | – | – | – | – |
| 6 | `cai-cafe-riche` | Café Riche | Cairo | Café | [node/1262216203](https://www.openstreetmap.org/node/1262216203) | – | ✔ | – | – | 2 | – | – |
| 7 | `cai-groppi` | Groppi | Cairo | Café | [node/1262216226](https://www.openstreetmap.org/node/1262216226) | ✔ | ✔ | – | – | 2 | – | – |
| 8 | `cai-el-fishawy` | El Fishawy Café | Cairo | Café | [node/6807931386](https://www.openstreetmap.org/node/6807931386) | – | – | – | – | – | – | – |
| 9 | `cai-fornalia` | Fornalia Artisan Bakery & Café | Cairo | Café | [node/14190068397](https://www.openstreetmap.org/node/14190068397) | ✔ | ✔ | ✔ | – | – | – | – |
| 10 | `cai-holm` | Holm Café | Cairo | Café | [node/12301787202](https://www.openstreetmap.org/node/12301787202) | ✔ | – | ✔ | link | – | – | – |
| 11 | `giz-khufus` | Khufu's Restaurant | Giza | Restaurant | [node/14189639348](https://www.openstreetmap.org/node/14189639348) | ✔ | ✔ | ✔ | link | – | – | – |
| 12 | `giz-9-pyramids` | 9 Pyramids Lounge | Giza | Restaurant | [way/1000072213](https://www.openstreetmap.org/way/1000072213) | – | – | ✔ | – | – | – | – |
| 13 | `giz-al-gnani` | Al Gnani Al Demeshqi | Giza | Restaurant | [node/12913139103](https://www.openstreetmap.org/node/12913139103) | ✔ | ✔ | ✔ | – | – | – | – |
| 14 | `giz-ahl-el-yemen` | Ahl El Yemen | Giza | Restaurant | [node/6788748061](https://www.openstreetmap.org/node/6788748061) | ✔ | ✔ | ✔ | – | – | – | – |
| 15 | `giz-andrea` | Andrea | Giza | Restaurant | [node/1618861653](https://www.openstreetmap.org/node/1618861653) | – | – | – | – | – | – | – |
| 16 | `giz-location-cafe` | Location Cafe | Giza | Café | [node/6771435270](https://www.openstreetmap.org/node/6771435270) | ✔ | ✔ | – | – | – | – | – |
| 17 | `giz-el-mastaba` | El Mastaba | Giza | Café | [node/6782862827](https://www.openstreetmap.org/node/6782862827) | ✔ | ✔ | – | – | – | – | – |
| 18 | `giz-caf` | Caf | Giza | Café | [node/11962649660](https://www.openstreetmap.org/node/11962649660) | ✔ | ✔ | ✔ | – | – | – | – |
| 19 | `giz-ziznia` | Ziznia | Giza | Café | [node/4303630290](https://www.openstreetmap.org/node/4303630290) | ✔ | – | – | – | – | – | – |
| 20 | `giz-hala-cafe` | Hala Cafe | Giza | Café | [node/10563863056](https://www.openstreetmap.org/node/10563863056) | – | – | ✔ | – | – | – | – |
| 21 | `alx-mohamed-ahmed` | Mohamed Ahmed | Alexandria | Restaurant | [node/2284013278](https://www.openstreetmap.org/node/2284013278) | ✔ | – | – | – | 3 | – | – |
| 22 | `alx-chez-gaby` | Chez Gaby au Ritrovo | Alexandria | Restaurant | [node/9392047217](https://www.openstreetmap.org/node/9392047217) | ✔ | ✔ | – | – | – | – | – |
| 23 | `alx-asmak-shaaban` | Asmak Shaaban | Alexandria | Restaurant | [node/7029745285](https://www.openstreetmap.org/node/7029745285) | – | – | – | – | 1 | – | – |
| 24 | `alx-kadoura` | Kadoura | Alexandria | Restaurant | [node/4327707934](https://www.openstreetmap.org/node/4327707934) | – | – | – | – | – | – | – |
| 25 | `alx-rubinos` | Rubino's | Alexandria | Restaurant | [node/14189595018](https://www.openstreetmap.org/node/14189595018) | ✔ | ✔ | ✔ | – | – | – | – |
| 26 | `alx-brazilian-coffee` | Brazilian Coffee Stores | Alexandria | Café | [node/5784657562](https://www.openstreetmap.org/node/5784657562) | – | – | – | – | 1 | – | – |
| 27 | `alx-delices` | Délices | Alexandria | Café | [node/5784653134](https://www.openstreetmap.org/node/5784653134) | ✔ | ✔ | – | – | 3 | – | – |
| 28 | `alx-athineos` | Athineos | Alexandria | Café | [node/9388509222](https://www.openstreetmap.org/node/9388509222) | – | ✔ | ✔ | – | 1 | – | – |
| 29 | `alx-trianon` | Trianon | Alexandria | Café | [node/6591808485](https://www.openstreetmap.org/node/6591808485) | – | – | – | – | – | – | – |
| 30 | `alx-cafe-de-la-paix` | Café de la Paix | Alexandria | Café | [node/9407937891](https://www.openstreetmap.org/node/9407937891) | – | ✔ | – | – | – | – | – |
| 31 | `man-buffalo-burger` | Buffalo Burger – Mansoura | Mansoura | Restaurant | [node/3116650274](https://www.openstreetmap.org/node/3116650274) | ✔ | ✔ | ✔ | link | – | – | – |
| 32 | `man-el-baghl` | El Baghl El Kobra | Mansoura | Restaurant | [node/3118641497](https://www.openstreetmap.org/node/3118641497) | – | ✔ | – | – | illustrative | – | – |
| 33 | `man-al-sabahy` | Al Sabahy | Mansoura | Restaurant | [node/3119668283](https://www.openstreetmap.org/node/3119668283) | – | – | – | – | – | – | – |
| 34 | `man-fatatri-domyati` | Fatatri Al Domyati | Mansoura | Restaurant | [node/9325231293](https://www.openstreetmap.org/node/9325231293) | – | ✔ | – | – | – | – | – |
| 35 | `man-ramadan-kababgy` | Ramadan El Kababgy El Waheed | Mansoura | Restaurant | [node/3119635527](https://www.openstreetmap.org/node/3119635527) | – | – | – | – | – | – | – |
| 36 | `man-coffee-shop-company` | Coffee Shop Company | Mansoura | Café | [node/5550153496](https://www.openstreetmap.org/node/5550153496) | – | – | – | – | – | – | – |
| 37 | `hrg-barbouni` | Barbouni | Hurghada | Restaurant | [node/13960250440](https://www.openstreetmap.org/node/13960250440) | ✔ | ✔ | ✔ | – | – | – | – |
| 38 | `hrg-granada` | Granada | Hurghada | Restaurant | [node/12323772002](https://www.openstreetmap.org/node/12323772002) | ✔ | ✔ | ✔ | – | – | – | – |
| 39 | `hrg-gaucho` | Gaucho Steak House | Hurghada | Restaurant | [node/6275175583](https://www.openstreetmap.org/node/6275175583) | ✔ | – | ✔ | – | – | – | – |
| 40 | `hrg-felfela` | Felfela Hurghada | Hurghada | Restaurant | [way/188324779](https://www.openstreetmap.org/way/188324779) | ✔ | – | – | – | – | – | – |
| 41 | `hrg-seashell` | Seashell Beach Restaurant & Cafe | Hurghada | Restaurant | [node/13474172557](https://www.openstreetmap.org/node/13474172557) | ✔ | ✔ | ✔ | 298 items | – | – | – |
| 42 | `hrg-caravan` | Caravan Specialty Coffee | Hurghada | Café | [node/13461853543](https://www.openstreetmap.org/node/13461853543) | ✔ | ✔ | ✔ | – | – | – | – |
| 43 | `hrg-faraon` | Faraon Cafe | Hurghada | Café | [node/12320708201](https://www.openstreetmap.org/node/12320708201) | ✔ | ✔ | ✔ | – | – | – | – |
| 44 | `hrg-carlitos` | Carlito's Cafe | Hurghada | Café | [node/9010794185](https://www.openstreetmap.org/node/9010794185) | ✔ | ✔ | – | – | – | – | – |
| 45 | `hrg-skazka` | Skazka Cafe | Hurghada | Café | [node/7925584368](https://www.openstreetmap.org/node/7925584368) | ✔ | – | – | – | – | – | – |
| 46 | `hrg-layaly-zaman` | Layaly Zaman | Hurghada | Café | [node/4546294689](https://www.openstreetmap.org/node/4546294689) | ✔ | – | – | – | – | – | – |
| 47 | `ssh-fares` | Fares Seafood | Sharm El Sheikh | Restaurant | [node/4876526521](https://www.openstreetmap.org/node/4876526521) | – | – | – | – | – | – | – |
| 48 | `ssh-el-masrien` | El Masrien | Sharm El Sheikh | Restaurant | [node/8078864065](https://www.openstreetmap.org/node/8078864065) | – | – | – | – | – | – | – |
| 49 | `ssh-meras-green-house` | Mera's Green House | Sharm El Sheikh | Restaurant | [node/13717657808](https://www.openstreetmap.org/node/13717657808) | ✔ | ✔ | – | – | – | – | – |
| 50 | `ssh-tre-sessanta` | Tre-Sessanta 360° | Sharm El Sheikh | Restaurant | [node/13824807408](https://www.openstreetmap.org/node/13824807408) | – | – | – | – | – | – | – |
| 51 | `ssh-onions` | Onions | Sharm El Sheikh | Restaurant | [node/4763873221](https://www.openstreetmap.org/node/4763873221) | – | ✔ | – | – | – | – | – |
| 52 | `ssh-brazilian-coffee` | Brazilian Coffee Store | Sharm El Sheikh | Café | [node/12919751501](https://www.openstreetmap.org/node/12919751501) | ✔ | – | – | – | – | – | – |
| 53 | `ssh-starbucks` | Starbucks | Sharm El Sheikh | Café | [node/3256364267](https://www.openstreetmap.org/node/3256364267) | – | – | ✔ | – | – | – | – |
