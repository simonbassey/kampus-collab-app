# Vault UI reference and implementation specification

## Source of truth and scope

The 36 PNGs in [`screens/`](screens/) are the screen-by-screen references for the six Vault workflows below. The matching 36 SVGs in [`assets/`](assets/) are same-sized, 375 x 812 Figma frame exports, not a collection of standalone icons. Several include embedded book-cover images. Build the interfaces from Flutter widgets; do not use a PNG or a full-screen SVG as a screen background.

These exports supersede the previous dark-themed Vault screens and any old Vault visual descriptions or goldens. Do not retain or blend the old dark palette into the new UI. Follow each reference's light surfaces, blue headers/actions, typography, spacing, cards, and visible states. The screen files show iPhone status/home-bar chrome; use the platform safe areas rather than drawing that chrome as app content.

The exported bottom bar reads Home, Inbox, Vault, Notification. The application requirement takes precedence: retain the shared **Home, Inbox, Vault, Ask AI** navigation and make it work from Vault. Do not add Notification as a Vault destination.

## Reference catalogue

Each SVG named in the last column corresponds to the same-numbered PNG for that screen. “Screen” is the exported state, not a claim about a separate Flutter route.

### 1. Access books

| Screen reference | Screen/state shown | Relevant SVG |
| --- | --- | --- |
| [access-books-screen1.png](screens/access-books-screen1.png) | Vault welcome: “Books” and “Past questions” entry choices. | [access-books-asset1.svg](assets/access-books-asset1.svg) |
| [access-books-screen2.png](screens/access-books-screen2.png) | Books landing: search affordance, currently-reading carousel, popular titles, “See more”, and “Add to library” actions. | [access-books-asset2.svg](assets/access-books-asset2.svg) |
| [access-books-screen3.png](screens/access-books-screen3.png) | “My Library”: book search, shelf count/cards, and “Add shelf”. | [access-books-asset3.svg](assets/access-books-asset3.svg) |
| [access-books-screen4.png](screens/access-books-screen4.png) | “Books Of Wisdom” shelf: book search and cover grid. | [access-books-asset4.svg](assets/access-books-asset4.svg) |
| [access-books-screen5.png](screens/access-books-screen5.png) | “Popular” list: cover, title, author, rating stars, and “Add to library” per item. | [access-books-asset5.svg](assets/access-books-asset5.svg) |
| [access-books-screen6.png](screens/access-books-screen6.png) | Book detail/description text for the selected title. | [access-books-asset6.svg](assets/access-books-asset6.svg) |

### 2. Access downloaded past questions

| Screen reference | Screen/state shown | Relevant SVG |
| --- | --- | --- |
| [access-downloaded-past-question-screen1.png](screens/access-downloaded-past-question-screen1.png) | UNICROSS Vault department/level landing with the shared-looking bottom bar. | [access-downloaded-past-question-asset1.svg](assets/access-downloaded-past-question-asset1.svg) |
| [access-downloaded-past-question-screen2.png](screens/access-downloaded-past-question-screen2.png) | Overflow menu over the level landing; actions are “Downloads” and “Add past questions”. | [access-downloaded-past-question-asset2.svg](assets/access-downloaded-past-question-asset2.svg) |
| [access-downloaded-past-question-screen3.png](screens/access-downloaded-past-question-screen3.png) | Department “Downloads” list: question-paper cards with title/year and “Open”; search affordance in the header. | [access-downloaded-past-question-asset3.svg](assets/access-downloaded-past-question-asset3.svg) |
| [access-downloaded-past-question-screen4.png](screens/access-downloaded-past-question-screen4.png) | Opened PDF/document view with a course/year header and document area. | [access-downloaded-past-question-asset4.svg](assets/access-downloaded-past-question-asset4.svg) |

### 3. Access past questions

| Screen reference | Screen/state shown | Relevant SVG |
| --- | --- | --- |
| [access-past-question-screen1.png](screens/access-past-question-screen1.png) | Vault department landing before a department is selected. | [access-past-question-asset1.svg](assets/access-past-question-asset1.svg) |
| [access-past-question-screen2.png](screens/access-past-question-screen2.png) | “Select department” picker expanded over the landing. | [access-past-question-asset2.svg](assets/access-past-question-asset2.svg) |
| [access-past-question-screen3.png](screens/access-past-question-screen3.png) | Selected department and 100–400 Level rows, each showing a semester selector. | [access-past-question-asset3.svg](assets/access-past-question-asset3.svg) |
| [access-past-question-screen4.png](screens/access-past-question-screen4.png) | Level overview with 100–400 Level and semester values. | [access-past-question-asset4.svg](assets/access-past-question-asset4.svg) |
| [access-past-question-screen5.png](screens/access-past-question-screen5.png) | Course list for Computer science / 100 Level; semester menu shows first and second semester. | [access-past-question-asset5.svg](assets/access-past-question-asset5.svg) |
| [access-past-question-screen6.png](screens/access-past-question-screen6.png) | Course past-question cards, course selector, “All years” selector, count, and “Open” actions. | [access-past-question-asset6.svg](assets/access-past-question-asset6.svg) |
| [access-past-question-screen7.png](screens/access-past-question-screen7.png) | Past-question year menu expanded over the cards. | [access-past-question-asset7.svg](assets/access-past-question-asset7.svg) |
| [access-past-question-screen8.png](screens/access-past-question-screen8.png) | Past-question cards with course/year selectors in their closed state. | [access-past-question-asset8.svg](assets/access-past-question-asset8.svg) |
| [access-past-question-screen9.png](screens/access-past-question-screen9.png) | Opened past-question PDF/document view with course/year header. | [access-past-question-asset9.svg](assets/access-past-question-asset9.svg) |

### 4. Add past question

| Screen reference | Screen/state shown | Relevant SVG |
| --- | --- | --- |
| [add-past-question-screen1.png](screens/add-past-question-screen1.png) | Step 1 form, empty School name, Department, Course title, and Course code fields; Continue disabled. | [add-past-question-asset1.svg](assets/add-past-question-asset1.svg) |
| [add-past-question-screen2.png](screens/add-past-question-screen2.png) | Step 1 with suggested/selected school, department, course title, and code; Continue enabled. | [add-past-question-asset2.svg](assets/add-past-question-asset2.svg) |
| [add-past-question-screen3.png](screens/add-past-question-screen3.png) | Step 2 with the Semester options open. | [add-past-question-asset3.svg](assets/add-past-question-asset3.svg) |
| [add-past-question-screen4.png](screens/add-past-question-screen4.png) | Step 2 form with semester selected; Level, Year, PDF file, and Upload controls visible. | [add-past-question-asset4.svg](assets/add-past-question-asset4.svg) |
| [add-past-question-screen5.png](screens/add-past-question-screen5.png) | Level menu expanded (100–600 Level). | [add-past-question-asset5.svg](assets/add-past-question-asset5.svg) |
| [add-past-question-screen6.png](screens/add-past-question-screen6.png) | Step 2 with 100 Level selected and the Year field still unset. | [add-past-question-asset6.svg](assets/add-past-question-asset6.svg) |
| [add-past-question-screen7.png](screens/add-past-question-screen7.png) | Year menu expanded with year choices. | [add-past-question-asset7.svg](assets/add-past-question-asset7.svg) |
| [add-past-question-screen8.png](screens/add-past-question-screen8.png) | Step 2 with semester, level, and year selected; no file selected. | [add-past-question-asset8.svg](assets/add-past-question-asset8.svg) |
| [add-past-question-screen9.png](screens/add-past-question-screen9.png) | Step 2 with a PDF file selected and Upload enabled. | [add-past-question-asset9.svg](assets/add-past-question-asset9.svg) |
| [add-past-question-screen10.png](screens/add-past-question-screen10.png) | Upload in progress, shown by a spinner on the Upload action. | [add-past-question-asset10.svg](assets/add-past-question-asset10.svg) |
| [add-past-question-screen11.png](screens/add-past-question-screen11.png) | Success dialog: “Past question successfully added” and Close. | [add-past-question-asset11.svg](assets/add-past-question-asset11.svg) |
| [add-past-question-screen12.png](screens/add-past-question-screen12.png) | Return to the selected-department level landing after upload. | [add-past-question-asset12.svg](assets/add-past-question-asset12.svg) |
| [add-past-question-screen13.png](screens/add-past-question-screen13.png) | Level landing with the overflow menu open, including “Downloads” and “Add past questions”. | [add-past-question-asset13.svg](assets/add-past-question-asset13.svg) |

### 5. Search books

| Screen reference | Screen/state shown | Relevant SVG |
| --- | --- | --- |
| [search-books-screen1.png](screens/search-books-screen1.png) | Book search results with title/author/genre hint, filter affordance, cover, title, author, rating, and “Add to library”. | [search-books-asset1.svg](assets/search-books-asset1.svg) |
| [search-books-screen2.png](screens/search-books-screen2.png) | Book-search filter menu: Author, Genre, and Title. | [search-books-asset2.svg](assets/search-books-asset2.svg) |

### 6. Search past questions

| Screen reference | Screen/state shown | Relevant SVG |
| --- | --- | --- |
| [search-past-question-screen1.png](screens/search-past-question-screen1.png) | Past-question search field in its empty state. | [search-past-question-asset1.svg](assets/search-past-question-asset1.svg) |
| [search-past-question-screen2.png](screens/search-past-question-screen2.png) | Query entered and a matching question-paper card with an “Open” action. | [search-past-question-asset2.svg](assets/search-past-question-asset2.svg) |

## Navigation and interactions shown

The exports show these journeys and control states; they do not define additional screens or backend behavior.

The shared bottom navigation shows the central create-post action only on Home/Feed. Inbox, Vault, and AsqAI retain the four navigation destinations with the remaining items distributed evenly. Vault course and past-question routes must accept fresh selection arguments on repeated navigation; preserve the existing programme, course-code, and exam-year API filters and empty states.

- **Books:** Vault welcome → Books landing. The landing exposes search, currently-reading/popular content, a Library link, “See more”, and “Add to library”. My Library exposes shelf search and “Add shelf”; opening a shelf shows its books and search. The Popular list exposes book details/content and “Add to library”. Search results expose Author/Genre/Title filters.
- **Past questions:** Vault department landing → choose a department → choose a level and semester → choose a course → browse question-paper cards → choose a year or All years → Open. The overflow menu offers Downloads and Add past questions.
- **Downloads:** overflow menu → Downloads → Open a listed document.
- **Add past questions:** overflow menu → two-step form. Step 1 collects school, department, course title, and course code; Continue leads to Step 2. Step 2 collects semester, level, year, and a PDF; Upload shows progress and then a success dialog with Close. The depicted success path returns to the department level landing.
- **Search past questions:** open the search field, enter a query, review matching question-paper results, and Open a result.
- Back arrows, dropdown menus, and visible buttons should behave as shown. The past-question flow uses the supported program, course-code, and exam-year filters; level and semester selections remain visible context because the API has no corresponding filters or agreed `academicSession` mapping. The images do not establish search debounce rules, shelf-edit/delete actions, an in-app PDF renderer, or any other unshown interaction; do not invent these.

## Existing Flutter implementation to reuse or replace

| Concern | Existing implementation | Guidance for the redesign |
| --- | --- | --- |
| Vault pages and widgets | [`lib/pages/vault/vault_screens.dart`](../../lib/pages/vault/vault_screens.dart): `VaultEntryScreen`, `VaultLevelScreen`, `VaultCourseScreen`, `VaultPastQuestionsScreen`, `VaultSearchPastQuestionsScreen`, `VaultPdfPreviewScreen`, headers/cards, and `VaultPdfIcon`; [`lib/pages/vault/vault_books_screens.dart`](../../lib/pages/vault/vault_books_screens.dart): Books landing, search/filter states, My Library, shelf, Popular, and book-details routes. | Vault screens use the light references, catalog-backed department/program choices, semester and level menus, paged resource lists, search, course/year selectors, and existing file access. Book screens preserve reference layout/navigation while showing truthful unavailable states until catalogue/library data exists. Level/semester choices are not sent as unsupported filters. |
| Shared navigation | [`lib/widgets/custom_bottom_navbar.dart`](../../lib/widgets/custom_bottom_navbar.dart), used by Feed, Inbox, AsqAI, and the Vault entry/level shell. It has Home index 0, Inbox index 1, Vault index 3, Ask AI index 4, and a center create-post action on Feed only. | Reuse this component and preserve its section routing. The separate, inert Vault-only bar has been removed. |
| GetX routing and bindings | [`lib/routes/app_pages.dart`](../../lib/routes/app_pages.dart) registers `/vault`, `/vault/books`, `/vault/books/search`, `/vault/books/library`, `/vault/books/shelf`, `/vault/books/popular`, `/vault/books/details`, `/vault/levels`, `/vault/courses`, `/vault/past-questions`, `/vault/search-past-questions`, `/vault/downloads`, `/vault/preview`, and `/vault/add-past-question`. [`lib/bindings/app_binding.dart`](../../lib/bindings/app_binding.dart) lazily registers `VaultController`. | Keep GetX route navigation and the existing binding. Book search accepts a query and filter selection but cannot load results without a catalogue API. |
| Add past-question form | [`lib/pages/vault/vault_add_past_question_screen.dart`](../../lib/pages/vault/vault_add_past_question_screen.dart) implements the two-step required fields, semester/level/year selectors, PDF-only file selection, and honest unavailable-upload state. | The school and department are prefilled from the selected institution/program when available. Do not connect submission until the backend contract and field mappings are confirmed. |
| Theme and icons | [`lib/main.dart`](../../lib/main.dart) sets Inter as the default font, Monda display/title styles, and a blue seed color. Existing shared SVG icons are in `assets/icons/`; [`lib/widgets/safe_svg.dart`](../../lib/widgets/safe_svg.dart) wraps `flutter_svg`. | Follow the exports' light Vault palette and per-screen composition rather than `VaultColors.screen`/`card` dark values. Keep typography consistent with the app theme where it matches the references. Use actual widgets for layout and controls. |
| Academic selectors | [`lib/services/academic_service.dart`](../../lib/services/academic_service.dart), [`lib/models/institution_model.dart`](../../lib/models/institution_model.dart), [`lib/models/faculty_model.dart`](../../lib/models/faculty_model.dart), and [`lib/models/program_model.dart`](../../lib/models/program_model.dart) support institution/faculty/program catalog data. | The landing uses the profile's institution and lists its active catalog programs. A selected `ProgramModel.id` is passed only as the existing Vault `programmeId` filter. The catalog does not provide Vault level, semester, or exam-year option sets. |
| Vault state and data access | [`lib/controllers/vault_controller.dart`](../../lib/controllers/vault_controller.dart) loads/paginates resources, filters by supported query values, collects exam years, and requests resource/file access through [`lib/repositories/vault_repository.dart`](../../lib/repositories/vault_repository.dart). | Preserve this controller/repository/service path. The course list derives from paged `question_paper` resources for the selected program; course-code and exam-year selections use existing filters, and Open keeps the expiring file-access flow. |
| Resource and access models | [`lib/models/vault_resource_model.dart`](../../lib/models/vault_resource_model.dart) models resources, paged results, and expiring file-access URLs. | Preserve these compatible contracts. Do not assume book-specific metadata or upload fields exist in this resource model. |
| Tests | [`test/pages/vault_screens_test.dart`](../../test/pages/vault_screens_test.dart), [`test/pages/vault_books_screens_test.dart`](../../test/pages/vault_books_screens_test.dart), [`test/pages/vault_add_past_question_screen_test.dart`](../../test/pages/vault_add_past_question_screen_test.dart), [`test/controllers/vault_controller_test.dart`](../../test/controllers/vault_controller_test.dart), [`test/services/vault_api_service_test.dart`](../../test/services/vault_api_service_test.dart), and [`test/pages/vault_visual_test.dart`](../../test/pages/vault_visual_test.dart). | API/controller tests continue to protect the existing integration. Workflow tests cover navigation, unsupported catalogue/library states, and the add form. |

The SVG exports are under `design-references/vault/assets/`, which is not currently listed in the Flutter asset directories in `pubspec.yaml` (only `assets/`, `assets/images/`, and `assets/icons/` are listed). If an individual supplied SVG element is reused in the implementation, register the required asset path. The SVGs are full-frame compositions, so avoid loading them wholesale as UI. Existing `assets/icons/` provides the app navigation icons independently.

## Vault API integration and design gaps

### Existing client contract

[`lib/constants/api.dart`](../../lib/constants/api.dart) and [`lib/services/vault_api_service.dart`](../../lib/services/vault_api_service.dart) currently expose:

| Operation | Existing request/response contract | Design fit |
| --- | --- | --- |
| List/search resources | `GET /api/vault/resources`; optional `search`, `category`, `courseCode`, `examYear`, `programmeId`, `academicSession`, `tag`, `page`, and `pageSize` query parameters. `data` contains `items`, `totalCount`, `page`, `pageSize`, and `hasMore`. | Supports existing paged Vault-resource lists and parts of past-question search/filtering. |
| Resource detail | `GET /api/vault/resources/{id}`. The resource model includes `resourceType`, `title`, `description`, `fileName`, `fileSizeBytes`, `uploadedAt`, `moderationState`, institution/program IDs, course code/title, academic session, exam year, category, tags, and rejection reason. | Provides generic academic-material/question-paper metadata; it is not a book-catalog or library-membership contract. |
| File access | `GET /api/vault/resources/{id}/file-access`; returns a URL and `expiresAt`. Existing preview code refreshes expired access and opens the URL externally. | Reusable for the visible Open actions when the resource exists and the user is authorized. It supplies access to a resource, not a downloaded-items listing or an in-app PDF reader. |

Requests use the existing authenticated `ApiService`; the service checks the `{success: true, data: ...}` response envelope and reports API errors. Keep this working integration.

### Genuine limitations against the exports

- **No Vault create/upload contract is implemented.** There is no Vault POST/multipart resource-create endpoint in `ApiConstants`, `VaultApiService`, `VaultRepository`, or `VaultController`. The Add past questions form needs a PDF upload plus school/department/course/semester/level/year metadata and a success response; none is represented by the current Vault client contract.
- **The generic image uploader is not a substitute.** `ImageUploadService` posts images to `/api/uploads/image`, accepts JPEG/PNG/WebP only, and returns a public image URL. The form now uses `file_picker` for PDF-only selection, but there is still no Vault PDF upload flow or create endpoint in the client.
- **Several add-form values do not map cleanly to the resource model.** `examYear`, `courseCode`, `courseTitle`, `institutionId`, and `academicProgramId` exist; `academicSession` is a string, but no agreed mapping for the design's semester/level values is encoded. School/department labels are not themselves a resource field. Confirm the server's accepted create payload and field semantics before implementing submission; do not fabricate them from the UI labels.
- **No downloaded/library ownership API is present.** Resource list/detail/file-access do not identify a user's downloaded question papers, saved books, current-reading state, shelves, or books added to a library. A local or backend persistence contract is needed for those depicted states; no existing Vault client method provides it.
- **No book catalog contract is present.** The current model has no author, genre, rating, cover URL, reading progress, or shelf metadata. `academic_material` resources could potentially supply generic book titles/files, but cannot reproduce the Books landing, catalog search/filtering, library, shelf, ratings, and add-to-library actions without additional data/API support.
- **Academic filters are only partially represented.** The resource query supports `programmeId`, `courseCode`, `examYear`, `academicSession`, category, tag, and free-text search. The profile and catalog identify an academic program, so the UI's selected program is sent through the existing `programmeId` filter. The API has no dedicated department, level, or semester filter; level/semester are not sent, and `academicSession` is not used because no mapping from the visible semester labels is defined. The API's `search` matching semantics are also not defined in the client.
- **Course/year choices are derived from paged resources.** There is no separate course or exam-year facet endpoint. The selectors and displayed question-paper count reflect resources loaded so far and can expand as pagination continues; the generic `totalCount` cannot be assumed to count only question papers.
- **Past-question listing and opening are supported, with caveats.** Existing paging, course-code/program/year filters, and expiring file access can support much of Access past questions and Search past questions. A distinct Downloads view still needs a source of “downloaded” membership; merely querying all `question_paper` resources is not equivalent.

These are gaps in the repository's current client contracts; this inspection does not establish whether an undocumented server endpoint exists. Confirm the server contract before promising upload, library, or download persistence.

## Phase implementation status and remaining sequence

Phase 1 is implemented: existing Vault routes use the light Vault palette, the entry, level landing, and Books landing use the app's shared bottom navigation, Vault can navigate to Home, Inbox, and Ask AI, Feed can open Ask AI, and AsqAI can navigate across the shared sections. The create-post action appears only on Feed. Nested Vault routes retain their current resource/controller behavior and use light surfaces/platform safe areas. Book search, library/shelf data, downloaded-items listing, and upload remain unsupported by the current API; the Books workflow presents explicit unavailable states rather than fabricated content. Phase 2 currently provides only the Downloads route and honest unavailable state described below. Phase 4 provides the form and local PDF selection, but upload remains unavailable pending an authoritative backend contract.

Phase 2 is partially implemented: the department overflow menu opens a light Downloads screen and the screen does not misrepresent all question papers as downloads. The client has no downloaded-items endpoint or local download persistence, so the screen displays that limitation instead of fabricated records. Opening an authorized resource remains supported by the existing `/vault/preview` route, which obtains/refreshes file access through the existing API integration and launches the PDF externally. This is not a downloaded-items source or an in-app PDF renderer. The exported SVGs for this workflow are full-screen compositions, not standalone icons; use them as reference only, not as widget/background assets.

Phase 3 is implemented: the department selector uses the current profile's institution and existing academic catalog; level rows and semester selectors lead to course lists; course and year menus apply the supported Vault filters; and question-paper Open actions pass resource IDs plus course/year context to the existing expiring file-access flow. The level and semester values are UI context only, with a visible notice that the API does not filter by them. Course/year options and the displayed count are derived from paged records, so they may expand as more pages load. Matching SVG exports are full-screen compositions, so they remain references rather than screen backgrounds.

Phase 4 is partially implemented: the department overflow action opens a two-step light form, prefilled with the selected institution and program when available. Required school/department/course fields, the depicted semester and 100–600 level selectors, the year choices shown in the exports, and PDF-only file selection are implemented. The PDF can be selected locally but is not uploaded or persisted. The configured backend's Swagger URLs could not be reached during this phase, and no authoritative server upload contract was available in the repository; therefore no request, progress state, success dialog, or return-after-success behavior is fabricated. The form states that the file was not submitted. Before completing the depicted upload path, obtain the supported endpoint, content type/field names, metadata mappings (especially semester and level), and success/error response contract.

The Access books screens are implemented as reference-aligned Flutter layouts with working landing → Popular/My Library navigation and route-ready shelf/details screens. No book catalogue, reading-progress, shelf, or library data is available in the current API, so the landing, shelf, Popular, and details views explain the limitation instead of displaying reference/example books as real records. Search and Add shelf actions report that they are unsupported; no shelf or library state is persisted. The matching SVGs are full-frame compositions, so they remain visual references rather than screen backgrounds.

Phase 6 (Search books) is implemented as UI only: the Books landing search affordance opens the search route, the results layout presents an explicit unavailable state, and the Author, Genre, and Title filter menu retains the selected UI state. The current query and filter do not trigger an API request because no book catalogue/search contract is confirmed. No reference titles/covers, fake results, or Add to library persistence are shown.

Implementation sequence and current status:

1. **Access books — UI implemented, data unavailable:** the light Books landing, currently-reading/Popular sections, My Library, shelf, Popular, and book-details views and depicted navigation are in place. The current API has no confirmed catalogue or library contract, so the screens do not invent book/shelf records or persist Add shelf/Add to library actions. Connect real data and enable those actions only after the backend contracts are confirmed.
2. **Access downloaded past questions:** complete the depicted downloads list/document-open path only after an authoritative downloaded-items source exists. Reuse existing question-paper display/file access where possible; do not present all papers as downloads.
3. **Access past questions — implemented:** department/program, level, semester, course, year, and document-open path. The backend still needs level/semester filters and a confirmed semester mapping before those choices can constrain results.
4. **Add past question — partially implemented:** the two-step form, required fields, selectors, PDF picking, and unavailable-submission state are implemented. Complete upload progress, success dialog, and depicted return path only after the backend confirms the PDF upload/create endpoint, payload, response, and metadata mappings. Reuse academic catalog lookup where its identifiers match the form.
5. **Search books — UI implemented, data unavailable:** the search route, results-unavailable layout, and Author/Genre/Title filter states are in place. Connect query/filter behavior and real result cards only after a catalogue/search contract is confirmed; do not add sample books or persistence.
6. **Search past questions — implemented:** the light search screen submits non-empty queries through the existing resource search/paging path, displays only question-paper resources, and opens results through existing expiring file access. The shared bottom navigation is present and routes back to the Vault root. The backend's search matching semantics remain unspecified; do not add unsupported filters or treat generic resource counts as question-paper counts.

Keep the supplied PNGs as visual references and update Vault widget tests against each new workflow as it is implemented.
