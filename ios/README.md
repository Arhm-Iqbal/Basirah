# Basirah for iPhone

Open [Basirah.xcodeproj](Basirah.xcodeproj) in Xcode 26, select the shared Basirah scheme and an iPhone simulator, then press ⌘R. Use ⌘U to run the UI tests. The deployment target is iOS 17. The project is ready to open without running a generator or installing packages.

## Scope

This is a provisional, signed-out app: a home screen, an offline community directory, a report form that stops before sending, and Log in and Sign up forms that are not connected. Either home logo scrolls back to the top and the down arrow jumps to the cards. The app has no service configuration, network client, account session, map or location access. The bundle ID is a local development placeholder.

The home screen leads with the community: Find Support is the first card and Resources the first menu and footer link, ahead of reporting. The tagline and branding are unchanged.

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

## Reporting

Report opens the web app's report form as far as its review step. It follows `frontend/src/lib/report-flow.ts` and `components/report-wizard.tsx`: the same questions, options and required answers, for an online incident (3 steps) or an in-person one (4 steps). The review step lists the answers and offers Back and Close without sending. There is no submit button.

Nothing is sent or stored. The draft lives in the screen's state and is gone when the report is closed, so the system back button is hidden once the form starts and Back moves one step at a time.

The form is the anonymous one, so the web form's About you step is left out. The web form's writing helper is also left out because it calls the backend.

## Accounts

Log in and Sign up check that the email looks like an address and that a password was entered (at least 8 characters to sign up), then say that nothing was sent. They are not connected to Supabase Auth. Google sign-in is left out. The password field sets no content type, so iOS does not offer to save a password for an account that does not exist; add `.password` and `.newPassword` when accounts are connected.

## Accessibility

Each home card is a single VoiceOver button named by its title ("Report an Incident", "Find Support"), with the description as its hint. Voice Control also accepts the visible button text. The menu is modal: the page behind it is hidden from assistive technology, focus moves to Close menu when it opens and returns to Open menu when it closes, and the escape gesture closes it.

Icons and wordmarks inside labelled buttons are hidden from assistive technology, so each button is one element.

Form fields carry their visible label as their accessibility name, and their hint as the accessibility hint. A failed check scrolls to the first problem and announces it. Moving between report steps moves VoiceOver focus to the step heading.

The UI tests cover the card names, the scroll content being hidden behind the menu, the menu button staying usable after the menu closes, directory browsing and search, a listing's detail page and saving, the online report form from its first question to the review step, and the account forms' checks. An accessibility audit covers the home screen, menu, cards, directory, listing detail, saved listings, four report screens and Log in. XCUITest still lists SwiftUI elements that are hidden from accessibility, so it cannot confirm the top bar is hidden behind the menu or where VoiceOver focus lands. Check both with VoiceOver on a device.

## Omitted

The mosque finder and its links are intentionally omitted.

## Reference for the next page

- Security services are a proposed directory category and need a decision about scope and listing sources.
- Directory suggestions use authenticated `POST /v1/me/directory-submissions`. See `frontend/src/lib/queries.ts` and `shared/src/directory.ts`. Browsing does not require a submission.
- The web home has no content API. Session middleware redirects signed-in users to `/app`, then `/app/profile`. The web login and signup pages use Supabase Auth with email and password or Google.
- To send a report, the web wizard separates anonymous `POST /v1/tips` (no session, Turnstile token, one-time claim code) from authenticated `POST /v1/incidents` (bearer token). See `toApiPayload` in `frontend/src/lib/report-flow.ts`, `shared/src/reports.ts` and `backend/src/routes/tips.ts`. Neither path is connected here. An anonymous report from the app needs a Turnstile token, which means a web view.
- Reports on the web are not tied to a mosque, and the review queue only shows reports that are. Who reviews a report needs deciding before the app sends any.

The checked-in Xcode project was generated from `project.yml` with XcodeGen 2.46.0. If you change target membership or settings, update the spec and regenerate from this directory with `xcodegen generate`.
