# Vault design specification

## Coverage and confidence

This specification consolidates the Vault frames found on the Figma `Design` page in the `Vault frame` boards `428:16229` and `744:34593`.

- The page metadata contains **62 full-screen Vault frames**, all 375 × 812 px. Two additional nodes named `vault` (`550:15431`, `788:93937`) are empty nested layers inside upload-success screens, not separate screens.
- The 62 frames are split across the two boards: 30 under `428:16229` and 32 under `744:34593`.
- Full native screenshots and detailed design contexts were retrieved for `481:15681`, `498:15884`, `502:16142`, and `510:16606`. The requested PDF preview `550:15558` was also inspected in the preceding Figma review.
- Metadata was retrieved for the full frame inventory. It contains layer names, types, positions, and dimensions, but not every frame’s fills or text styles.
- Figma interaction summaries and variable definitions were retrieved for both boards.
- **Important limitation:** the connected Figma Starter-plan tool-call limit was reached before per-screen screenshots and detailed contexts could be retrieved for the remaining frames. Consequently, rows below identify every full-screen frame from metadata, but styling and interactions for unrendered frames are not independently verified. Do not treat inferred flow order as confirmed prototype wiring.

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

To complete the requested per-screen visual audit, rerun Figma MCP after its tool-call limit resets or with sufficient Figma MCP access. Retrieve a native screenshot and `get_design_context` for each inventory frame not listed among the five inspected renders; verify the unrendered frames’ fills, typography, spacing, asset visibility, and any frame-level prototype connections. The current report intentionally separates observed data from inference.
