# Basirah for iPhone

Open [Basirah.xcodeproj](Basirah.xcodeproj) in Xcode 26, select the shared Basirah scheme and an iPhone simulator, then press ⌘R. Use ⌘U to run the unit and UI tests. The deployment target is iOS 17. The project is ready to open without running a generator or installing packages.

## What ships

A release build is a home screen, the community directory and a privacy page. It works offline and makes no network calls.

Reporting and accounts are built but not connected to the backend, so a release build leaves them out. `App/AppFeatures.swift` holds the two switches. A debug build shows everything; launch it with `-released-features` to see what a release build shows. To ship one of them, connect it, then turn its switch on in `AppFeatures.released`.

The home screen leads with the community: Community Directory is the first card and Directory the first menu and footer link. Privacy is in both too. With reporting off, the Report card and links are not shown.

## Layout

```
Basirah/
  App/        app entry, navigation destinations, feature switches, privacy page
  Home/       home screen, menu, cards, footer
  Directory/  directory data, screens, saved listings, location
  Report/     report draft rules and form (debug builds only for now)
  Auth/       log in and sign up forms (debug builds only for now)
  Shared/     brand colours and fonts, page container, form components
BasirahTests/     unit tests for the rules and data
BasirahUITests/   UI tests, accessibility audits, largest-text and release-build passes
Scripts/          directory export, geocoding and App Store screenshots
AppStore/         draft App Store listing and screenshots
```

Screens read shared state from the SwiftUI environment: `SavedListings`, `LocationProvider` and `AppFeatures`. Validation and data rules live in plain types (`ReportDraft`, `AuthForm`, `CommunityDirectory`) with no SwiftUI in them, so the unit tests cover them directly.

The reference for the design is `frontend/src/app/page.tsx` and `components/home-content.tsx`. The colours and flower treatment come from `app/globals.css` and `components/teal-flower-backdrop.tsx`. The artwork and licensed Creato Display Bold font are bundled copies. Body text uses the iOS system font in place of the web app's hosted Noto Sans.

## Directory

The Community Directory card and the Directory links open the Edmonton directory: businesses, health services and legal services. It reads `Basirah/Directory/directory.json`, which is generated from the web app's `frontend/src/data/community-directory.ts`.

### Who is listed

Businesses are listed as they are on the web. **Named people are only listed once they have agreed.** The web data names health professionals and lawyers alongside evidence about their religious affiliation; the export leaves all of them out, so their details are not in the app at all. `Scripts/listed-professionals.json` is the list of who is exported:

- `organizations`: organizations in the health and legal lists, which are not people.
- `agreed`: people who have agreed to be listed. Add a person's name here, exactly as it appears in the web data, once you have their agreement on record.

### Refreshing the data

Run these from `ios/` with Node 22.18 or later:

```bash
node Scripts/export-directory.mjs      # writes directory.json
swift Scripts/geocode-directory.swift  # only if addresses were added or changed
node Scripts/export-directory.mjs      # again, to pick up new coordinates
```

The geocoding script sends new street addresses to Apple's geocoder and saves the results in `Scripts/coordinates.json`. It skips addresses it already has, and rejects any result outside greater Edmonton. Two businesses have no street address and so no coordinates.

### Using it

Pick a category, narrow it by business type, discipline or practice area, or search across everything. The filters and search follow the same rules as `frontend/src/components/community-directory.tsx`. The filter is hidden for a category with fewer than eight listings. Each list shows only a count; what a listing is evidenced by, the halal-certification caveat and the compile date are on the listing's own page under "Why it's listed".

Tapping a listing opens its detail page with contact details and why it is listed. Website and email links open in Safari and Mail. A business with a street address has a Directions link, which hands the address to Apple Maps; the app itself shows no map and does not send the device's position. Addresses can also be copied.

The bookmark saves a listing, and Saved in the top bar lists them. Saved listings are kept in `UserDefaults` on the device and are not sent anywhere; iOS includes them in device backups. Share sends a listing's name and public contact details, and leaves out the evidence for why it is listed.

Adding a listing is left out because it needs a signed-in account. Corrections go by email.

### Location

"Nearest" on the business list (read out as "Sort by distance from me") puts the nearest listings first and shows how far each one is. The permission prompt appears when that button is first tapped, never at launch. The position is read once at city-block accuracy, held in memory for sorting, and never stored or sent. The choice to sort by distance is remembered, so the next visit sorts again without asking. If permission is refused, the list explains how to turn it on in Settings. Distances are straight-line.

## Reporting (debug builds)

Report opens the web app's report form as far as its review step. It follows `frontend/src/lib/report-flow.ts` and `components/report-wizard.tsx`: the same questions, options and required answers, for an online incident (3 steps) or an in-person one (4 steps). The review step lists the answers and offers Back and Close without sending. There is no submit button.

Nothing is sent or stored. The draft lives in the screen's state and is gone when the report is closed. Once the form has started or has answers in it, the system back button is replaced by a close button (read out as Cancel), which asks before discarding answers.

The form is the anonymous one, so the web form's About you step is left out. The web form's writing helper is also left out because it calls the backend.

## Accounts (debug builds)

Log in and Sign up check that the email looks like an address and that a password was entered (at least 8 characters to sign up), then say that nothing was sent. They are not connected to Supabase Auth. Google sign-in is left out. The password field sets no content type, so iOS does not offer to save a password for an account that does not exist; add `.password` and `.newPassword` when accounts are connected.

## Accessibility

Each home card is a single VoiceOver button named by its title, with the description as its hint. Voice Control also accepts the visible button text. The menu is modal: the page behind it is hidden from assistive technology, focus moves to Close menu when it opens and returns to Open menu when it closes, and the escape gesture closes it.

Icons and wordmarks inside labelled buttons are hidden from assistive technology, so each button is one element. Form fields carry their visible label as their accessibility name, and their hint as the accessibility hint. A failed check scrolls to the first problem and announces it. Moving between report steps moves VoiceOver focus to the step heading.

Text scales with Dynamic Type. Display headings scale like a large title, the gentlest text style, so that single words such as "Community" still fit the screen at the biggest sizes. Rows of buttons stack vertically at larger sizes, and the menu takes the full width. Page content sits on a solid background so that text is never drawn over the skyline artwork, and secondary text is at least 7:1 against it.

XCUITest still lists SwiftUI elements that are hidden from accessibility, so it cannot confirm the top bar is hidden behind the menu or where VoiceOver focus lands. Check both with VoiceOver on a device.

## Tests

- **Unit tests** (`BasirahTests`): report validation and review rows, account checks, directory filters, search, unique ids, distance sorting, coordinates, saved listings and the feature switches.
- **UI tests** (`BasirahUITests`): navigation, the directory, the report and account forms, an accessibility audit of each screen, sorting by distance with permission granted and refused, directions opening Maps, the release build's screens and a walk through them that takes the App Store screenshots, and a pass through every screen at the largest text size.

The UI tests reset the app's location permission before each test, and set the simulator's location to downtown Edmonton.

The whole suite has passed on the smallest and largest screens iOS 26 runs on (iPhone SE 3rd generation and iPhone 17 Pro Max) as well as the iPhone 17. The accessibility audit skips the contrast of text that has scrolled under the top bar, because the system fades it there.

## Before submitting to the App Store

These need an Apple Developer account or a decision, and are not done:

- **Bundle ID and signing.** `local.basirah.ios` is a placeholder and there is no signing team. Set both in `project.yml`, then run `xcodegen generate`.
- **App Store Connect.** `AppStore/listing.md` is a draft of the listing text, privacy answers and review notes, and `AppStore/Screenshots/` holds the screenshots (`node Scripts/store-screenshots.mjs` regenerates them). A privacy policy URL that covers the app and a support URL still have to be published.
- **Older iOS versions.** The deployment target is iOS 17, but only the iOS 26.5 simulator was available, so iOS 17 and 18 are untested.
- **A real device.** VoiceOver, the share sheet, links opening Safari and Mail, and the location prompt have only been exercised in the simulator.
- **The tagline.** "Report. Connect. Protect." stays on the home screen while reporting is switched off.

The app is portrait only. The privacy manifest (`Basirah/PrivacyInfo.xcprivacy`) declares `UserDefaults` use and no tracking or data collection.

## Omitted

The mosque finder and its links are intentionally omitted.

## Reference for connecting the backend

- Directory suggestions use authenticated `POST /v1/me/directory-submissions`. See `frontend/src/lib/queries.ts` and `shared/src/directory.ts`.
- The web login and signup pages use Supabase Auth with email and password or Google. Session middleware redirects signed-in users to `/app`, then `/app/profile`.
- To send a report, the web wizard separates anonymous `POST /v1/tips` (no session, Turnstile token, one-time claim code) from authenticated `POST /v1/incidents` (bearer token). See `toApiPayload` in `frontend/src/lib/report-flow.ts`, `shared/src/reports.ts` and `backend/src/routes/tips.ts`. An anonymous report from the app needs a Turnstile token, which means a web view.
- Reports on the web are not tied to a mosque, and the review queue only shows reports that are. Who reviews a report needs deciding before the app sends any.

The checked-in Xcode project was generated from `project.yml` with XcodeGen 2.46.0. If you add files or change settings, regenerate from this directory with `xcodegen generate`.
