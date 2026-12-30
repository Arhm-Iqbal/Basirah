# Basirah for iPhone

Open [Basirah.xcodeproj](Basirah.xcodeproj) in Xcode 26, select the shared Basirah scheme and an iPhone simulator, then press ⌘R. Use ⌘U to run the UI tests. The deployment target is iOS 17. The project is ready to open without running a generator or installing packages.

## Scope

This is a provisional, signed-out shell: a home screen and an offline community directory. Report, Log in, Sign up and Privacy are local previews. Either home logo scrolls back to the top and the down arrow jumps to the cards. The app has no service configuration, network client, account session, map, location access or report form. The bundle ID is a local development placeholder.

The reference is `frontend/src/app/page.tsx` and `components/home-content.tsx`, including the mobile sidebar, hero, pillars and footer. The colors and flower treatment come from `app/globals.css` and `components/teal-flower-backdrop.tsx`. The artwork and licensed Creato Display Bold font are bundled copies. Body text uses the iOS system font in place of the web app’s hosted Noto Sans. Symbols, the jump button and back navigation use native controls.

## Directory

Find Support and Resources open the Edmonton directory of businesses, health professionals and lawyers. It works offline from `Basirah/Directory/directory.json`, a copy of the web app's `frontend/src/data/community-directory.ts`. To refresh the copy after the web data changes, run this from `ios/` with Node 22.18 or later:

```bash
node Scripts/export-directory.mjs
```

Pick a category, narrow it by business type, discipline or practice area, or search across everything. The filters and search follow the same rules as `frontend/src/components/community-directory.tsx`. Each list shows when it was compiled and the notice about what an entry is evidenced by.

Tapping a listing opens its detail page with contact details and why it is listed. Website and email links open in Safari and Mail. Addresses are plain text that can be copied, with no map or directions.

The bookmark saves a listing, and Saved in the top bar lists them. Saved listings are kept in `UserDefaults` on the device and go nowhere else. Share sends a listing's name and public contact details, and leaves out the evidence for why it is listed.

Adding a listing is left out because it needs a signed-in account. Corrections go by email.

## Accessibility

Each home card is a single VoiceOver button named by its title ("Report an Incident", "Find Support"), with the description as its hint. Voice Control also accepts the visible button text. The menu is modal: the page behind it is hidden from assistive technology, focus moves to Close menu when it opens and returns to Open menu when it closes, and the escape gesture closes it.

Icons and wordmarks inside labelled buttons are hidden from assistive technology, so each button is one element.

The UI tests cover the card names, the scroll content being hidden behind the menu, the menu button staying usable after the menu closes, and directory browsing and search, a listing's detail page and saving, and an accessibility audit of the home screen, menu, cards, directory, listing detail and saved listings. XCUITest still lists SwiftUI elements that are hidden from accessibility, so it cannot confirm the top bar is hidden behind the menu or where VoiceOver focus lands. Check both with VoiceOver on a device.

## Omitted

The mosque finder and its links are intentionally omitted. The order, tagline and report emphasis follow the web baseline pending a product decision.

## Reference for the next page

- Security services are a proposed directory category and need a decision about scope and listing sources.
- Directory suggestions use authenticated `POST /v1/me/directory-submissions`. See `frontend/src/lib/queries.ts` and `shared/src/directory.ts`. Browsing does not require a submission.
- The web home has no content API. Session middleware redirects signed-in users to `/app`, then `/app/profile`. The web login and signup pages use Supabase Auth.
- If reporting is retained, the web wizard separates anonymous `POST /v1/tips` (no session, Turnstile token, one-time claim code) from authenticated `POST /v1/incidents` (bearer token). See `shared/src/reports.ts` and `backend/src/routes/tips.ts`. Neither path is connected here.

The checked-in Xcode project was generated from `project.yml` with XcodeGen 2.46.0. If you change target membership or settings, update the spec and regenerate from this directory with `xcodegen generate`.
