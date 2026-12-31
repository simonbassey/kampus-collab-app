# Vault design specification

## Coverage and confidence

This specification consolidates the Vault frames found on the Figma `Design` page in the `Vault frame` boards `428:16229` and `744:34593`.

- The page metadata contains **62 full-screen Vault frames**, all 375 × 812 px. Two additional nodes named `vault` (`550:15431`, `788:93937`) are empty nested layers inside upload-success screens, not separate screens.
- The 62 frames are split across the two boards: 30 under `428:16229` and 32 under `744:34593`.
- Full native screenshots and detailed design contexts were retrieved in prior passes for `481:15681`, `498:15884`, `502:16142`, and `510:16606`. The requested PDF preview `550:15558` was also inspected in the preceding Figma review.
- Additional native screenshots were retrieved for `1048:43425`, `744:34606`, `744:34750`, and `744:34807`; these are recorded in the `Additional native-screen verification` section below.
- Metadata was retrieved for the full frame inventory. It contains layer names, types, positions, and dimensions, but not every frame’s fills or text styles.
- Figma interaction summaries and variable definitions were retrieved for both boards.
- **Important limitation:** the connected Figma Starter-plan tool-call limit was reached before per-screen screenshots and detailed contexts could be retrieved for the remaining frames. Consequently, rows below identify every full-screen frame from metadata, but styling and interactions for unrendered frames are not independently verified. Do not treat inferred flow order as confirmed prototype wiring.
- The original prototype URL was also opened through the browser presentation. Figma MCP interaction-context and screenshot calls for the prototype start node were blocked by the same Starter-plan call limit.

## Screen inventory

Each link opens the corresponding Figma frame. Position values are the frame’s canvas coordinates, not screen coordinates. All listed full-screen frames are 375 × 812 px.

### Board `428:16229`

| Figma frame | Screen/state identified from metadata |
|---|---|
| [481:15681](https://www.figma.com/design/7ugqitalTKRDzp95rAmnaT/INKSTRYQ?node-id=481-15681) | Populated Vault course-level list: UNICROSS, Computer science, 100–400 Level with semester selectors. Includes bottom app navigation. Detailed context and screenshot retrieved. |
| [502:16043](https://www.figma.com/design/7ugqitalTKRDzp95rAmnaT/INKSTRYQ?node-id=502-16043) | Alternate populated course-level list; same visible labels and navigation as `481:15681`. |
| [502:16142](https://www.figma.com/design/7ugqitalTKRDzp95rAmnaT/INKSTRYQ?node-id=502-16142) | Course list under Computer science / 100 Level / 1st semester; semester selector open with 1st and 2nd semester choices. Detailed context and screenshot retrieved. |
| [502:16344](https://www.figma.com/design/7ugqitalTKRDzp95rAmnaT/INKSTRYQ?node-id=502-16344) | Past-question list for CSC1101 / 2010, with Open actions and a download affordance; metadata also names a count of 10. |
| [510:16515](https://www.figma.com/design/7ugqitalTKRDzp95rAmnaT/INKSTRYQ?node-id=510-16515) | Same course/file list with the year dropdown expanded; options include 2011–2016. |
| [498:15884](https://www.figma.com/design/7ugqitalTKRDzp95rAmnaT/INKSTRYQ?node-id=498-15884) | Department selector open beneath the UNICROSS header; options include Computer science, Agricultural Engineering, Food Engineering, and Mathematics. Detailed context and screenshot retrieved. |
| [510:16606](https://www.figma.com/design/7ugqitalTKRDzp95rAmnaT/INKSTRYQ?node-id=510-16606) | Course past-question cards, each showing a PDF icon, `CSC1101 - 2010`, and Open. Detailed context and screenshot retrieved. |
| [550:18746](https://www.figma.com/design/7ugqitalTKRDzp95rAmnaT/INKSTRYQ?node-id=550-18746) | Downloads list for Computer science, showing Information Architecture / CSC1201 / 2010 and Open; search affordance in header. |
| [558:16467](https://www.figma.com/design/7ugqitalTKRDzp95rAmnaT/INKSTRYQ?node-id=558-16467) | Alternate Downloads list state with the same identified document. |
| [558:16532](https://www.figma.com/design/7ugqitalTKRDzp95rAmnaT/INKSTRYQ?node-id=558-16532) | Search-for-past-questions screen. |
| [558:16628](https://www.figma.com/design/7ugqitalTKRDzp95rAmnaT/INKSTRYQ?node-id=558-16628) | Search results including Information Architecture / CSC1201 / 2010 and Open. |
| [550:15558](https://www.figma.com/design/7ugqitalTKRDzp95rAmnaT/INKSTRYQ?node-id=550-15558) | CSC1101 / 2010 PDF preview: white page with rotated PAST QUESTIONS and PDF labels. Screenshot and detailed context inspected previously. |
| [550:18792](https://www.figma.com/design/7ugqitalTKRDzp95rAmnaT/INKSTRYQ?node-id=550-18792) | Alternate frame with the same identified PDF preview content. |
| [516:16923](https://www.figma.com/design/7ugqitalTKRDzp95rAmnaT/INKSTRYQ?node-id=516-16923) | Populated Vault course-level list, another board iteration. |
| [550:18576](https://www.figma.com/design/7ugqitalTKRDzp95rAmnaT/INKSTRYQ?node-id=550-18576) | Populated Vault course-level list. |
| [550:15476](https://www.figma.com/design/7ugqitalTKRDzp95rAmnaT/INKSTRYQ?node-id=550-15476) | Populated Vault course-level list, alternate placement/iteration. |
| [519:17005](https://www.figma.com/design/7ugqitalTKRDzp95rAmnaT/INKSTRYQ?node-id=519-17005) | Course-level screen with overflow menu entries Downloads and Add past questions. |
| [714:26977](https://www.figma.com/design/7ugqitalTKRDzp95rAmnaT/INKSTRYQ?node-id=714-26977) | Alternate course-level screen with the same overflow actions. |
| [550:18624](https://www.figma.com/design/7ugqitalTKRDzp95rAmnaT/INKSTRYQ?node-id=550-18624) | Another course-level / overflow-menu state. |
| [519:17101](https://www.figma.com/design/7ugqitalTKRDzp95rAmnaT/INKSTRYQ?node-id=519-17101) | Add past questions, step 1: school, department, course title, and course code fields; placeholders shown. |
| [550:14818](https://www.figma.com/design/7ugqitalTKRDzp95rAmnaT/INKSTRYQ?node-id=550-14818) | Add past questions, step 1 with school, department, course title, and course code populated. |
| [541:17312](https://www.figma.com/design/7ugqitalTKRDzp95rAmnaT/INKSTRYQ?node-id=541-17312) | Add past questions, step 2: semester, level, year, and PDF upload controls; semester menu open. |
| [550:14896](https://www.figma.com/design/7ugqitalTKRDzp95rAmnaT/INKSTRYQ?node-id=550-14896) | Step 2 with semester populated and level menu open. |
| [550:14975](https://www.figma.com/design/7ugqitalTKRDzp95rAmnaT/INKSTRYQ?node-id=550-14975) | Step 2 with semester populated and year menu open; level list also shown in metadata. |
| [550:15107](https://www.figma.com/design/7ugqitalTKRDzp95rAmnaT/INKSTRYQ?node-id=550-15107) | Step 2 with semester, level, and year 2010 populated. |
| [550:15191](https://www.figma.com/design/7ugqitalTKRDzp95rAmnaT/INKSTRYQ?node-id=550-15191) | Step 2 with a selected file named CSC1201; PDF-only helper text. |
| [550:15261](https://www.figma.com/design/7ugqitalTKRDzp95rAmnaT/INKSTRYQ?node-id=550-15261) | Step 2 with the Upload action available. |
| [550:15354](https://www.figma.com/design/7ugqitalTKRDzp95rAmnaT/INKSTRYQ?node-id=550-15354) | Upload success state with “Past question successfully added” and Close. Contains an empty nested `vault` layer; not a separate screen. |
| [1018:41333](https://www.figma.com/design/7ugqitalTKRDzp95rAmnaT/INKSTRYQ?node-id=1018-41333) | Vault welcome/entry screen: “Welcome to you vault”, explanatory copy, Books and Past questions. |
| [511:16806](https://www.figma.com/design/7ugqitalTKRDzp95rAmnaT/INKSTRYQ?node-id=511-16806) | UNICROSS header with Select department control and bottom app navigation. |

### Board `744:34593`

| Figma frame | Screen/state identified from metadata |
|---|---|
| [744:34606](https://www.figma.com/design/7ugqitalTKRDzp95rAmnaT/INKSTRYQ?node-id=744-34606) | Populated Vault course-level list. |
| [744:34654](https://www.figma.com/design/7ugqitalTKRDzp95rAmnaT/INKSTRYQ?node-id=744-34654) | UNICROSS Vault with `None` in the department state. |
| [788:93953](https://www.figma.com/design/7ugqitalTKRDzp95rAmnaT/INKSTRYQ?node-id=788-93953) | Alternate `None` department state. |
| [744:34750](https://www.figma.com/design/7ugqitalTKRDzp95rAmnaT/INKSTRYQ?node-id=744-34750) | Course list under Computer science / 100 Level / 1st semester. |
| [788:92754](https://www.figma.com/design/7ugqitalTKRDzp95rAmnaT/INKSTRYQ?node-id=788-92754) | Same course list with semester choices open. |
| [744:34807](https://www.figma.com/design/7ugqitalTKRDzp95rAmnaT/INKSTRYQ?node-id=744-34807) | Past-question file list with CSC1101 entries for 2010, 2011, and 2020. |
| [788:92831](https://www.figma.com/design/7ugqitalTKRDzp95rAmnaT/INKSTRYQ?node-id=788-92831) | Same file list with year filter expanded. |
| [788:92914](https://www.figma.com/design/7ugqitalTKRDzp95rAmnaT/INKSTRYQ?node-id=788-92914) | Past-question detail/list state for CSC1101 / 2010. |
| [788:92996](https://www.figma.com/design/7ugqitalTKRDzp95rAmnaT/INKSTRYQ?node-id=788-92996) | PDF preview state with a page count/indicator and Past questions label. |
| [744:34920](https://www.figma.com/design/7ugqitalTKRDzp95rAmnaT/INKSTRYQ?node-id=744-34920) | Department selection menu, corresponding to the first board’s department picker. |
| [788:94317](https://www.figma.com/design/7ugqitalTKRDzp95rAmnaT/INKSTRYQ?node-id=788-94317) | Downloads list with CSC1101 past-question years and search affordance. |
| [788:94418](https://www.figma.com/design/7ugqitalTKRDzp95rAmnaT/INKSTRYQ?node-id=788-94418) | Alternate Downloads list state. |
| [744:35108](https://www.figma.com/design/7ugqitalTKRDzp95rAmnaT/INKSTRYQ?node-id=744-35108) | Search form with “Title, code, year” prompt. |
| [788:94481](https://www.figma.com/design/7ugqitalTKRDzp95rAmnaT/INKSTRYQ?node-id=788-94481) | Search result state with CSC1101 / 2010 and Open. |
| [788:94535](https://www.figma.com/design/7ugqitalTKRDzp95rAmnaT/INKSTRYQ?node-id=788-94535) | CSC1101 / 2010 PDF preview. |
| [788:94581](https://www.figma.com/design/7ugqitalTKRDzp95rAmnaT/INKSTRYQ?node-id=788-94581) | PDF preview with overflow actions Download and Copy link. |
| [744:35180](https://www.figma.com/design/7ugqitalTKRDzp95rAmnaT/INKSTRYQ?node-id=744-35180) | Alternate PDF preview state. |
| [788:93055](https://www.figma.com/design/7ugqitalTKRDzp95rAmnaT/INKSTRYQ?node-id=788-93055) | Empty/None Vault state with school header and bottom navigation. |
| [788:93113](https://www.figma.com/design/7ugqitalTKRDzp95rAmnaT/INKSTRYQ?node-id=788-93113) | Empty/None state with overflow menu entries Downloads and Add past questions. |
| [788:94011](https://www.figma.com/design/7ugqitalTKRDzp95rAmnaT/INKSTRYQ?node-id=788-94011) | Populated course-level list. |
| [788:94094](https://www.figma.com/design/7ugqitalTKRDzp95rAmnaT/INKSTRYQ?node-id=788-94094) | Populated course-level list with overflow actions. |
| [744:35514](https://www.figma.com/design/7ugqitalTKRDzp95rAmnaT/INKSTRYQ?node-id=744-35514) | Add past questions, step 1 with empty fields and placeholders. |
| [788:93177](https://www.figma.com/design/7ugqitalTKRDzp95rAmnaT/INKSTRYQ?node-id=788-93177) | Step 1 with school, department, title, and course code populated. |
| [788:93240](https://www.figma.com/design/7ugqitalTKRDzp95rAmnaT/INKSTRYQ?node-id=788-93240) | Step 2 with semester selection open. |
| [788:93341](https://www.figma.com/design/7ugqitalTKRDzp95rAmnaT/INKSTRYQ?node-id=788-93341) | Step 2 with semester selected and level selection open. |
| [788:93431](https://www.figma.com/design/7ugqitalTKRDzp95rAmnaT/INKSTRYQ?node-id=788-93431) | Step 2 with level selected and year selection open. |
| [788:93529](https://www.figma.com/design/7ugqitalTKRDzp95rAmnaT/INKSTRYQ?node-id=788-93529) | Step 2 with semester, level, and year 2010 populated. |
| [788:93633](https://www.figma.com/design/7ugqitalTKRDzp95rAmnaT/INKSTRYQ?node-id=788-93633) | Step 2 with a selected CSC1201 past-question file. |
| [788:93702](https://www.figma.com/design/7ugqitalTKRDzp95rAmnaT/INKSTRYQ?node-id=788-93702) | Step 2 with Upload action available after file selection. |
| [788:93777](https://www.figma.com/design/7ugqitalTKRDzp95rAmnaT/INKSTRYQ?node-id=788-93777) | Upload success overlay with success message and Close. Contains an empty nested `vault` layer; not a separate screen. |
| [788:94633](https://www.figma.com/design/7ugqitalTKRDzp95rAmnaT/INKSTRYQ?node-id=788-94633) | Populated course-level list with overflow menu (Downloads/Add past questions). |
| [1048:43425](https://www.figma.com/design/7ugqitalTKRDzp95rAmnaT/INKSTRYQ?node-id=1048-43425) | Vault welcome/entry screen with Books and Past questions choices. |

## Visual system

Values below are confirmed by the retrieved design contexts or variable definitions. They are shared references, not proof that every unrendered screen uses each token.

### Canvas and layout

- Device frame: 375 × 812 px.
- School/department header variant: blue region 375 × 150 px; status-bar component is 47 px high.
- Course/detail header variant: blue region 375 × 129 px; course title/selector group begins around x=17, y=55.
- Content gutters observed: 16–17 px. Course-level list begins around y=184; course rows are 346 × 60 px with 12 px vertical gaps.
- Course cards observed: approximately 342 × 70 px with 12 px gaps.
- PDF tiles observed: 343 × 207 px with 16 px vertical gaps; 12 px corner radius.
- PDF preview observed: x=16, y=154, 343 × 544 px, on a light neutral screen background.
- Bottom app navigation: 70 px bar plus a 34 px home-bar region, starting at y=708. Detail screens instead place the 34 px home-bar region at y=778.
- Some frames contain an `image 5` preview/carousel group at x=385 relative to the screen, beyond the 375 px viewport. Its two-dot indicator is likewise offscreen in the inspected renders.

### Colour tokens

| Token / observed fill | Value | Evidence |
|---|---:|---|
| Foundation / Blue / blue-700 | `#3E6BB5` | Main header fill in retrieved contexts. |
| Foundation / Blue / blue-500 | `#5796FF` | Active Vault navigation label/icon and Open action text. |
| Foundation / Blue / blue-50 | `#EEF5FF` | Open action surface in a retrieved screen; board variable definitions differ (see note). |
| Foundation / Blue / blue-600 | `#4F89E8` | Variable definition. |
| Foundation / Blue / blue-900 | `#253F6B` | Variable definition. |
| Foundation / Blue / blue-100 | `#B0BFCA` | Variable definition. |
| Foundation / Purple / purple-500 | `#6102D5` | Back-arrow accent token. |
| Foundation / Purple / purple-50 | `#EFE6FB` | Variable definition. |
| Neutral / 100 | `#FFFFFF` | Cards, preview sheet, and navigation surfaces. |
| Neutral / 200 | `#E8E8E8` | Card borders. |
| Neutral / 300 | `#D2D2D2` | Variable definition. |
| Neutral / 400 | `#BBBBBB` | Variable definition. |
| Neutral / 600 | `#8E8E8E` | Variable definition. |
| Neutral / 700 | `#777777` | Secondary labels and inactive navigation. |
| Neutral / 800 | `#606060` | Selector and secondary text. |
| Neutral / 900 | `#4A4A4A` | Variable definition. |
| Neutral / 1000 | `#333333` | Primary card text. |
| Screen background | `#F9FAFB` | Observed screen fill. |
| Back-button surface | `#F5F0FB` | Observed on PDF/detail header. |
| Black / PDF label | `#000000` | PDF preview labels and home indicator. |

**Token drift:** `Foundation / Blue / blue-50` resolves to `#EEF5FF` on board `428:16229` and `#E6EAEE` on board `744:34593`. Verify which value is intended before treating the token as canonical.
**Theme correction:** The four newly captured native frames use a dark screen/card theme, not `Neutral / 100` or `#F9FAFB` for the main body. The visual-system table retains earlier retrieved values because they came from earlier frames or variable definitions and may belong to light/detail variants. The dark-theme values established by the PNG captures are `#121212` for the main screen and `#1F272A` for repeated cards.

### Typography

| Use observed | Typeface | Size / line height | Notes |
|---|---|---|---|
| Course-detail title | Inter Medium | 20 / 24 px | White on blue header. |
| Course metadata/selectors | Inter Medium | 14 / 24 px | White; selector gap observed at 32 px. |
| School name | Inter Medium | 16 / 24 px | White header text. |
| Level/course-card title | Inter Medium | 16 / 24 px | Dark primary text. |
| Course-card description | Inter Regular | 14 / 22 px | Neutral secondary text. |
| Level semester selector | Inter Medium | 14 / 24 px | `#606060`. |
| Department menu title | Inter Medium | 20 / 24 px | Dark text. |
| Department menu options | Inter Regular | 16 / 24 px | Dark text. |
| PDF-card label/Open | Inter Regular | 14 / 24 px | Secondary gray label; blue Open action. |
| PDF preview labels | Inter Regular | 14 / 24 px | Black, rotated approximately −54.64°. |
| iOS status-bar time | SF Pro Text Semibold | 17 / 22 px | −0.408 px letter spacing. |

### Components and assets

**Formal Figma instances seen across Vault frames**

- `StatusBar / iPhone 15` (contains the iPhone status-bar treatment).
- `Home bar/mini`.
- `Home nav component`, `Inbox nav component`, `Vault nav componenet`, `Settings nav componenet` (the misspelling is in the source layer name).
- `Create account button` in the Add past questions flow.
- Arrow-down, back/forward, download, search, plus, filter, and overflow icon instances.
- `Component 17` / `Component 18` in upload/other component states.

**Repeated visual patterns (not confirmed as linked component instances)**

- School identity/header row with school logo, overflow menu, and department selector.
- Course-level cards with level label and semester dropdown.
- Course rows with course code and description.
- Past-question/PDF cards with PDF glyph, filename, and Open pill.
- Two-step Add past questions form, field groups, dropdown menus, upload control, and success dialog.
- Document preview page and detail header.

**Assets identified in Vault subtrees**

- `image 9`: school/university logo shown in the school header.
- `image 5`: image/preview layer in the offscreen carousel group; not visible in the inspected frame renders.
- `icons8_pdf 1`: 50 × 50 px PDF glyph in file cards.
- Status-bar notch and right-side status icons.
- Back and directional arrows; down-chevron selectors.
- Vertical three-dot overflow icon.
- Download and search icons.
- Bottom-nav icons: home outline, inbox/edit-message, Vault/bookmark, and notification.
- Carousel pagination dots and home indicator.

## Navigation and interactions

### Likely user journey (inferred from labels and screen states)

1. Vault welcome → choose **Books** or **Past questions**.
2. Select/confirm school and department → browse course levels.
3. Choose level and semester → browse courses.
4. Choose a past-question year/file → open the PDF preview.
5. From course/list overflow, open **Downloads** or **Add past questions**.
6. Downloads/Search list → open a result → preview; the preview overflow offers **Download** and **Copy link** in `788:94581`.
7. Add past questions: step 1 captures school, department, title, and course code; step 2 captures semester, level, year, and PDF file; Upload leads to a success dialog.

This sequence is an interpretation of the named screens and their content. The metadata did not establish direct navigation edges between these frames.

### Explicit prototype interaction evidence

The interaction-context tool found three interaction patterns, repeated across the two boards (six occurrences total):

- Two `AFTER_DELAY → CHANGE_TO` interactions on `Component 17` instances, one per board, targeting `18:12126`.
- One `ON_CLICK → CHANGE_TO` interaction on a `Component 18` instance, one per board, targeting `102:8665`.

These are component-level interactions, not a complete screen-to-screen flow. Validate actual tap destinations and modal dismissal behavior in Figma before implementing navigation.

## Follow-up needed for a fully verified spec

To complete the requested per-screen visual audit, rerun Figma MCP after its tool-call limit resets or with sufficient Figma MCP access. Retrieve a native screenshot and `get_design_context` for each inventory frame not listed among the previously and newly inspected renders; verify the unrendered frames’ fills, typography, spacing, asset visibility, and any frame-level prototype connections. The current report intentionally separates observed data from inference.

## Additional native-screen verification

The following full-screen frames were inspected directly from native Figma 375 × 812 px screenshots. The local PNG captures are retained alongside this specification. These findings supplement the earlier frame inventory and visual-system notes; they do not replace the unverified metadata-based rows.

### Vault welcome / entry

[1048:43425](https://www.figma.com/design/7ugqitalTKRDzp95rAmnaT/INKSTRYQ?node-id=1048-43425) — [full-screen capture](1048-43425.png)

- Frame: 375 × 812 px.
- Status bar: 372 × 47 px at approximately x=2, y=0.
- Main copy starts at x=16, y=75:
  - `Welcome to you vault`, 343 × 24 px.
  - `Access books and past questions in your school`, 325 × 22 px.
- Action group is x=16, y=171, width 344 px:
  - `Books` button: 344 × 50 px.
  - `Past questions` button: 344 × 50 px.
  - 70 px vertical gap from the top of the first button to the top of the second.
- Both choices use thin blue outlines and blue 16 px text on the dark blue-grey screen. No separate icon or trailing chevron is visible.
- The bottom navigation begins at y=708:
  - 70 px navigation bar.
  - 34 px home indicator region.
- The active destination is visually represented by the filled Vault icon/blue accent; Home, Inbox, and Notification are inactive grey states.
- The page does not show a school/department header. It is a product-level entry screen before department selection.

### Vault level overview

[744:34606](https://www.figma.com/design/7ugqitalTKRDzp95rAmnaT/INKSTRYQ?node-id=744-34606) — [full-screen capture](744-34606.png)

- Frame: 375 × 812 px.
- Header: 375 × 150 px.
- Status bar: 372 × 47 px at approximately x=1, y=0.
- School identity row begins at x=17, y=60:
  - Small 32 × 32 px rounded university mark.
  - `UNICROSS` text at x=45.
  - Three-dot overflow control at approximately x=351, y=68.
- Department selector starts at x=17, y=107:
  - `Computer science` in 16 px white Medium-style text.
  - Down chevron at approximately x=144.
- Level list is x=17, y=184, width 346 px:
  - Four rows, each 346 × 60 px.
  - Vertical pitch: 72 px (60 px row plus 12 px gap).
  - Labels: `100 Level`, `200 Level`, `300 Level`, and `400 Level`.
  - Right-side `1st semester` control is 110 × 24 px.
- Row text is 16 px white and the semester text/chevron are right aligned.
- Bottom navigation: 375 × 70 px at y=708, plus a 34 px home indicator at y=778.
- The frame uses dark navy card surfaces on an almost-black background, with no visible card border in the native render.

### Course list

[744:34750](https://www.figma.com/design/7ugqitalTKRDzp95rAmnaT/INKSTRYQ?node-id=744-34750) — [full-screen capture](744-34750.png)

- Frame: 375 × 812 px.
- Header: 375 × 129 px with the status bar occupying y=0–47.
- Back control: 28 × 28 px at x=17, y=55.
- Department/title group starts at x=53, y=55:
  - `Computer science`, 238 × 24 px.
  - Selector row at y=87:
    - `100 Level`, 64 × 24 px.
    - `1st semester`, 86 × 24 px.
  - Both selectors include down chevrons.
- Course list: x=17, y=163, width 342 px.
- Five repeated course cards, each 342 × 70 px:
  - 82 px vertical pitch (70 px card plus 12 px gap).
  - Inner content begins x=25, y=173.
  - `CSC1101` is 246 × 24 px.
  - `Introduction to computer science` is 246 × 22 px and begins 28 px below the course code.
- Cards use dark navy fills and white/grey text. The fifth card ends at y=561.
- Only the 34 px home indicator appears at y=778; this detail-screen variant does not include the 70 px bottom app-navigation bar.
- The back arrow and level/semester controls are visible interactive affordances. Direct prototype targets for these controls could not be independently verified.

### Past-question year list

[744:34807](https://www.figma.com/design/7ugqitalTKRDzp95rAmnaT/INKSTRYQ?node-id=744-34807) — [full-screen capture](744-34807.png)

- Frame: 375 × 812 px.
- Header: 375 × 129 px.
- Back control at x=17, y=55.
- Title group starts at x=53:
  - `Computer science`, 208 × 24 px.
  - `CSC1101` selector and `All years` selector at y=87.
- Count block is right aligned at approximately x=273, y=67:
  - `10`
  - `Past questions`
- PDF list: x=16, y=163, width 343 px.
- Three visible cards:
  - 343 × 207 px.
  - First card y=163.
  - Second card y=386.
  - Third card y=609.
  - 16 px gap between cards.
- Each card has:
  - A 50 × 50 px PDF glyph centered above the filename.
  - `CSC1101 - 2010`, `CSC1101 - 2011`, or `CSC1101 - 2020`.
  - A 71 × 32 px white `Open` pill with blue text.
- Card fill is dark navy; the native screenshot contains no separate card border or shadow.
- Only the 34 px home indicator is visible at y=778, matching the detail-screen navigation variant.

## Screenshot-reconciled relationships and states

The following relationships are supported by frame labels and content, while direct Figma prototype wiring remains limited as noted below.

### Main relationships

1. **Vault welcome → resource type**
   - `1048:43425` presents `Books` and `Past questions` as two equal outline actions.
   - There is no school or department header in this entry frame.
2. **School and department → level overview**
   - `744:34606` shows `UNICROSS`, the selected department `Computer science`, and 100–400 Level rows.
   - `744:34654` and `788:93953` represent the alternate state where the department is `None`.
   - `744:34920` and `498:15884` are department-menu states; only the `498:15884` state has a prior detailed render.
3. **Level and semester → course list**
   - `744:34750` combines `Computer science`, `100 Level`, and `1st semester`.
   - `788:92754` is the same course-list frame with a semester dropdown open.
   - The dropdown choices visible in metadata are `1st semester` and `2nd semester`.
4. **Course → past-question year list**
   - `744:34807` applies the `CSC1101` course and `All years` filter to a three-year list.
   - `788:92831` represents the year-filter-open state.
5. **Past-question list → PDF preview**
   - Each list card exposes an `Open` pill.
   - `788:92914`, `788:92996`, `788:94535`, `788:94581`, `550:15558`, and alternate PDF frames represent preview/detail states.
6. **Overflow → Downloads and Add past questions**
   - Metadata identifies the overflow entries `Downloads` and `Add past questions`.
   - Downloads, search, search results, and PDF preview are represented by additional state frames.
7. **Add past questions**
   - Step 1 is represented by `744:35514` and `788:93177`.
   - Step 2 and its dropdown/file states are represented by `788:93240` through `788:93702`.
   - `788:93777` and `550:15354` represent upload success overlays, while the nested `vault` nodes are empty and are not standalone screens.

### Verified vs. unverified relationships

- Verified content relationships: the frame labels and visible text establish which course, department, level, semester, year, and file values belong together.
- Not verified: exact prototype routes, transition styles, back/history behavior, overlay dismissal behavior, and press/selected/focus states. Existing interaction evidence is component-level only.
- Do not implement navigation edges solely from the board’s visual sequence or frame placement.

## Screenshot-derived layout and scrolling notes

These observations apply only to the four native PNG captures listed above.

- All four captures are 375 × 812 px and match the Figma frame size.
- The dark screen background in the captured frames is visually `#121212` (RGB 18, 18, 18), and the repeated card surface is visually `#1F272A` (RGB 31, 39, 42).
- The shared blue header is `#3E6BB5` (RGB 62, 107, 181). Active blue text and outlines are `#5796FF` or a closely related blue render; exact active-token behavior is recorded under the existing token-drift note.
- The native renders show no visible scrollbar or custom scroll indicator in the level, course, or PDF-year lists.
- The verified course list is 398 px tall at y=163 and has 5 cards of 342 × 70 px; it fits entirely within the 812 px viewport, with only the home indicator below it.
- The verified PDF-year list is 653 px tall at y=163; three 343 × 207 px cards occupy y=163–816, so the last card reaches near or slightly past the bottom viewport edge. The PNG does not establish whether this frame scrolls independently or clips at the device frame.
- The welcome screen has no scroll content in the native capture.
- No desktop/tablet viewport or dynamic responsive layout is represented in the inspected files; every inventory frame remains 375 × 812 px.

## Verified screenshots and remaining limitations

The four captures above are the additional native screenshots verified in this pass. Full-screen screenshots and frame dimensions for the welcome, level, course, and PDF-year screens are now confirmed.

The existing Starter-plan tool-call limit prevented additional native screenshot/context calls in the same pass. The following main screen groups remain metadata-only unless they receive a later native render:

- Department menu and `None` department states.
- Downloads and search/search-results states.
- PDF preview and overflow menus.
- Step 1 and step 2 of Add past questions, dropdown states, selected-file state, and upload success dialog.
- Empty Vault and alternate screen iterations.

Do not treat the metadata-only descriptions for those groups as pixel-verified. The four native captures also do not establish complete prototype wiring: tap targets and destination edges should remain unconfirmed until interaction-context data is available at frame/subtree level.

## Original interactive prototype inspection

The prototype URL was opened in a browser at the requested start node `1112:26354`. Figma MCP session creation succeeded, but live `get_metadata`, `get_interaction_context`, and `get_screenshot` calls were blocked by the Starter-plan tool-call limit. The prototype was therefore inspected through the browser presentation only; it was not possible to obtain native MCP interaction-context records or MCP screenshots for the remaining flows.

### Verified prototype presentation

- The browser presentation resolved to the `1137:73952` PDF-card frame and retained `1112:26354` as the prototype starting-point parameter.
- Corresponding frame: `1137:73952`, iPhone 13 mini presentation inside an iPhone viewport.
- Captures:
  - [prototype-start-1112-26354.png](prototype-start-1112-26354.png)
  - [prototype-current-1137-73952.png](prototype-current-1137-73952.png)
- The frame shows the light PDF-card variant:
  - Blue course/header region at the top.
  - `CSC1101` and `All years` selectors.
  - `10` / `Past questions` count at the right.
  - Three visible 343 × 207 px-style PDF cards.
  - White card surfaces.
  - 50 px PDF glyph, centered filename, and a white `Open` pill with blue text.
- The prototype is scrollable by viewport/canvas interaction if the third card is below the visible area, but independent scroll container behavior was not exposed by browser DOM and was not verified by MCP.
- Repeated browser-coordinate clicks on the visible `Open` control did not produce an observable frame change. This cannot be interpreted as proof that the control has no interaction because the browser presentation may require a different hit target or the prototype connection may not be active in the tested route.

### Interaction and navigation gaps not resolved

The following items remain unverified from MCP interaction context:

- Complete screen-to-screen navigation graph and transition style.
- Search entry, search submit, result selection, and clear/back behavior.
- Download action and success/error feedback.
- PDF overflow menu open state and `Download` / `Copy link` actions.
- Add past questions step 1 and step 2 validation, dropdown states, file selection, Upload disabled/enabled state, and success overlay.
- Pressed, hover, focus, disabled, and selected component states.
- Independent scrolling, overscroll, and content that continues below the viewport.
- Desktop/tablet or other responsive layouts. No non-375 × 812 responsive frame was exposed in the verified browser presentation.
- Exact prototype destinations and back/history behavior.

### Blue-50 resolution

- The browser prototype’s PDF-card `Open` controls use blue text on a white pill; no blue-50 tinted card action surface is visible.
- The earlier blue-50 drift remains unresolved as a token definition: board `428:16229` reports `#EEF5FF` while board `744:34593` reports `#E6EAEE`.
- MCP variable or design-context retrieval could not be completed for the prototype in this pass, so the intended canonical blue-50 token is not verified and must not be selected from either board value alone.

### Continuation inspection result

The MCP route reports that the Figma server is connected, but the prototype interaction, metadata, design-context, and screenshot tools are not exposed by the active MCP session configuration. Direct calls and repeated prototype navigation cannot therefore be used as verified interaction evidence.

- No additional navigation destination or transition has been confirmed.
- No additional search, download, PDF-overflow, Add past questions, upload, pressed, or disabled behavior has been confirmed.
- The shared browser prototype remains usable for visual presentation only in the `1137:73952` state, and it can lose the frame and enter a loading state during navigation attempts.
- Existing metadata and previously retrieved frames remain the only frame-level inventory evidence. They must not be promoted to prototype-wiring evidence without MCP interaction context or a stable prototype navigation trace.

## Flutter visual verification

The five main verified screens were rendered in Flutter at an exact 375 × 812 test surface and captured as visual goldens:

- [flutter-vault-entry-golden.png](flutter-vault-entry-golden.png)
- [flutter-vault-levels-golden.png](flutter-vault-levels-golden.png)
- [flutter-vault-courses-golden.png](flutter-vault-courses-golden.png)
- [flutter-vault-past-questions-golden.png](flutter-vault-past-questions-golden.png)
- [flutter-vault-preview-golden.png](flutter-vault-preview-golden.png)

### Verified geometry corrections

- Vault entry content now starts at y=75, with 16 px horizontal gutters and 344 px action widths.
- Vault level cards remain 346 × 60 px with 12 px gaps at y=184 and below.
- The 129 px course/detail headers place course content at y=163.
- Course cards remain 342 × 70 px with 12 px gaps.
- Past-question cards use 343 × 207 px geometry with 16 px gaps.
- The PDF preview sheet uses x=16, y=154, width 343 px, height 544 px.
- Detail screens use the 34 px home-indicator region at y=778.
- Level/course/PDF rows no longer have verified-layout overflow at 375 × 812.

### Visual assumptions corrected

- The department picker is a compact white popup menu beneath the department selector. It replaces the earlier bottom-sheet assumption and preserves the verified department option names.
- Past-question cards use the dark native 744-board card surface and no card border. The verified native year-list frame was used over the conflicting browser-only light-card presentation.
- The PDF glyph uses a small local Flutter vector-style document because no exact PDF asset file was supplied in `assets/`. It preserves the 50 px size and blue document treatment; exact source artwork remains unverified.
- The PDF preview uses the verified 343 × 544 px white sheet and an approximately −54.64-degree `PAST QUESTIONS` label. The preview body beyond that label and file-specific page artwork remains unverified.

## Final direct fidelity review

The following original Figma PNG references were directly compared against the corresponding Flutter golden captures at 375 × 812:

- [1048:43425](1048-43425.png) ↔ [flutter-vault-entry-golden.png](flutter-vault-entry-golden.png)
- [744:34606](744-34606.png) ↔ [flutter-vault-levels-golden.png](flutter-vault-levels-golden.png)
- [744:34750](744-34750.png) ↔ [flutter-vault-courses-golden.png](flutter-vault-courses-golden.png)
- [744:34807](744-34807.png) ↔ [flutter-vault-past-questions-golden.png](flutter-vault-past-questions-golden.png)

### Direct-comparison corrections

- The past-question screen body is now `#1F272A`, matching the native dark 744-board surface.
- Past-question cards retain the same `#1F272A` surface and 12 px corner radius, with no border or shadow.
- The PDF card content is vertically aligned from y=203 relative to the first card: 50 px PDF glyph, 12 px gap, 24 px filename row, 19 px gap, and a 32 px Open pill.
- The filename label uses neutral-700 `#777777` rather than the previously assumed light-grey value.
- The PDF card is 343 × 207 px with 16 px gaps, and the first card begins at y=163.

### Direct-comparison remaining discrepancies

- The Flutter goldens do not contain live text from a font-loaded test surface; those captures are layout/geometry goldens and must not be used as typography proof. The code uses Inter, consistent with the Figma typography specification.
- `flutter-vault-preview-golden.png` has no original Figma preview PNG available under `design-references/vault/` for direct pixel comparison. The 343 × 544 px sheet and rotated `PAST QUESTIONS` label are based on the written specification and the previously listed metadata, not a directly compared preview reference.
- Department selector: no verified native PNG of the open popup/menu was available for direct comparison. The implementation uses the verified department option names, but exact menu position, dimensions, corner radius, shadow, and interaction transition remain unspecified.
- The PDF glyph is a local custom drawn approximation; exact Figma `icons8_pdf 1` asset artwork could not be matched from a directly available source image.
- Platform status-bar rendering remains a system/Flutter treatment rather than a separately drawn Figma status-bar component. Its exact thickness and icon geometry should remain a native-platform difference.

## 2026-12-31 continuation status

- A continuation attempt was made against the existing Figma file for `550:15558`, `498:15884`, and `510:16606`.
- The Figma MCP returned a Starter-plan tool-call-limit error for screenshot, design-context, interaction-context, and asset-download calls. No new findings, screenshots, or exportable assets were retrieved from this attempt.
- The only interaction-context response received was for `550:15558`; it reported `sources: []`, `total: 0`, and `emitted: 0`, so it established no verified interaction.
- Not retrievable in this pass:
  - Original screenshot and layout/typography/artwork/control details for PDF preview `550:15558`.
  - Verified popup interaction, position, dimensions, styling, or transition details for department selector `498:15884`.
  - Exact exportable artwork status or assets for PDF artwork `510:16606`.
  - New screenshots or interaction verification for Books screens.
  - New screenshots or interaction verification for Past-question search, downloads, overflow menus, submit/upload flows, and upload success feedback.
  - Navigation destinations, pressed states, disabled states, and scrolling behavior beyond previously documented evidence.
