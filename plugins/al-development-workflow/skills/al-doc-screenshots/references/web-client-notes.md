# Web Client Notes

Tool names differ by host; use the capability. Snapshot: `readPage`. Click by element reference: `clickElement`. Playwright code: `runPlaywrightCode`. Screenshot for viewing: `screenshotPage`. Dialogs: `handleDialog`.

## Tool behavior

- A snapshot omits the values of the selected list row; they exist only in text boxes, so check a screenshot before concluding a value is missing. Large snapshots land in a file: search it for `ref=`, `menuitem`, and `dialog`.
- A click needs a reference from the current snapshot. References change after every dialog or page change; on "element was detached" read the page again. Selectors such as `role=` mostly fail inside the client frame, so use the reference.
- The screenshot tool returns an image for viewing, not a file, and may lag behind the state.
- The client UI lives in an iframe: `page.frameLocator('iframe')`. Locate actions with `[aria-label="..."]` and dialogs with `[role="dialog"]` read through `ariaSnapshot()`. Escape closes teaching tips.
- Playwright code is reliable for files and frames: `page.screenshot({path, clip})`, `page.frameLocator('iframe').first()`, `page.getByRole(...)`, `page.mouse`, `page.evaluate`. A long run returns a deferred result identifier; continue it with that identifier.
- A browser page ID can expire; open the page again with a new page (`forceNew`) instead of retrying on the old one.
- Use the dialog tool only for real browser dialogs. A `beforeunload` during navigation often has no active dialog: navigation continues, so read the page again.

## Navigation

- URL: `https://<server>/<instance>/?company=<demo company>&tenant=default&page=<id>`. Take page IDs from the AL page objects, not from memory.
- Card by record: `&page=<id>&filter='<Field Name>' IS '<key>'`, for example `filter='No.' IS 'VK000123'`. `&bookmark=` works only while the app version and session are unchanged, so prefer the filter on the returned key.
- List filter by AL names: `&filter='<Table Name>'.'<Field Name>' IS '<value>'`. Other filter forms fail with HTTP 400.
- Going back reloads the list when it goes too far, which invalidates all references.
- Sub-menu references appear in the snapshot only after the parent menu is clicked.

## Image budget

Hosts abort a chat after too many screenshots shown to the model.

1. Verify a click with text: the snapshot returned by Playwright code, `page.title()`, `page.url()`, or `page.evaluate`. Combine click, wait, and text check in one call.
2. View a saved file once, only when its content is uncertain, and never again after it is accepted.
3. Keep the list of finished files. After an interruption, list the screenshot folder and resume at the first missing file instead of replaying the scenario.
4. Set the viewport once to 1920x1000 before the first `page.goto` and toggle the wide layout (German: "Breites Layout umschalten"). Never change the viewport after a page loaded: the client lays out only on load, so later shots are cut off. Plan sections with `clip`.
5. After `page.goto` the client shows "Getting ready..." for several seconds. Click only after a rendered control is found, for example `await page.getByRole('menuitem', {name: '<action>'}).first().waitFor()`. Early coordinate clicks hit other controls; if an analysis-mode tab appears, reload without it.
6. Prefer role locators over coordinates. When a locator times out, read the snapshot text instead of taking a picture.
7. For a wide grid, take the left part, scroll with `page.mouse.wheel(400, 0)` in a separate call, then take the right part, or crop header, lines, and action bar separately.
8. Repeated warning dialogs may not be found by text; click OK by coordinate in a loop of fixed length, then check the page by text.

## Dialogs and errors

- On an error dialog, open "Share details" (German: "Details teilen"), read the call stack, then close it.
- Answer Yes/No confirmations only when the consequence is clear. Answer No to prompts that update the field for all records.
- "An administrator has changed one or more extensions": close with OK and reload. After a publish the session is gone, so ask the user to sign in again.
