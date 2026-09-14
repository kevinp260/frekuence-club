# Post-Phase-2 guarded production deployment command validation

Validated on 2026-09-14 in the local `main` worktree based on
`30589038d5eb19cc7a9dae3b17cebcf9389e9dae`. This operations-only change adds a root
`make deploy-prod` façade over the existing production sequence. It does not change application
behavior, container startup commands, routes, data models, API contracts, security policy, event
content, or topology.

## Deployment safeguards covered

- The command deploys only a clean checked-out commit and uses its full Git SHA as the default
  immutable tag for gateway, web, backend, migrations, and static collection.
- A protected production environment file, explicit loopback port, production Django security
  settings, exact private API origin, non-placeholder secrets/database credentials, public host,
  trusted HTTPS origin, and an absolute non-temporary backup destination are fail-closed
  preconditions.
- The wrapper builds and validates images before starting private PostgreSQL, then creates a
  matched custom-format database dump and media archive with checksums before running any
  migration. Migration inspection, migration application, and static collection remain explicit
  ordered jobs rather than application-startup side effects.
- Post-start checks cover all four internal health endpoints, the exact loopback gateway binding,
  Albanian and English pages, events, sitemap, public API, a real 404, and ETag/304 behavior.
  Failure never invokes a volume-removal operation or silently rolls back a potentially migrated
  database.
- Architecture regression coverage fixes the backup/migration/static/start ordering and verifies
  that the one release tag remains in scope. The deployment itself was intentionally not executed
  against local development state or represented as a production deployment.

## Commands actually run

| Command                                | Result                                                                                                                                   |
| -------------------------------------- | ---------------------------------------------------------------------------------------------------------------------------------------- |
| `bash -n scripts/deploy-production.sh` | Passed: the guarded production orchestration script has valid Bash syntax                                                                |
| `make help`                            | Passed: documented `deploy-prod`, protected-env override, release-tag override, and status commands rendered                             |
| `npm run check`                        | Passed: formatting and lint, 15/15 architecture tests, 25/25 frontend unit tests, and 0 Astro errors, warnings, or hints across 61 files |
| `docker compose config --quiet`        | Passed: the existing Compose topology resolves successfully                                                                              |
| `git diff --check`                     | Passed: no whitespace errors in the final implementation and documentation diff                                                          |

No container was recreated, migration applied, production secret read into output, host Nginx
changed, certificate issued, or production route claimed as verified by this local test run.
Operators must still configure the real protected `.env.prod`, encrypted/off-host backup
replication, host Nginx/TLS, monitoring, staff custody, and rollback decision process.

# Post-Phase-2 sparse event publishing and homepage-history validation

Validated on 2026-09-14 in the local `main` worktree based on
`18c3ed18f81132fde80cfe226b0cea2f76b79d19`. The change permits a validated poster-only event to
be published, makes the public API and Astro renderer accept optional content and schedule values,
omits absent UI blocks completely, and renders independent upcoming and recent-past homepage decks.
No authentication, route, gateway, container-topology, production-content or unrelated product
behavior changed.

## Behavior and regression coverage

- The staff form has exactly one required field: poster. Model and database publication guards now
  require a successfully processed poster, its managed metadata and the server-owned publication
  timestamp; all content and schedule values remain validated when supplied.
- Poster-only records receive server-generated slugs. Published records with no end time are
  classified as upcoming announcements and sort after dated current/upcoming events; they cannot
  become past without an elapsed end time.
- The localized API accepts empty bounded content and `null` schedule values while retaining the
  public-field allowlist and managed-derivative-only poster response.
- Homepage selection retains featured/current/earliest behavior and a five-card limit per deck,
  while returning upcoming and recent-past decks at the same time. Browser coverage proves both
  labels and groups render together.
- Event hero, deck, index and detail components omit absent title, summary, description, time,
  lineup and entry-note elements. The detail schedule container itself is absent when all schedule
  values are absent. Sparse events do not emit incomplete `MusicEvent` JSON-LD.
- The synthetic poster-only event exists only in the opt-in mock event service and remains excluded
  from normal production output.

## Commands actually run

| Command                                                         | Result                                                                                                                                                                          |
| --------------------------------------------------------------- | ------------------------------------------------------------------------------------------------------------------------------------------------------------------------------- |
| `docker compose --profile tools run --rm --build backend-check` | Passed final state: Ruff format/lint, no migration drift, Django system/deployment checks, migration application, 104/104 tests in 32.426 seconds, and no known vulnerabilities |
| `npm run check`                                                 | Passed: formatting/lint, 14/14 architecture tests, 25/25 frontend unit tests, and 0 Astro errors, warnings or hints across 61 files                                             |
| `npm run build`                                                 | Passed: the same checks, Astro Node production build, and 8-route/59-file production-output validation                                                                          |
| `npm run test:e2e`                                              | Passed after the required loopback-capable rerun: 74/74 browser/integration/accessibility tests; 38 opt-in visual tests skipped as designed                                     |
| `npm run test:visual`                                           | Passed: 38/38 visual captures. The 1440 px synthetic-event homepage was manually reviewed and shows distinct upcoming and past groups without overlap or clipping               |
| `git diff --check`                                              | Passed: no whitespace errors in the final implementation and documentation diff                                                                                                 |

The first restricted-sandbox `npm run test:e2e` attempt completed its build but could not bind the
local mock API to `127.0.0.1:4310` (`EPERM`). The same command was rerun with loopback permission
and passed; this was an environment restriction, not an application failure.

# Post-Phase-2 event authoring and poster presentation validation

Validated on 2026-09-12 in the local `main` worktree based on
`33ba25db6d0626b76efc4096015160f8ed001af1`. This refinement lets staff create a
poster-only draft, generates event slugs server-side, standardizes new posters on a 4:5 canvas,
uses consistent uncropped public poster frames, and raises the end-to-end staff upload envelope.
It does not weaken the established publication requirements or alter the public API, event
selection, routes, authentication, container topology, or production content.

## Behavior and security coverage

- The event form marks only the poster as required for a new draft. Blank publication/lifecycle
  controls resolve safely to Draft/Scheduled, and clearing the sole poster is rejected. Publishing
  still requires bilingual title, summary and description, start/end times, and processed poster
  metadata.
- Staff cannot submit a slug. Poster-only drafts receive a UUID-based provisional slug; titled
  drafts use the title plus Tirana event date when present or a short UUID suffix when not. A
  collision receives a numeric suffix, and a stable non-provisional slug is not rewritten later.
- Poster ingestion requires a 4:5 portrait canvas with one-percent export tolerance. It continues
  to verify decoded JPEG, PNG or WebP content, reject SVG/spoofed/malformed input, normalize EXIF
  orientation, strip metadata, randomize storage paths, enforce 40 megapixels, and create managed
  responsive WebP derivatives. The encoded limit is 25 MiB; Django, gateway and host-example
  request envelopes are aligned at 26 MiB.
- Homepage primary posters, playing-card posters, event-index posters and event-detail posters all
  use a bounded 4:5 frame. The shared image uses `object-fit: contain`, so standard artwork fills
  the frame without cropping and legacy nonstandard artwork remains fully visible with black
  letterboxing.

## Commands actually run

| Command                                                          | Result                                                                                                                                                                                                                     |
| ---------------------------------------------------------------- | -------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------- |
| `docker compose --profile tools run --rm --build backend-check`  | Passed final state: Ruff format/lint, no model drift, Django system/deployment checks, migrations, 101/101 tests in 11.376 seconds, and no known dependency vulnerabilities                                                |
| `npm run check`                                                  | Passed final state: formatting/lint, 14/14 architecture tests, 22/22 frontend unit tests, and 0 Astro errors, warnings or hints across 61 files                                                                            |
| `npm run build`                                                  | Passed final state: the same checks, mixed Astro Node build, and 8-route/59-file production-output validation                                                                                                              |
| `npm run test:e2e`                                               | Passed final state: 73/73 browser/integration/accessibility tests and 38 opt-in visual tests skipped as designed; includes the cross-route 4:5/uncropped-poster regression                                                 |
| `npm run test:visual`                                            | Passed: 38/38 captures. Desktop/mobile homepage and event-detail captures were manually reviewed for complete, bounded poster presentation                                                                                 |
| `docker compose --profile tools run --rm --build frontend-check` | Passed final state: formatting/lint, 14/14 architecture tests, 22/22 frontend unit tests, 0 Astro diagnostics, 8-route/59-file production validation, and 73/73 browser/integration/accessibility tests                    |
| `npm run smoke:production-integration`                           | Passed: explicit production migrations, generated 4:5 synthetic poster processing, localized Astro homepage/index/detail/sitemap routes, and direct untrusted Django HTTP redirect                                         |
| `npm run smoke:production-topology`                              | Passed: pinned gateway validation, explicit deploy jobs, public/API/staff/static/media/security checks, 27 MiB oversized-request rejection, four healthy services, and database/media/static persistence across recreation |
| `docker compose config --quiet`                                  | Passed: the resolved production topology remains valid                                                                                                                                                                     |
| Host-example Nginx `nginx -t`                                    | Passed with the example mounted read-only into the pinned unprivileged gateway image                                                                                                                                       |
| `git diff --check`                                               | Passed on the final implementation and documentation worktree                                                                                                                                                              |

The browser command was first attempted in the restricted sandbox and its application build
passed, but Playwright could not bind `127.0.0.1:4310` (`EPERM`). The identical suite was rerun
with local-loopback permission and passed. A first version of the new layout assertion measured
rotated card bounding boxes instead of their CSS canvas; the assertion was corrected to verify
the actual `aspect-ratio` contract and `object-fit`, then the focused and complete suites passed.

The live host Nginx configuration is operator-managed. A production update must copy or merge the
new 26 MiB `client_max_body_size`, run `sudo nginx -t`, and reload Nginx; the repository validation
does not claim that a deployed host was modified.

---

# Post-Phase-2 staff access and optional TOTP validation

Validated on 2026-09-12 in the local `main` worktree based on
`0480ef58bf233a815c5df6ac27c438aa069b45e0`. This owner-approved refinement makes TOTP optional
per staff account, separates password and authenticator verification, adds in-app staff onboarding
and recovery, adds simple role-based staff maintenance, and corrects staff-interface contrast and
form clarity. It changes no public frontend route, event content field or API contract, container
topology, production content, or Phase 2 checkpoint history.

## Access, onboarding, and recovery behavior

- Staff without a confirmed authenticator sign in with their username and password. Staff with a
  confirmed device complete a separate authenticator-code screen; the bounded partial-login state
  does not authenticate the browser before a valid token is supplied.
- One role selector maps Event viewer, Event editor, Event manager, Staff manager, and Superuser to
  bounded Django permissions. Editors create and edit drafts; managers additionally publish,
  feature, unpublish, and delete events. Staff managers maintain lower-role accounts but cannot see
  or affect another Staff manager or a Superuser or assign equal/higher access. Only a superuser can
  grant or maintain Staff manager or Superuser access. Account deletion remains disabled;
  deactivation preserves event audit history.
- A superuser or delegated Staff manager can create a permitted named account. The account starts
  with an unusable password and receives a single-use setup link with a 24-hour expiry. The raw
  random token is shown only in the URL fragment, cleared before its CSRF-protected claim, and
  stored in PostgreSQL only as an HMAC digest.
- Setup applies Django's strong-password validation and lets the recipient enable an authenticator
  immediately or explicitly skip it. Authenticated staff can enable TOTP later. Disabling it
  requires the account password and a current authenticator code.
- Another authorized account manager may reset a permitted staff member after device loss, but
  must re-enter their own password and, when enabled, their own authenticator code. The reset
  invalidates the target's password and sessions, removes its TOTP devices, and issues a
  replacement one-time setup link. Self-reset is rejected, and Staff managers cannot reset another
  Staff manager or a Superuser.
- Session authentication, CSRF, staff-only authorization, Axes throttling and sanitized client-IP
  handling remain in force. There is still no public signup, email delivery, recovery-code system,
  shared staff credential, or custom parallel administration application.

## Interface review evidence

Seven captures under [`docs/review/staff-access/`](review/staff-access/README.md) cover the password
screen, separate OTP screen, staff dashboard, account-security state, single-role account form,
event list, and event editor at 1440 × 1000 or practical-laptop widths. The pinned Playwright
capture ran Axe against WCAG 2/2.1/2.2 A/AA rules and checked every captured page for horizontal
overflow. The review corrected low-contrast Django dashboard/recent-action states, excess Recent
Actions panel height, the normal-state 2FA action contrast, unclear form controls, small action
targets, missing accessible names on split date/time inputs, and ambiguous extra Save actions on
one-time account provisioning. The final capture had no Axe violation or page-level overflow.

## Commands actually run

| Command                                                          | Result                                                                                                                                                                                                                                                     |
| ---------------------------------------------------------------- | ---------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------- |
| Focused staff/event authorization suite                          | Passed: 41/41 tests covering role mappings, provisioning, promotion, deactivation, target scoping, draft/public event boundaries, login, TOTP, CSRF, and recovery                                                                                          |
| `docker compose --profile tools run --rm --build backend-check`  | Passed after the final staff UI adjustments: Ruff formatting and lint, Django checks and deployment checks, two new migration leaves with no model drift, 94/94 tests in 22.105 seconds, and `pip-audit` with no known vulnerabilities                     |
| `npm run build`                                                  | Passed: formatting/lint, 14/14 architecture tests, 22/22 frontend unit tests, 0 Astro errors/warnings/hints across 61 files, Astro Node build, and 8-route/59-file production-output validation                                                            |
| Final `npm run check`                                            | Passed after documentation formatting: formatting/lint, 14/14 architecture tests, 22/22 frontend unit tests, and 0 Astro errors, warnings, or hints across 61 files                                                                                        |
| `docker compose --profile tools run --rm --build frontend-check` | Passed: formatting/lint, 14/14 architecture tests, 22/22 frontend unit tests, 0 Astro diagnostics across 61 files, 8-route/59-file production validation, and 72/72 browser/integration/accessibility tests; 38 opt-in visual captures skipped as designed |
| `npm run smoke:production-integration`                           | Passed: explicit production migrations, published synthetic-event rendering through Astro, sitemap/detail coverage, empty optional event fields, and the required direct-Django HTTP-to-HTTPS redirect                                                     |
| `npm run smoke:production-topology`                              | Passed: pinned Nginx validation, explicit migration/static jobs, gateway/public/API/staff/static/media/security checks, sanitized Axes client isolation, four healthy services, and database/media/static persistence across normal recreation             |
| Final `npm run smoke:integrated-qa`                              | Passed with the role migrations: full isolated gateway verification plus matched backup and isolated restoration retained staff authorization, TOTP devices, published/draft boundaries, API/public routes, derivatives, and 404s                          |
| Staff visual capture workflow                                    | Passed: seven captures generated against the Dockerized backend; explicit Recent Actions sizing and 2FA resolved-color assertions, Axe WCAG A/AA scans, and horizontal-overflow checks all passed                                                          |
| `docker compose config --quiet`                                  | Passed: the Compose model resolved successfully without a topology change                                                                                                                                                                                  |
| Final `git diff --check`                                         | Passed with no whitespace errors after documentation formatting                                                                                                                                                                                            |

The first integrated smoke rerun used the previous expectation that a successful password step
must create no session cookie. The new two-step design intentionally creates an anonymous,
server-side partial-flow session. The assertion was corrected to prove that this session cannot
open `/staff/`; the full isolated smoke then passed. No authentication control was weakened to
satisfy the check.

Final code review found that the password step retained Axes throttling but the newly separate OTP
step had only a time limit. A five-failure attempt bound now discards the partial session and forces
password reauthentication. The new regression proves the first four failures remain anonymous and
the fifth removes the partial state; the complete backend gate passed afterward.

This change deliberately reduces the original Phase 2 requirement from mandatory TOTP to an
owner-approved optional per-account control. Production launch remains unsigned: the owner and
operator must still assign named recipients, decide and record which accounts enable TOTP, retain
a separately controlled emergency superuser, and complete the deployment, DNS/TLS, monitoring,
backup, credential, real-content, legal, and brand-asset responsibilities in the handoff.

---

# Post-Phase-2 animated segmented frequency dial validation

Validated on 2026-09-12 in the local `main` worktree based on
`cc7c4c5d9bb7731b0d359ae64683f375b91090e8`. This frontend-only refinement replaces the frequency
dial's continuous baseline with repeated rounded separator groups in the horizontal desktop dial,
compact header indicator, and vertical mobile overlay. It removes the long horizontal header and
overlay edge lines and adds one short-lived cursor that travels to a selected station before normal
same-origin navigation. Routes, translations, active-route semantics, event/API behavior,
Django/PostgreSQL, container topology, production content, and the Phase 2 handoff did not change.

## Segmented dial behavior and review

- Every navigation interval has two rounded major boundary separators, exactly two shorter ticks
  on each side, and a centered station. Neighboring desktop intervals meet at a shared boundary;
  exact sixth-based positions keep every consecutive gap equal as the available width changes.
- The complete dial leaves one equal gap at each edge, then shows a faded short tick and a normal
  short tick before reaching its first or final major separator. The compact indicator uses the
  same mirrored termini.
- The active red station, restrained ring, text label, and one symbolic `7.83 Hz` value remain
  intact. Keyboard focus remains a separate high-contrast state, and homepage stations remain
  neutral.
- One decorative cursor now moves horizontally on the desktop dial and vertically in the mobile
  overlay over `200ms`. It begins from the current active station, or the hidden leading terminus
  on the homepage, and lands on the selected content destination before the ordinary document
  navigation.
- The dial contains only Events, About, Policy, and Visit. `SQ / EN` is now a separate segmented
  alternate-language link at the desktop edge and below the mobile dial. It visibly identifies the
  current locale, retains the equivalent localized route and accessible name, and bypasses tuning
  interception entirely.
- Reduced motion and no-JavaScript navigation remain immediate. Modified/non-primary activation,
  external destinations, downloads, targeted links, and the current station retain native link
  behavior. No router, animation library, frontend framework, or third-party runtime was added.
- The compact header uses the same horizontal segment and the mobile overlay rotates the complete
  equal-gap pattern vertically. Mobile links fill their entire allocated rows so all four minor
  ticks remain visibly distributed between shared major separators. Normal links, no-JavaScript
  access, focus containment, Escape/close behavior, body-scroll restoration, breakpoint reset,
  and reduced-motion behavior are unchanged.
- The eight refreshed captures in `docs/review/frequency-dial-navigation/` were manually inspected
  at 1440, 1024, 390, and 320 px for shared-boundary spacing, station centering, label alignment,
  active/focus distinction, clipping, and page-level overflow. The 320 px overlay keeps the final
  language link reachable.

## Commands actually run

| Command                                                          | Result                                                                                                                                                                                                  |
| ---------------------------------------------------------------- | ------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------- |
| Pre-change `npm run check`                                       | Passed: 14/14 architecture tests, 22/22 frontend unit tests, and 0 Astro errors, warnings, or hints across 61 files                                                                                     |
| Pre-change `npm run build`                                       | Passed: the complete check reran; Astro Node built successfully; production validation found 8 prerendered routes and 59 production files                                                               |
| Final `npm run check`                                            | Passed: repository/frontend formatting and lint, 14/14 architecture tests, 22/22 frontend unit tests, and 0 Astro errors, warnings, or hints across 61 files                                            |
| Final `npm run build`                                            | Passed: the complete check reran; Astro Node built successfully; production validation found 8 prerendered routes and 59 production files                                                               |
| Focused cursor regression run                                    | Passed: 5/5 Chromium cases covering desktop/mobile mid-travel positions, history restoration, active/home cursor state, homepage origin, separate language navigation, and reduced motion               |
| Focused language-separation regression run                       | Passed: 11/11 Chromium cases covering localized routes, four dial stations, separate selector state, cursor bypass, focus containment, short-height reachability, and no-JavaScript access              |
| Focused mobile terminal-alignment regression                     | Passed: 1/1 Chromium case; all four terminal ticks share the station markers' vertical axis within one CSS pixel                                                                                        |
| Focused mobile overlay recapture                                 | Passed: 2/2 Chromium captures at 390 px and 320 px after the terminal-alignment correction                                                                                                              |
| `npm run test:e2e`                                               | Passed after the corrections below: 14/14 architecture tests and 72/72 browser/integration/accessibility tests; 38 opt-in visual cases skipped as designed                                              |
| `npm run test:visual`                                            | Passed: 14/14 architecture tests and 38/38 visual captures, including all eight refreshed frequency-dial review states                                                                                  |
| `npm run audit:lighthouse:integrated`                            | Passed all four localized synthetic routes after the sandbox limitation noted below; exact results follow                                                                                               |
| `docker compose config`                                          | Passed: the Compose model rendered successfully without changing the established service topology                                                                                                       |
| `docker compose --profile tools run --rm --build frontend-check` | Passed: formatting/lint, 14/14 architecture tests, 22/22 frontend unit tests, 0 Astro diagnostics across 61 files, 8-route/59-file production validation, and 72 browser tests; 38 visual cases skipped |
| `git diff --check`                                               | Passed with no whitespace errors after documentation formatting                                                                                                                                         |

The integrated Lighthouse results were:

| Route                                       | Performance | Accessibility | Best practices | SEO |      LCP | CLS |
| ------------------------------------------- | ----------: | ------------: | -------------: | --: | -------: | --: |
| `/`                                         |          99 |           100 |             96 | 100 | 1,984 ms |   0 |
| `/en/`                                      |          99 |           100 |             96 | 100 | 2,144 ms |   0 |
| `/events/visual-fixture-featured-field/`    |          99 |           100 |             96 | 100 | 1,922 ms |   0 |
| `/en/events/visual-fixture-featured-field/` |          99 |           100 |             96 | 100 | 1,899 ms |   0 |

The first browser run exposed gaps between desktop intervals and a sub-pixel short-height overlay
overflow; removing link-owned spacing fixed both while preserving touch targets. A later complete
run caught a one-pixel desktop page overflow caused by the final boundary separator; a one-pixel
dial inset fixed it. The successful earlier 69-test result was obtained after both corrections, and
the first follow-up review then identified unequal tick spacing, edge-touching separators, and
compressed mobile marks. The equal-unit grid and explicit termini corrected the desktop and compact
geometry. A focused regression initially showed that percentage-height mobile segments still used
their minimum-height link rather than the stretched grid row; full-row positioning corrected that
defect. During the cursor work, focused tests also found that the transient tuning attribute was
set on the overlay shell while its CSS state selectors belonged to the inner dial. Moving that
state to the dial restored the intended outgoing/target label treatment, and the regression now
samples the cursor between its source and destination on both axes. The first capture after
separating the language selector also exposed a desktop shell falling back to block flow and
doubling the header height; retaining the desktop grid flow restored the intended compact header.
The final mobile review found that padding on the two terminal containers shifted their short
ticks four pixels to the right; removing that mobile-only padding aligned the terminus and station
centers, with a focused geometry assertion preventing regression. The complete browser, visual,
Lighthouse, and Docker results above cover the preceding navigation state; this final CSS-only
alignment adjustment was subsequently covered by a successful production build, the focused
geometry regression, and refreshed 390 px and 320 px captures.

The first Lighthouse attempt built successfully but the restricted sandbox denied the local mock
API's loopback bind with `EPERM`. The identical command was rerun with local-network permission and
produced the passing scores above; the initial environment restriction is not recorded as an
application pass.

---

# Post-Phase-2 service-layout validation

Validated on 2026-09-12 on `chore/services-layout`, created from merged creative-navigation
baseline `a480a994450d02fd9b5c5ccfc85044c6191af093`. This is a repository-organization change:
Astro, Django, and the container gateway now own independent directories under `services/`;
non-runtime container tools live under `tools/`; cross-service tests remain at repository root;
and shared documentation, deployment configuration, scripts, and source assets remain root
concerns. PostgreSQL still uses its pinned upstream image and intentionally has no empty service
directory.

Application source, routes, event and API behavior, database schema and migrations, proxy rules,
ports, internal service names, networks, named volumes, security controls, production content, and
the completed Phase 2 handoff did not change. Compose build contexts and repository command paths
were updated to match the new ownership boundaries. The root npm package is now a dependency-free
command facade; the Astro package and lockfile are owned by `services/frontend/`, and the staff
visual tool has its own exact Playwright pin and lockfile.

## Service-layout commands actually run

| Command                                                                                | Result                                                                                                                                                                                                            |
| -------------------------------------------------------------------------------------- | ----------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------- |
| Pre-change `npm run check`                                                             | Passed: 67 Astro-visible files, 0 diagnostics, and 34/34 unit tests                                                                                                                                               |
| Pre-change `npm run build`                                                             | Passed: 8 prerendered routes and 59 production files                                                                                                                                                              |
| Pre-change `docker compose config --quiet`                                             | Passed                                                                                                                                                                                                            |
| Pre-change backend Docker gate                                                         | Passed: formatting/lint, migration and Django checks, 69 tests, and no known vulnerabilities                                                                                                                      |
| Pre-change frontend Docker gate                                                        | Passed: 65 container-visible files, 0 Astro diagnostics, 34 unit tests, 8-route/59-file build, and 68 browser tests; 38 opt-in visual cases skipped as designed                                                   |
| `npm ci`                                                                               | Passed for the dependency-free root command facade: 1 package audited, 0 vulnerabilities                                                                                                                          |
| `npm run setup`                                                                        | Passed: 508 frontend packages installed, 509 packages audited, 0 vulnerabilities                                                                                                                                  |
| `npm run check`                                                                        | Passed: repository/frontend Prettier and ESLint, 14/14 architecture tests, 22/22 frontend unit tests, and 0 Astro errors, warnings, or hints across 61 frontend files                                             |
| `npm run build`                                                                        | Passed: the complete check reran, Astro Node built successfully, and production validation found 8 prerendered routes and 59 production files                                                                     |
| `npm run test:e2e`                                                                     | Passed: 14/14 architecture tests, production build, and 68/68 browser/integration/accessibility tests; 38 opt-in visual cases skipped as designed                                                                 |
| `npm run test:visual`                                                                  | Passed: 14/14 architecture tests, production build, and 38/38 visual captures                                                                                                                                     |
| Focused frequency-dial output-path capture                                             | Passed: 1/1 Chromium case wrote to the authoritative root review directory after its path correction, with no change to the committed screenshot                                                                  |
| `npm run audit:lighthouse:integrated`                                                  | Passed all four localized synthetic routes; exact results below                                                                                                                                                   |
| `docker compose config`                                                                | Passed: the rendered configuration contained 190 lines and preserved the existing services, networks, volumes, restrictions, and gateway-only host binding                                                        |
| `docker compose --profile tools build gateway web backend staff-visual frontend-check` | Passed: all five reorganized first-party images built from their new service/tool contexts                                                                                                                        |
| `docker compose --profile tools run --rm --build backend-check`                        | Passed: Ruff format/lint, migration and Django system/deployment checks, 69 tests, and no known installed-environment vulnerabilities                                                                             |
| `docker compose --profile tools run --rm --build frontend-check`                       | Passed: 14 architecture tests, 22 frontend unit tests, 0 Astro diagnostics across 61 frontend files, 8-route/59-file build validation, and 68 browser tests; 38 visual cases skipped as designed                  |
| `npm run smoke:production-integration`                                                 | Passed: production-equivalent Django/Astro integration and direct untrusted Django HTTP redirect                                                                                                                  |
| `npm run smoke:production-topology`                                                    | Passed: gateway-only binding, public/API/staff/static/media/security behavior, client-IP separation, health checks, explicit jobs, and persistence across recreation                                              |
| `npm run smoke:integrated-qa`                                                          | Passed: complete source-stack verification, matched PostgreSQL/media backup, isolated restoration into separate disposable volumes, restored staff/public/API behavior, real 404, restrictions, and health checks |
| Gateway Nginx `nginx -t`                                                               | Passed through the Compose gateway image after the configuration move                                                                                                                                             |
| Host-example Nginx `nginx -t`                                                          | Passed with the unchanged example mounted read-only into the exactly pinned unprivileged Nginx image                                                                                                              |
| Relative Markdown link verifier                                                        | Passed: all 37 relative links across 18 Markdown files resolve to existing repository files                                                                                                                       |
| `git diff --check`                                                                     | Passed with no whitespace errors                                                                                                                                                                                  |

The integrated Lighthouse results were:

| Route                                       | Performance | Accessibility | Best practices | SEO |      LCP | CLS |
| ------------------------------------------- | ----------: | ------------: | -------------: | --: | -------: | --: |
| `/`                                         |          99 |           100 |             96 | 100 | 1,990 ms |   0 |
| `/en/`                                      |          99 |           100 |             96 | 100 | 2,047 ms |   0 |
| `/events/visual-fixture-featured-field/`    |          99 |           100 |             96 | 100 | 1,818 ms |   0 |
| `/en/events/visual-fixture-featured-field/` |          99 |           100 |             96 | 100 | 1,820 ms |   0 |

The first post-move browser-gate attempt stopped during formatting because generated `.astro`
type files were included by the new service-local formatter; they are now explicitly ignored as
generated output. The first root lint attempt exposed ESLint 10's working-directory boundary; the
root facade now invokes the frontend-owned pinned binary with its explicit service configuration.
Both corrections affect tooling scope only. Every successful result above was obtained afterward.

The staged-path audit also found that the full visual run had initially written eight duplicate
frequency-dial captures below the frontend service because those review paths were relative to the
old repository-root working directory. The visual test now resolves those destinations back to
the shared root `docs/review/` tree. The accidental duplicates were removed, the focused 1/1
capture above verified the corrected destination, and the authoritative screenshot content did
not change.

Production and public behavior remained visually and functionally identical, so no new review
screenshots were committed. The full visual suite and four-route Lighthouse audit passed against
the reorganized frontend. Real host/DNS/TLS, encrypted backup storage, monitoring, real owner
credentials, approved content, and original brand assets remain operator/owner validations from
the Phase 2 handoff; this path refactor does not claim or alter them.

---

# Post-Phase-2 frequency dial navigation validation

Validated on 2026-09-11 on `feat/frequency-dial-navigation`, created from merged Phase 2 checkpoint
9 baseline `3e995fe43d305a143b5b796b75e345ba2b6183e5`. This is a frontend creative refinement, not
checkpoint 10. It changes only the shared navigation presentation and behavior, its focused
frontend tests/evidence, the English primary About label, global header sizing/scroll containment,
and these implementation/validation records. Django, PostgreSQL, migrations, API contracts, event
behavior, public routes, metadata, sitemap behavior, proxy/CSP ownership, container topology,
production event content, and the Phase 2 handoff did not change.

## Frequency dial behavior and review

- The horizontal dial starts at the selected `64rem` breakpoint. The compact bar and full-screen
  vertical overlay cover 320, 390, and 768 px; 1024 and 1440 px use the horizontal presentation.
- The destinations remain Events, About, Policy, Visit, and `SQ / EN` in order. Route helpers and
  `alternateHref` preserve localized destinations. Event detail routes activate Events; the
  homepage leaves every primary station neutral.
- Active pages use one symbolic `7.83 Hz` value with textual and red station treatment. Keyboard
  focus uses a separate white station ring and underlined label. No drag/scrub or hover-dependent
  navigation exists.
- The nonce-loaded script supplies modal semantics, first-link focus, Escape and close-button focus
  restoration, Tab/Shift+Tab containment, inert background regions, body scroll locking, link
  close, and breakpoint reset. Without JavaScript, the server-rendered vertical dial remains
  visible and linked.
- Eight focused captures in `docs/review/frequency-dial-navigation/` were manually inspected for
  station/label alignment, active-frequency placement, the `Frekuence Club` spelling, focus
  visibility, safe-area spacing, 320 px clipping, overflow, and content overlap. The first review
  found a truncated 1024 px wordmark and overly broad focus outline; both were corrected before the
  committed captures. A later 320 px regression found inert page text contributing 15 px to root
  scroll width behind the overlay; clipping the inert background fixed it and the focused test
  passed.

## Commands actually run

| Command                                                          | Result                                                                                                                                                                                                         |
| ---------------------------------------------------------------- | -------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------- |
| `npm run check`                                                  | Passed as a standalone final check: Prettier, ESLint, 0 Astro errors, warnings, or hints, and 34/34 unit tests                                                                                                 |
| `npm run build`                                                  | Passed: Astro Node build completed; production validation found 8 prerendered routes and 59 production files                                                                                                   |
| `npm run test:e2e`                                               | Passed: completed-source build plus 68/68 browser/integration/accessibility tests; 38 opt-in visual cases skipped as designed                                                                                  |
| `npm run test:visual`                                            | Passed: 38/38 captures, including the eight focused frequency-dial review states                                                                                                                               |
| `npm run audit:lighthouse:integrated`                            | Passed all four localized synthetic routes; exact results below                                                                                                                                                |
| `docker compose config`                                          | Passed with the existing topology unchanged                                                                                                                                                                    |
| `docker compose --profile tools run --rm --build frontend-check` | Passed: container formatting/lint, 0 Astro diagnostics across 65 container-visible files, 34/34 unit tests, 8-route/59-file build validation, and 68 browser tests; 38 opt-in visual cases skipped as designed |
| `git diff --check`                                               | Passed with no whitespace errors after documentation formatting                                                                                                                                                |

The integrated Lighthouse results were:

| Route                                       | Performance | Accessibility | Best practices | SEO |      LCP | CLS |
| ------------------------------------------- | ----------: | ------------: | -------------: | --: | -------: | --: |
| `/`                                         |          99 |           100 |             96 | 100 | 1,988 ms |   0 |
| `/en/`                                      |          99 |           100 |             96 | 100 | 1,967 ms |   0 |
| `/events/visual-fixture-featured-field/`    |          99 |           100 |             96 | 100 | 1,821 ms |   0 |
| `/en/events/visual-fixture-featured-field/` |         100 |           100 |             96 | 100 | 1,808 ms |   0 |

The browser suite covers Albanian/English routes, real 404 behavior, localized/event-detail active
state, destination order, alternate-language targets, 320/390/768/1024/1440 layouts, sticky
behavior, minimum targets, short-height reachability, focus containment/restoration, scroll lock,
breakpoint reset, reduced motion, no JavaScript, and page-level overflow. Automated browser and
visual evidence uses the configured Chromium project. Physical iOS/Android safe areas, Safari,
Firefox, and the real production host remain appropriate operator/device review; none was simulated
or claimed.

---

# Phase 2 checkpoint 9 final handoff validation

Validated on 2026-09-11 against exact merged checkpoint 8 application baseline
`e4ddbc3a3babe08381e1c4fe41b47bedf63e4209` on `feat/phase-2-handoff`. Checkpoint 9 changes
documentation only: the final handoff, current README/deployment state, implementation decision,
SEO launch boundary, and this evidence record. No frontend behavior, creative direction, Django
model or migration, API contract, container topology, security policy, event content, production
data, or post-Phase-2 feature changed.

## Checkpoint 9 commands actually run

| Command                         | Result                                                                                                                                                       |
| ------------------------------- | ------------------------------------------------------------------------------------------------------------------------------------------------------------ |
| `npm run check`                 | Passed after the formatting correction below: Prettier, ESLint, 0 Astro errors, warnings, or hints, and 34/34 unit tests                                     |
| `npm run build`                 | Passed: the complete check reran with 34/34 unit tests; Astro Node build completed; production validation found 8 prerendered routes and 58 production files |
| `docker compose config`         | Passed: the resolved gateway, Astro, Django, PostgreSQL, application/database networks, health checks, restrictions, and named volumes remain valid          |
| `git diff --check`              | Passed with no whitespace errors                                                                                                                             |
| Relative Markdown link verifier | Passed: 23 relative links across README, handoff, deployment, decisions, validation, and SEO documents resolve to existing repository files                  |

Preliminary `npm run check` attempts stopped at Prettier: first for one extra blank line inherited
in the merged checkpoint 8 report, then for the newly inserted checkpoint 9 report section.
`npx prettier --write docs/VALIDATION_REPORT.md` corrected only Markdown formatting. The successful
`npm run check` and `npm run build` results above were obtained after those corrections. No
application defect or behavior change was involved.

## Authoritative evidence and completion boundary

Checkpoint 8 remains the latest full integrated technical validation. Its final reviewed head is
`9696c16776aa113100f37e525e61eb3b4b1f24c7`, merged by the exact `main` commit identified above.
The checkpoint 8 section below remains authoritative for backend/frontend counts, browser and
visual review, Lighthouse budgets, integration/topology smokes, security controls, production-
image exclusions, and disposable matched database/media restoration. Checkpoint 9 did not rerun
those full gates and does not claim otherwise.

Phase 2 implementation checkpoints 1–9 are complete. Production launch is not signed off. Real
host deployment, DNS and TLS/Certbot, encrypted backup storage/retention and real-data restoration,
monitoring and alert delivery, owner staff credentials plus TOTP ownership/recovery, approved real
event facts/copy/poster rights, legal/contact/accessibility inputs, and approved original brand
assets remain owner/operator responsibilities. The exact boundary and responsibility map is in
`docs/PHASE_2_HANDOFF.md`; source inputs remain preserved in `docs/CONTENT_TODOS.md` and
`docs/BRAND_ASSET_TODOS.md`.

Future creative UI work is outside Phase 2 and must use a separate branch with validation that
preserves the established accessibility, responsive, localization/SEO, security, and performance
behavior. Checkpoint 9 adds no reservation, guest list, payment, customer account, analytics,
tracking, new event publication, or other post-Phase-2 capability.

---

# Phase 2 checkpoint 8 integrated QA validation

Validated on 2026-09-11 against `feat/phase-2-integrated-qa` from merged checkpoint 7 main
baseline `233dca94201b2c13e802a011b92c17dd97776313`. Checkpoint 8 adds integrated validation,
disposable backup/restore evidence, multi-route Lighthouse coverage, and useful synthetic review
captures. It does not add or change public product behavior, event data, database schema, gateway
routing, or deployment architecture. Checkpoint 9 was not implemented.

### Review follow-up rerun (2026-09-11)

The two checkpoint 8 review assertions were tightened without changing production behavior. The
integrated smoke now parses headerless `ps` user/command columns, requires at least one command
named exactly `postgres`, and rejects the result if any such process is not owned by `postgres`.
The no-JavaScript capture now waits for at least one deck poster and for every intercepted poster
to report both `complete` and a non-zero `naturalWidth` before it can become review evidence.

The follow-up was subsequently validated in a local Chrome- and Docker-capable environment.
`npm run check` passed with 0 Astro diagnostics and 34 unit tests. `npm run test:visual` passed
all 30 captures. The no-JavaScript screenshot was regenerated only after every intercepted deck
poster had decoded successfully with a non-zero `naturalWidth`; manual review confirmed that the
synthetic poster, event information, and event link are visibly rendered.
`npm run smoke:integrated-qa` passed the complete source-stack verification, PostgreSQL
process-ownership audit, matched PostgreSQL/media backup, isolated restoration of eight synthetic
event records, restored gateway verification, container restrictions, and service health checks.
`git diff --check` passed.

## Complete automated gates

| Gate                                                             | Result                                                                                                                                                                                                                          |
| ---------------------------------------------------------------- | ------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------- |
| `docker compose config`                                          | Passed: the resolved production topology remains valid                                                                                                                                                                          |
| `docker compose --profile tools run --rm --build backend-check`  | Passed: Ruff format/lint; no pending migrations; Django system/deployment checks; migrations; 69 tests in 8.822 s; pip-audit found no known vulnerabilities                                                                     |
| `docker compose --profile tools run --rm --build frontend-check` | Passed: Prettier, ESLint, 0 Astro diagnostics, 33 unit tests, mixed Astro Node production build, 8-route/58-file output validation, and 43 browser/integration/accessibility tests; 30 opt-in visual tests skipped in this gate |
| `npm run test:visual`                                            | Passed: 30 captures across 320, 390, 1024, and 1440 px, including four checkpoint 8 evidence captures                                                                                                                           |
| `npm run smoke:production-integration`                           | Passed: production-equivalent Django HTTPS settings and five localized Astro routes using the synthetic empty-alt/empty-lineup fixture; direct untrusted HTTP redirected to HTTPS                                               |
| `npm run smoke:production-topology`                              | Passed: gateway topology, routes, API validators, media isolation, security headers, distinct Axes client lockouts, health, and recreation persistence                                                                          |
| `npm run smoke:integrated-qa`                                    | Passed: full synthetic event/security matrix through gateway plus matched database/media backup and isolated restore into a second disposable Compose project                                                                   |
| `npm run audit:lighthouse`                                       | Passed empty programme: Performance 100, Accessibility 100, Best Practices 100, SEO 100; LCP 1,743 ms; CLS 0                                                                                                                    |
| `npm run audit:lighthouse:fixtures`                              | Passed synthetic event homepage: Performance 99, Accessibility 100, Best Practices 96, SEO 100; LCP 1,842 ms; CLS 0.000127                                                                                                      |
| `npm run audit:lighthouse:integrated`                            | Passed synthetic Albanian/English homepages and localized event details; every route met the 90/95/95/95 score floors, LCP below 2.5 s, and CLS below 0.1                                                                       |
| Gateway and host-example Nginx `nginx -t`                        | Passed inside the exactly pinned unprivileged Nginx image; gateway validation also runs in both topology smokes                                                                                                                 |
| `git diff --check`                                               | Passed with no whitespace errors                                                                                                                                                                                                |

The integrated Lighthouse results were:

| Route                                       | Performance | Accessibility | Best practices | SEO | LCP      | CLS      |
| ------------------------------------------- | ----------- | ------------- | -------------- | --- | -------- | -------- |
| `/`                                         | 99          | 100           | 96             | 100 | 1,803 ms | 0.000127 |
| `/en/`                                      | 99          | 100           | 96             | 100 | 1,908 ms | 0        |
| `/events/visual-fixture-featured-field/`    | 100         | 100           | 96             | 100 | 1,670 ms | 0.000127 |
| `/en/events/visual-fixture-featured-field/` | 100         | 100           | 96             | 100 | 1,677 ms | 0.000127 |

All Lighthouse fixture content was unmistakably synthetic and served only by the loopback mock
API. Reports under `test-results/` are generated local evidence and remain ignored rather than
being treated as production assets.

## Integrated functional and security coverage

The integrated smoke built one immutable tagged image set and used production Django HTTPS,
secure-cookie, non-default secret, and non-default PostgreSQL settings. Through the container
gateway it verified:

- Albanian and English homepages, event indexes, About, Policy, Visit, Privacy, localized event
  details, dynamic sitemap, staff login, public API, and a branded real 404;
- published-only list/detail data; indistinguishable API 404 bodies for unknown, draft, and
  intentionally unpublished slugs; no private fields or draft slugs in public HTML/API/sitemap;
- current/postponed, earliest upcoming, cancelled, featured upcoming, later upcoming, and past
  event ordering, homepage selection, separate index groups, lifecycle labels, and cancelled
  `MusicEvent` status;
- same-language canonical URLs, reciprocal `sq-AL`/`en` hreflang, localized Open Graph and Twitter
  data, managed derivative images, `MusicEvent` JSON-LD without fabricated offers, and published
  bilingual sitemap entries;
- list/detail ETags and conditional 304s, GET/HEAD/OPTIONS behavior, write-method 405s, static Admin
  CSS, processed WebP derivatives, and 404 isolation of the matching managed original;
- one changing request-specific Astro nonce CSP with no `unsafe-inline`/`unsafe-eval`, one copy of
  each gateway-owned security header, HSTS on trusted HTTPS, and Django HTTPS redirect behavior
  when the trusted scheme is absent;
- anonymous staff redirect/no-store, CSRF rejection, rejection of password-only staff login,
  rejection of a fully OTP-authenticated non-staff account, and successful TOTP staff Admin access
  after restoration. The backend gate and topology smoke retain detailed strong-password, MFA,
  authorization, upload-attack, Axes throttle, and separated client-IP regression coverage;
- only a loopback-bound gateway, no frontend/backend/database host ports, non-root gateway/Astro/
  Django processes, PostgreSQL workers owned by `postgres`, application read-only roots, dropped
  capabilities, and healthy gateway/frontend/backend/database services; and
- final frontend/backend image exclusion of source/test trees, development fixtures, source maps,
  environment files, Git metadata, PDFs/BrandBook, fixture identifiers, and runtime application or
  database secrets. Checked responses contained no private service hostname, traceback, or
  internal exception marker.

## Isolated backup and restoration

`npm run smoke:integrated-qa` used two PID-scoped Compose project names, `FREKUENCE_GATEWAY_PORT=0`,
separate named volumes, and one compatible immutable image set. It created eight synthetic event
records plus a generated red raster poster and TOTP test users in the source project, created a
matched custom-format PostgreSQL dump and media archive inside a private mode-0700 temporary
directory, and restored both into the distinct restore project. Migration compatibility and the
explicit `backend-static` job completed before restored services started.

The restored stack retained all eight records, randomized original metadata, processed
derivatives, TOTP devices and staff authorization. Its public/API routes, real 404, and all four
health checks passed. The source and restore gateway ports and database volumes were demonstrably
different. Cleanup accepted only the two generated project-name prefixes and removed their
containers, networks, volumes, and temporary backup directory; it did not touch development or
production data. This is a disposable procedural exercise, not evidence for a real encrypted
backup destination or production credentials.

## Accessibility and visual review

The browser gate passed 43 behavior, integration, metadata, and axe regressions. It covers 1440 px
desktop, 390 px mobile, the supported 320 px minimum, keyboard-only navigation and visible focus,
explicit touch/card selection, Escape behavior, reduced-motion presentation, JavaScript-disabled
fallback, landmarks/headings, equivalent event links, tap controls, and page-level overflow.

The 30-capture visual run was manually reviewed. Four useful checkpoint 8 captures are committed
under [`docs/review/phase-2-integrated-qa/`](review/phase-2-integrated-qa/README.md): event-led
homepage at 320 px, keyboard-focus deck at 1440 px, selected touch card at 390 px, and the no-script
fallback at 390 px. Review found no clipped primary copy, page-level horizontal overflow,
unreadable essential poster information, hidden focus, control overlap, insufficient tap access,
or hover-only event destination. Contrast and landmark semantics remain covered by axe and
Lighthouse. No candidate real poster or inferred event fact was used.

## Defects and checkpoint boundary

No material production behavior defect was found. Checkpoint 8 exposed evidence gaps rather than
an architecture flaw: no single test previously exercised the complete bilingual event-state and
security matrix, backup/restore stopped at persistence/recreation coverage, Lighthouse audited one
route per run, and minimum-width/interaction fallback evidence was not committed. The new
integrated smoke, verifier, regression tests, multi-route audit support, and captures close those
QA gaps without redesigning the application.

The initial integrated harness correctly stopped before restoration because its PostgreSQL
identity assertion inspected the root-owned init wrapper instead of the actual server process; the
test was corrected to require every PostgreSQL server process to run as `postgres`. A second test
assertion used uppercase text against semantically equivalent mixed-case HTML and was corrected.
Neither issue changed or weakened a production control.

Checkpoint 9 handoff was not implemented. There is still no reservation, payment, public account,
analytics, new event content, real publication, new gateway route, or database migration.

## Operator-required validation and remaining risk

These checks were not run and are not claimed: real production host access, public DNS, a real TLS
certificate/renewal, installed host Nginx reload, encrypted production backup destination and
retention, real production-data restoration, monitoring/alert delivery, owner staff credentials
and recovery, final event publication, legal/contact inputs, and approved original brand assets.
Exact safe commands and expected results are recorded in `docs/DEPLOYMENT.md` under “Operator-
dependent production signoff.”

Until those steps are completed, remaining launch risk is operational rather than a known local
code failure: certificate/DNS correctness, backup confidentiality and recoverability, alert
delivery, real staff MFA ownership/recovery, and content/asset approval are unproven in the target
environment. Do not treat this local integrated QA report as authorization to publish a real
event.

---

# Phase 2 checkpoint 7 validation

Validated on 2026-09-10 against `feat/phase-2-container-topology`, including the PR #6 client-IP,
deployment-scope, and isolated-restore static-volume review follow-ups. This checkpoint adds only
the container gateway, production network/volume topology, host proxy example, operational
lifecycle, and their regression coverage. Checkpoint 6 rendering and event behavior are preserved;
checkpoint 8 integrated QA is not included.

## Automated gates

| Gate                                                             | Result                                                                                                                                                                                                             |
| ---------------------------------------------------------------- | ------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------ |
| `docker compose config`                                          | Passed: the resolved model contains one loopback-published gateway, explicit application/database networks, and no frontend/backend/database host binding                                                          |
| `docker compose --profile tools run --rm --build backend-check`  | Passed: Ruff format/lint; no pending migrations; Django system/deployment checks; migrations; 69 tests in 11.951 s; no known installed-environment vulnerabilities                                                 |
| `docker compose --profile tools run --rm --build frontend-check` | Passed: Prettier, ESLint, 0 Astro diagnostics, 29 unit tests, mixed Astro Node build, 8-route/58-file production-output validation, and 43 browser/integration/accessibility tests; 26 opt-in visual tests skipped |
| `npm run smoke:production-topology`                              | Passed: isolated production stack, distinct Axes client lockouts, forwarding-chain rejection, explicit migration/static jobs, gateway routes/security, all health checks, and persistence across recreation        |
| Gateway and host-example Nginx `nginx -t`                        | Passed inside the pinned unprivileged gateway image; the smoke also runs the gateway check before startup                                                                                                          |
| `npm run check`                                                  | Passed locally: formatting, ESLint, 0 Astro diagnostics across 65 files, and all 29 unit tests                                                                                                                     |
| `git diff --check`                                               | Passed with no whitespace errors                                                                                                                                                                                   |

The frontend browser gate reran the existing checkpoint 6 route, interaction, accessibility,
metadata, failure-state, 320–1440 px overflow, keyboard, touch, and reduced-motion regressions. No
visual markup or styling changed, so the opt-in screenshot suite was not rerun and no screenshots
were replaced. The 29 unit tests include a restore-workflow regression that requires the explicit
`backend-static` job to appear before restored gateway startup while preserving the exported
project, random-port, and compatible-tag scope.

## Production-topology coverage

The smoke uses a fresh Compose project with production Django HTTPS/secure-cookie settings,
non-default application/database credentials, and a random loopback host port. It proves:

- gateway is the sole host-bound service and is connected only to the application network;
- Astro, Django, and PostgreSQL have no host bindings, while all four services become healthy;
- Albanian/English homepages, event index, both localized event details, sitemap, and a real 404
  retain their status/content through gateway;
- the public event API retains its published-only representation, ETag, and conditional 304;
- anonymous `/staff/` redirects to the Django login boundary with `no-store`, secure/HttpOnly CSRF
  cookie behavior remains active, and collected Django Admin CSS is served;
- five failed staff logins from one sanitized forwarded IPv4 address lock only that
  username/address pair, a different address remains unlocked, and Axes stores separate attempt
  counts and audit addresses; a multi-value forwarding chain is replaced by a valid socket peer;
- a real randomized processed WebP derivative is served with immutable caching, while the matching
  managed original path returns 404;
- a 17 MiB staff request receives 413 at gateway, while ordinary public-page writes receive 405;
- trusted original HTTPS reaches Django without disabling `SECURE_SSL_REDIRECT`; an equivalent
  gateway request without the trusted scheme receives Django's public-host HTTPS redirect;
- dynamic HTML carries exactly one matching request-specific CSP nonce, changes nonce between
  responses, and contains neither `unsafe-inline` nor `unsafe-eval`;
- checked responses expose no private service hostnames, internal exception type, or traceback;
- forcing recreation of database, backend, Astro, and gateway without rerunning migrations or
  `collectstatic` retains the synthetic database record, derivative, and collected static asset;
- migration and static collection services remain removable `tools` profile jobs rather than
  normal startup services.

The synthetic event and 120 × 180 generated poster existed only in disposable project-scoped
database/media volumes. The smoke removed its containers, networks, and volumes on exit. It did not
read candidate posters, touch the development database, or publish a real event.

## Configuration and delivery decisions covered

- Pinned unprivileged gateway runtime; non-root user, dropped capabilities, read-only root,
  explicit tmpfs, health/restart/graceful-stop behavior, and read-only static/media mounts.
- Separate application and internal database networks with Django as the sole bridge.
- Same-origin Astro, API, staff, static, and derivative routing; all other media paths denied.
- Host-boundary forwarding-header replacement, gateway normalization, public-host redirects, safe
  proxy limits/timeouts, strict single-address Axes resolution, one normalized non-CSP
  security-header set, and exact Astro CSP pass-through.
- API cache/validator pass-through, staff `no-store`, conservative collected-static caching, and
  immutable hashed frontend/processed-media caching.
- Explicit migrations/static collection, named persistent volumes, one exported immutable tag set
  across deployment jobs/services, and an isolated restore sequence whose project, random port,
  and compatible tags remain exported for every command and whose explicit static collection
  completes before the restored gateway starts.

## Checkpoint boundary and known limitations

- Checkpoint 7 adds no migration, backend/API schema, frontend route/content/design, real event,
  reservation, payment, public account, analytics, Redis, Celery, worker, or custom staff UI.
- Checkpoint 8 integrated QA has not begun. This report does not claim a real host-Nginx/TLS
  deployment, Lighthouse/security signoff, production monitoring, or an operator-run encrypted
  backup restoration.
- Production backup destination, retention, owner, alerting, staff roster/MFA recovery, final
  event content/publication, legal inputs, and production brand assets remain documented owner
  limitations.

---

# Previous Phase 2 checkpoint 6 validation

Validated on 2026-09-10 against `feat/phase-2-astro-dynamic`. This checkpoint replaces the
transitional Astro event collection with server-side reads from the private Django API and adds
only the Astro dynamic migration. Checkpoint 7 routing and topology are not included.

## Automated gates

| Gate                                                             | Result                                                                                                                                                                                                                                          |
| ---------------------------------------------------------------- | ----------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------- |
| `docker compose --profile tools run --rm --build backend-check`  | Passed: Ruff format/lint; no pending migrations; Django system/deployment checks; all migrations; 65 tests in 10.615 s; no known installed-environment vulnerabilities                                                                          |
| `docker compose --profile tools run --rm --build frontend-check` | Passed: Prettier, ESLint, 0 Astro diagnostics, 22 unit tests, mixed Astro Node build, production-output validation, and 43 browser/integration/accessibility tests; 26 opt-in visual tests skipped                                              |
| `npm run smoke:production-integration`                           | Passed: isolated production-configured PostgreSQL/Django/Astro stack; synthetic empty-alt/empty-lineup event rendered through five localized Astro routes; ordinary direct Django HTTP returned a 301 HTTPS redirect without the trusted header |
| `npm run test:visual`                                            | Passed: 26 visual captures at 320, 390, 1024, and 1440 px, including five checkpoint 6 PR captures                                                                                                                                              |
| `npm run audit:lighthouse`                                       | Passed empty API state: Performance 100, Accessibility 100, Best Practices 100, SEO 100; LCP 1,374 ms; CLS 0                                                                                                                                    |
| `npm run audit:lighthouse:fixtures`                              | Passed synthetic event state: Performance 99, Accessibility 100, Best Practices 96, SEO 100; LCP 1,941 ms; CLS 0.000127                                                                                                                         |
| `docker compose build web` and loopback runtime smoke            | Passed: pinned Astro Node standalone image built; web/backend/database healthy; only web bound to `127.0.0.1:3010`; homepage, About, and dynamic sitemap returned 200; unknown event returned 404; dynamic CSP contained a per-response nonce   |

The gate figures above are recorded from the requested final reruns. The integration smoke created
one unmistakably synthetic published event only in fresh project-scoped database/media volumes and
removed those containers and volumes on completion. The development database was not changed, and
no real event was created or published for validation.

## Frontend and integration coverage

- Strict typed client validation for list/detail envelopes, localized public fields, reciprocal
  paths, date invariants, statuses/timing, and managed WebP derivative metadata only.
- Server-only origin validation, no credentialed URLs, a fixed trusted `X-Forwarded-Proto: https`
  header, redirect rejection, a configurable 250–5,000 ms timeout, one bounded safe retry, and a
  100-event-per-window ceiling that fails instead of silently truncating.
- API 404 to localized real 404 mapping; status/content-type/network/schema failures to designed
  localized 503 responses with `no-store` and no internal URL, exception, or private-record leak.
- Featured/earliest/current event selection, five-card limit, separate upcoming/past groupings,
  scheduled/postponed/cancelled labels, and genuine empty behavior.
- Django-valid empty optional poster alt text and lineup values are accepted. Empty lineups emit no
  homepage, card, or detail-section markup.
- Pointer, keyboard, explicit touch selection, Escape reset, no-JavaScript, reduced motion,
  navigation, reciprocal language links, minimum-width overflow, and axe accessibility coverage.
- Dynamic localized canonical/hreflang, Open Graph poster derivative, `MusicEvent` JSON-LD without
  fabricated offers, current published-event sitemap entries, and truthful sitemap failure.
- A fresh cryptographic CSP nonce on every dynamic response, matching nonce attributes on scripts
  and JSON-LD, and explicit absence of `unsafe-inline` and `unsafe-eval`.
- Production output confirms eight stable localized editorial routes plus the bilingual 404 are
  prerendered; event-dependent routes are not static files. The 58-file output contains no source
  maps, environment files, fixture text, internal API origin/path, or browser-facing API config.

## Visual evidence

Five representative captures and reproduction notes are committed under
[`docs/review/phase-2-astro-dynamic/`](review/phase-2-astro-dynamic/README.md). They show the
API-backed homepage and event detail at 1440 × 1000 and 390 × 844 plus the designed 503 state at
1440 × 1000. The API and poster data are unmistakably synthetic development fixtures. Manual
inspection found no clipping, page-level overflow, overlapping controls, or illegible primary
copy; the established Signal Interference composition remains intact.

## Checkpoint boundary and known limitations

- The final checkpoint 7 container gateway does not exist. The intermediate loopback-bound Astro
  Node `web` service talks directly to private Django; Django and PostgreSQL retain no host port.
- Managed poster URLs are same-origin `/media/` paths, but public derivative serving is deliberately
  deferred to checkpoint 7. Missing derivatives retain accessible event text and a branded visual
  fallback.
- The committed host Nginx bootstrap example still represents the previous static header policy.
  It was not changed because host-Nginx work is explicitly checkpoint 7; checkpoint 6 must not be
  publicly deployed until the proxy chain preserves Astro's nonce CSP without adding a competing
  policy.
- The client deliberately fails when either API window reports more than 100 events. Checkpoint 7
  and later operational review may introduce a bounded cache or pagination UX if the programme
  grows beyond that documented review ceiling.
- No public API route, `/staff/` route, media route, gateway, host-Nginx change, reservation,
  payment, public account, analytics, or new/real event content was implemented.

---

# Previous Phase 2 checkpoint 5 validation

Validated on 2026-09-10 against `feat/phase-2-read-only-api` after the pagination review follow-up.
This checkpoint adds only the published-only Django events API. Astro still reads its transitional
content collection, Django remains private, and no public route or visual design changed.

## Automated gates

| Gate                                                                                                                      | Result                                                                                                                                                                                                                  |
| ------------------------------------------------------------------------------------------------------------------------- | ----------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------- |
| `docker compose --profile tools run --rm --build backend-check`                                                           | Passed: Ruff format and lint; no pending migrations; Django system and deployment checks; all migrations; 65 tests in 7.394 s; installed-environment audit with no known vulnerabilities                                |
| `docker compose --profile tools run --rm --build backend-check python manage.py test tests.test_public_api --verbosity 2` | Passed: 17 focused public API tests in 0.660 s                                                                                                                                                                          |
| `docker compose --profile tools run --rm --build frontend-check`                                                          | Passed: Prettier, ESLint, 0 Astro diagnostics across 58 files, 11 unit tests, 13-page production build, 12-route/40-file production validation, 37 browser tests; 26 opt-in visual tests skipped                        |
| `docker compose up -d --build backend` and private API smoke                                                              | Passed: production-target backend image built; Django and PostgreSQL healthy with private container ports only; Albanian upcoming list returned 200, an ETag, documented cache policy, and the four-field page envelope |

The running development database contained no published events, so the private API smoke returned
the expected empty `results` with `count: 0`; it did not create or publish test data. The Django
deployment check continues to report only the two deliberately silenced host-Nginx-owned HSTS
subdomain/preload warnings documented at checkpoint 4.

## API coverage

- Published-only list and slug detail responses in Albanian and English, with Albanian defaults
  and rejection of unknown, duplicated, or malformed query input.
- Public-field allowlisting: no UUID/database identifiers, audit actors or timestamps,
  publication internals, other-language content, original uploads, or filesystem paths.
- Indistinguishable 404 responses for unknown, draft, and intentionally unpublished slugs.
- Separate lifecycle status and derived timing for scheduled, postponed, cancelled, current,
  future, and past events; stable chronological and reverse-chronological ordering.
- Bounded pagination with a default limit of 6, maximum limit of 20, and exact offset range of
  0–10,000. Boundary tests accept 10,000 and reject 10,001 plus a value above PostgreSQL's bigint
  range with 400/no-store and zero database queries. Pagination retains deterministic relative
  links and constant query budgets of two queries for list and one for detail.
- GET/HEAD/OPTIONS-only behavior, 405 write rejection, strong content ETags, documented public
  cache policy, and conditional 304 responses for list and detail.
- Managed responsive WebP derivative URLs, dimensions, format, and localized alt text only.

## Checkpoint boundary and known limitations

- No database migration was added; the checkpoint 4 Event schema and staff/security behavior are
  unchanged.
- Checkpoint 6's Astro Node/SSR migration and API consumption are not implemented. The public site
  therefore remains on the transitional Astro event collection.
- Checkpoint 7's gateway/API/media routing, proxy limits, and production topology are not
  implemented. Django, PostgreSQL, `/api/v1/`, and `/staff/` remain private with no host binding.
- No real event data was created or published. No frontend or staff UI changed, so new visual
  screenshots were neither required nor generated.
- Production staff operations, backup ownership/retention, final hosts/origins, public cache
  ownership, and real event content remain owner/operator TODOs.

---

# Previous Phase 2 checkpoint 4 validation

Validated on 2026-09-09 against `feat/phase-2-backend-foundation`. This checkpoint adds only the
Django/PostgreSQL backend foundation. The public Astro source and design are unchanged and remain
disconnected from Django until checkpoint 6.

## Automated gates

| Gate                                                              | Result                                                                                                                                                                                                                                |
| ----------------------------------------------------------------- | ------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------- |
| `docker compose --profile tools run --rm --build backend-check`   | Passed: Ruff format and lint; no pending migrations; Django system check; Django deployment check; migrations; 48 tests in 11.970 s; installed-environment audit with no known vulnerabilities                                        |
| `docker compose --profile tools run --rm --build backend-migrate` | Passed: explicit migration job; all migrations applied and no pending migration                                                                                                                                                       |
| `docker compose --profile tools run --rm --build backend-static`  | Passed: 131 Django/staff static files collected; final refresh copied 1 changed file and retained 130 unchanged files                                                                                                                 |
| `docker compose --profile tools run --rm --build frontend-check`  | Passed: Prettier, ESLint, 0 Astro diagnostics across 58 files, 11 unit tests, 13-page production build, 12-route/40-file production validation, 37 browser tests; 26 opt-in visual tests skipped                                      |
| `docker compose build web backend`                                | Passed: final pinned Astro/Nginx and Django/Gunicorn production images built                                                                                                                                                          |
| Backend and database health                                       | Passed: Django and PostgreSQL healthy on private container ports; no backend/database host bindings                                                                                                                                   |
| Isolated production-configuration health smoke                    | Passed: Django and PostgreSQL healthy with production environment, host, HTTPS redirect, secure-cookie, and non-default database settings; trusted internal probe returned 200; plain HTTP returned 301 to the exact HTTPS health URL |
| Staff visual workflow                                             | Passed: TOTP login and draft-only event list/editor captured in the pinned Playwright container at 1440 × 1000 and 1024 × 768; no page-level horizontal overflow                                                                      |

The Django deployment check reports two deliberately silenced HSTS subdomain/preload warnings.
Host Nginx owns final HSTS, and those flags remain disabled until checkpoint 7 verifies every
applicable hostname over HTTPS. All other deployment warnings are treated as failures.

## Backend coverage

- Domain validation: timezone-aware ordering, optional doors boundary, localized publication
  completeness, lifecycle/publication separation, stable slug shape, ordered bounded lineup,
  server-managed publication time, derived past state, and featured-event replacement/selection.
- Database enforcement: start/end and doors constraints, complete published rows, consistent
  featured state, and at most one published scheduled/postponed feature.
- Authorization: anonymous, non-staff, and password-only/non-TOTP staff denial; least-privilege
  Event editor permissions; no signup; CSRF enforcement; request-user attribution; and payload
  actor-field exclusion.
- Authentication/security: actual TOTP login, five-attempt username-plus-IP rate limiting,
  Argon2-first strong password configuration, secure production cookie requirements, production
  environment and database-credential fail-closed guards, an HTTPS-aware internal health probe
  without a public redirect exemption, and private QR provisioning.
- Upload attacks/processing: JPEG/PNG/WebP decode acceptance; SVG, malformed, truncated, spoofed
  extension/MIME, encoded-byte, and decoded-pixel rejection; traversal-resistant randomized names;
  orientation normalization; metadata stripping from managed original and derivatives; responsive
  WebP generation; and transaction-safe media replacement/deletion.
- Operations: migration leaf consistency, explicit migrations/static collection, fixture opt-in,
  production-image fixture exclusion, system/deployment checks, and dependency audit.

## Visual evidence

The final staff captures and reproduction notes are committed under
[`docs/review/phase-2-backend-foundation/`](review/phase-2-backend-foundation/README.md). The images
use a generated poster and visibly synthetic draft only; no candidate or real event is published.
Manual review found clear grouping, readable operational fields and poster metadata, practical
controls, and no clipping or horizontal overflow at either width.

## Checkpoint boundary and known limitations

- Checkpoint 5's published-only public API is not implemented.
- Checkpoint 6's Astro Node/SSR migration and Django integration are not implemented.
- Checkpoint 7's final gateway, media routing, proxy limits, and production topology are not
  implemented. Django and PostgreSQL remain private and are not available through the public site.
- The production staff roster, MFA recovery/emergency procedure, backup destination/retention/owner,
  final hosts/origins, and real event content remain owner/operator TODOs.
- No real event data is included or published. The development fixture is opt-in, draft-only,
  unmistakably labelled, and its command is absent from the production backend image.

---

# Previous Phase 2 checkpoint 3 validation

Validated on 2026-09-09 against `feat/phase-2-foundation` after the P1 event-homepage review
follow-up. This remains frontend-only checkpoint 3 work; Django/backend checkpoint 4 has not
started.

## Baseline context

- The original checkpoint 3 baseline and final gates passed before this follow-up.
- The Astro event collection was genuinely empty, but the homepage did not consume it and would
  therefore have continued to show the empty state after a real published entry was added.
- The three newly tracked poster files had generic numeric names and no explicit non-production
  inclusion boundary.

## Current automated gates

| Gate                                | Result                                                                                                                                                |
| ----------------------------------- | ----------------------------------------------------------------------------------------------------------------------------------------------------- |
| `npm run build`                     | Passed: formatting, ESLint, Astro diagnostics, 11 unit tests, 13-page production build, sitemap, and production-output validation                     |
| Astro diagnostics                   | Passed: 0 errors, 0 warnings, 0 hints across 59 files                                                                                                 |
| Production validator                | Passed: 12 localized canonical routes and 43 generated files; fixture names/routes absent; internal links, metadata, hreflang, sitemap, and 404 valid |
| `npm run test:e2e`                  | Passed: 37 functional/browser tests; 26 opt-in visual tests skipped                                                                                   |
| `npm run test:visual`               | Passed: 26 screenshots, including the five committed PR review captures                                                                               |
| `npm run audit:lighthouse`          | Passed: Performance 100, Accessibility 100, Best Practices 100, SEO 100; LCP 1,658 ms; CLS 0                                                          |
| `npm run audit:lighthouse:fixtures` | Passed: Performance 98, Accessibility 100, Best Practices 100, SEO 100; LCP 2,342 ms; CLS 0.00013                                                     |
| `npm audit`                         | Passed: 0 known vulnerabilities                                                                                                                       |

## Event behavior covered

- Valid featured-event priority and earliest-upcoming fallback.
- In-progress scheduled events remain eligible until their `endsAt` boundary.
- Rejection of draft, cancelled, and past featured candidates.
- Chronological secondary selection with a hard five-card cap.
- Separately typed and visibly labelled upcoming and recent-past groups.
- Genuine zero-published-event fallback and no-upcoming-with-history behavior.
- Pointer hover, keyboard focus, explicit mobile tap selection, Escape reset, reduced motion,
  and a readable linked list when JavaScript is disabled.
- Real localized detail destinations, reciprocal language links, localized metadata, and truthful
  `MusicEvent` data without fabricated offers.
- Unique SVG resource IDs when multiple event frequency fields render together.
- No page-level horizontal overflow in the empty and fixture event homepages from 320 to 1440 px.
- Exact opt-in fixture loading and both build-time and browser-level proof that a normal production
  build excludes fixture content and routes.

## Visual evidence

The five requested captures are committed and linked from
[`docs/review/phase-2-foundation/README.md`](review/phase-2-foundation/README.md):

- Homepage with events at 1440 × 1000.
- Homepage with events at 390 × 844.
- Homepage empty state at 1440 × 1000.
- About page at 1440 × 1000.
- About page at 390 × 844.

The event captures use only visibly marked visual fixtures. Manual inspection found no page-level
overflow, clipped primary content, overlapping CTA controls, or illegible card metadata. The mobile
deck is an explicitly labelled horizontal region with visible selection controls and separate links.

## Fixture and checkpoint boundary

Normal builds load only `src/content/events/`. The opt-in fixture build loads the clearly named
records and poster assets under `src/content/event-fixtures/`, writes to ignored `dist-fixtures/`,
and never runs in the production Dockerfile. The production validator fails if fixture markers
appear in `dist/`.

No Django, PostgreSQL, Node adapter, event API, staff administration, upload processing, or
container-topology change is included. Checkpoint 6 is still responsible for replacing the
transitional collection source with Django/SSR without redesigning the routes or event components.
