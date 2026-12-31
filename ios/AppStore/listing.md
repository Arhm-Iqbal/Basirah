# App Store listing (draft)

Draft text for App Store Connect, written for the release build: the directory, saved listings and privacy screens. Reporting and accounts are switched off in that build, so nothing here mentions them. Character limits are Apple's.

## Name and subtitle

- **Name** (30): Basirah
- **Subtitle** (30): Edmonton halal & Muslim guide

## Promotional text (170)

Find halal restaurants, bakeries and grocers, and Muslim community services in Edmonton. Works offline, with no account and no tracking.

## Description (4000)

Basirah is a directory of halal and Muslim-owned businesses and Muslim community services in Edmonton.

- Browse restaurants, groceries, bakeries, schools, shops and more
- Find Muslim health and legal organizations
- Search by name, service or neighbourhood
- Sort by distance to see what is nearest to you
- Get directions in Apple Maps
- Save listings and share them

Every listing says why it is included. A halal listing means the business markets itself as halal. It is not confirmation of Muslim ownership, so check before relying on it.

Basirah works offline and collects nothing about you. There is no account. Your location is used only on your iPhone, to sort by distance, and only if you ask for that.

Listings are compiled from public sources. If something is wrong, you can suggest a correction from any listing.

## Keywords (100)

restaurant,bakery,grocery,butcher,islamic,community,directory,business,lawyer,health,yeg,alberta

## Categories and rating

- **Primary category:** Lifestyle
- **Secondary category:** Food & Drink
- **Age rating:** answer "None" to every content question, which gives the lowest rating.

## App privacy

Answer **"No, we do not collect data from this app."** Apple counts data as collected only when it leaves the device. The app makes no network requests: location is read once and used on the device, and saved listings are kept on the device.

## Notes for App Review

No sign-in is needed. The location prompt appears only after tapping Nearest in the directory, and the app works without it. Listings cover Edmonton, Alberta, so distances are only meaningful there (for example 53.5444, -113.4909). Directions, website and email links open in Maps, Safari and Mail.

## Still needed

- **Privacy policy URL.** The website's privacy page describes reports and accounts on the web, not this app. Add a section there for the app, or a separate page. Suggested wording: "The Basirah iPhone app works offline and collects no information about you. If you turn on sorting by distance, your location is used on your device and is not stored or sent. Saved listings are kept on your device and in its backups. Links open in other apps, which have their own privacy practices."
- **Support URL.** Any public page with a way to reach you, such as the contact address used in the app.
- **Copyright line and contact details** for App Review.
- **Version number.** The project is at 0.1. A first public release is usually 1.0; change `MARKETING_VERSION` in `project.yml` and run `xcodegen generate`.

## Screenshots

`Screenshots/` holds five 6.9-inch screenshots (1320 × 2868), which is the one size App Store Connect requires for iPhone. Regenerate them from `ios/` after the screens change:

```bash
node Scripts/store-screenshots.mjs
```

The first screenshot shows the home screen's tagline, "Report. Connect. Protect.", although the release build has no reporting.
