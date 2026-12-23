# Shatter (Forever) Agent Instructions

## Project
Shatter is a standalone guided-disenchanting addon. **This repository is the World of Warcraft:
Forever build** (Interface `16001`, Lua 5.1): Vanilla content on Blizzard's Retail (Mainline)
codebase. `Spotnick2/Shatter` was the TBC Anniversary addon; the Forever version continued its
history from `25886ea` and replaced it on `main`. The TBC code is frozen at the tag `v0.1.22-alpha` (the
`tbc` branch is deleted; `C:\Projects\Shatter` is an old local clone of it). Do not port changes
to or from the TBC code without being asked. (`Spotnick2/Shatter-Forever`, where the port was
developed, is archived; its PRs #1-#13 hold the review history.)

It must stay lightweight, native-feeling, and independent of ElvUI, TSM, Postal, Gargul, or other
heavy runtime dependencies.

## Forever first
- **The porting guide is canonical:** `C:\Projects\WoW\References\Docs\PORTING-TBC-TO-FOREVER.md`. Read the
  sections you touch. New addon-agnostic findings go there; Shatter-specific ones go in
  `docs/forever-api-notes.md`.
- **The API dump:** the highest build in `C:\Projects\WoW\References\Forever\api\`
  (`forever-api-<version>.<build>.md`). The tests check against the build `tests\kit.pin` names,
  which can be an older one.
- **The client's own UI source:** `C:\Projects\WoW\wow-ui-source` (`forever` branch). Read
  `SecureTemplates.lua`, `Blizzard_MailFrame`, etc. before reasoning about Blizzard behaviour.
- **Removed globals go through `Shatter.API`** (`Compat.lua`), never bare and never injected into
  `_G`. Struct-vs-tuple matters: `C_Container.GetContainerItemInfo` returns a struct,
  `C_Item.GetItemInfo` keeps the Classic tuple and returns nothing on a cache miss.
- **Content is Vanilla:** level cap 60, profession cap 300, no Outland materials or items.
- **Measured beats reasoned.** A function in the dump is not a working function; probe in game.
  The probe is ShatterProbe, a ForeverProbe module (`Tools/ShatterProbe`, `/fp sh`;
  `pwsh Tools/deploy.ps1 -Probe`). Its open questions and results are in `docs/FOREVER-PROBE.md`.
  Its tests need the private `..\ForeverProbe` checkout, so they run locally only (CI sets
  `FOREVERPROBE_OPTIONAL=1`).
- **Persistence is verified only by a full client exit**, never by `/reload`.
- **A new client build is a diff** (the shared `forever-api-dump` skill, run centrally): with the
  same Interface, Shatter gets an issue only when a name it uses, or a table
  `Tools/gen_no_disenchant.py` reads, changed. Nothing else is re-measured, and there is no
  `Measured on ...` PR per build. `build=` in `tests\kit.pin` moves only when a name to verify
  needs that build's lists. **An Interface bump is the full check:** the dump, the kit's build, and
  the facts in `docs/forever-api-notes.md` measured again.
- **Shatter never announces the build it was checked on** (#82): no build line at login. The builds
  recorded in `ShatterDB.loadStamps` and in each learned-yield entry are diagnostic data.

## Hard Constraints
- Do not design or implement unattended gameplay automation.
- Do not bypass protected action restrictions.
- Actions that require player interaction must be modeled as a visible guided next action.
- The primary workflow should remain one clear button, one user click, one safe action.
- Mailbox and trade workflows must be delayed, event-driven, and recoverable.
- Do not assume mail, loot, bag, or trade state changes are instant.
- Simulation mode must never cast Disenchant, use an item, send mail, place trade items, or consume
  inventory. It is for development-only fake result recording.

## UI Direction
- Match the AltTracker style: dark translucent charcoal panels, thin black borders, clean
  typography, yellow active text, and restrained cyan/blue accents.
- Use native frames and APIs. Do not require ElvUI. Keep the UI compact enough to sit near the
  mailbox or trade window.
- The main frame supports persisted geometry under `ShatterDB.settings.window`; preserve the
  bottom-right grip behavior when changing layout code.
- Settings support Global and Personal profiles. `Database:GetSettings()` returns the active
  profile; do not read `ShatterDB.settings` directly. Personal profiles live under
  `ShatterDB.characterSettings[characterKey]`.
- Solo layout defaults are 660x440 with a 620x400 minimum and 900x650 maximum
  (`SetResizeBounds`). Do not lower these bounds without re-testing Expected Materials, Value,
  Session, Generated, footer buttons, Summary, and Settings at reset and minimum sizes.
- The main frame is the parent of a secure button, so it is **protected**: in combat the client
  refuses to show, hide, move, resize or rescale it. Record the request and apply it on
  `PLAYER_REGEN_ENABLED`.

## Implementation Defaults
- Interface target: Forever `16001`. Addon namespace `Shatter`, SavedVariables `ShatterDB`.
- Disenchant spell id: `13262`. Resolve its name with `C_Spell.GetSpellName(13262)` (localized);
  gate on `C_SpellBook.IsSpellInSpellBook(13262)`.
- Prefer small modules and explicit state machines over hidden background processing.
- Keep `/shatter sim` available. In the UI, simulation is a debug/development setting.
- Solo bag scans must be event-driven through `SoloMode:ScheduleScan(reason, delay)`. Do not
  rescan from UI rendering or frame visibility loops.
- Queue ordering is saved under `ShatterDB.settings.queueOrder` with per-mode keys. Keep FIFO/LIFO
  stable through `Session:AssignQueueSequence(item)`.
- The real `Shatter Next` action is a `SecureActionButtonTemplate` button armed in `PreClick` with
  `*type1 = "spell"`, `*spell1 = 13262`, `*target-bag1` / `*target-slot1`, and disarmed (all four
  set to nil) in `PostClick` of the same click. Blizzard's handler casts by spell ID and uses the
  target slot only while the spell is waiting for an item target, so a refused cast never uses
  (equips) the item. This replaced the TBC `/cast Disenchant` + `/use bag slot` macro; it is
  source-verified (`SecureTemplates.lua`) and must be confirmed in game.
- The button registers **both** edges (`"AnyUp", "AnyDown"`) with the attribute
  `useOnKeyDown = false`, so the secure action always runs on the up edge; Shatter's
  PreClick/PostClick work runs only for `LeftButton` on that edge
  (`Disenchant:IsActionEdge`). No `typerelease`. Never arm while another spell's targeting cursor
  is up, while casting, in combat, or for a locked item. Direct `CastSpellByName` /
  `C_Container.UseContainerItem` calls from addon code are protected.
- The Shatter-owned cast/progress bar lives in `UI/MainFrame.lua`. It may use `OnUpdate` only while
  visible for an active cast, result wait, simulation progress, or resize scale drag.
- The minimap button is Shatter-owned in `UI/Minimap.lua` with no external library.
- Disenchant estimates live in `Data/DisenchantTables.lua`: Shatter-owned compact Vanilla rules.
  Do not copy TSM or Enchantrix data.
- Optional pricing lives in `Integrations/AuctionData.lua` and stays best-effort only
  (Auctionator supports Forever; TSM does not load on this client).
- Expected value filters must degrade safely: no price never removes an eligible item.
- Mail Mode is an auto-activated durable batch session (`MAIL_SHOW` creates/resumes
  `sessions.activeMail`; only an explicit `Close Session` archives it). Mail sessions are
  character-scoped in `sessions.byCharacter[characterKey]`. The Input Queue is item-based.
  Mail actions (Take Attachments, Shatter Next on mail items) stay off until the mail flow is
  validated in game: `MailMode.ACTIONS_VALIDATED = false`; `/shatter mailtest` enables them for
  one session. The queue has an owner (`Queue:GetOwner()`, `solo`/`mail`): Solo scans never
  replace a Mail queue, and Shatter Next only takes items of the active view's owner. A take is
  re-matched against the current inbox first, and receipt is proven by a newly occupied bag slot.
  Attachments are scanned over all 16 receive slots (`ATTACHMENTS_MAX`). `Mail/MailSender.lua`
  stays a blocked scaffold.
- Before implementing Mail return/sending, inspect `C:\Projects\PrimalMailer` for API lessons; do
  not copy its code. Re-run SPEC.md Phase 0 mail validation on Forever first.
- Raid / Trade Mode remains a disabled placeholder until Mail Mode is accepted.
- Shatter hard-gates initialization behind the Disenchant spell. Characters without it get slash
  feedback and no active UI/event behaviour.
- Character names carry a surname on this client ("First Surname"); never key on a first name.
  The `characterKey` is the full name with no realm (`Database:GetCharacterKey()`): since the
  2026-11-20 hotfix `GetRealmName()` returns `""` (#73). Old `<name>-<realm>` keys under the full
  name are adopted on login; under the first name alone only on the player's answer
  (`UI/OldKeyPrompt.lua`), and an open mail session under any of them keeps its items reserved.

## Build, test, deploy
- `pwsh tests/run.ps1` - luac -p over every Lua file, then every `tests/test_*.lua` under Lua 5.1
  (`C:\Program Files (x86)\Lua\5.1`), then the Python tool tests. Must be green before every push,
  with LibGlass at its pin (without `$env:LIBGLASS`, the tests load the sibling `..\LibGlass` as it
  is):
  `pwsh C:\Projects\WoW\References\Tools\Use-LibAt.ps1 -Repo . -Pin -Run 'pwsh -NoProfile -File tests/run.ps1'`.
- The test scaffolding is WowTestKit (`C:\Projects\WoW\WowTestKit`; its README is the reference)
  at the commit and client build `tests\kit.pin` names. `tests\run.ps1` puts that commit in
  `%LOCALAPPDATA%\WowTestKit\<sha>` and hands off to the kit's runner; CI fetches it with
  `tests\fetch_kit.sh`. `tests\kit.lua`, `kit.ps1` and `fetch_kit.sh` are the kit's bootstrap
  copies: never edit them here. A kit need is an issue on the kit, worked around in
  `tests\wow_stubs.lua` with a `-- WowTestKit #N:` comment meanwhile. `tests\run.ps1 -KitDev`
  runs against the `..\WowTestKit` working copy instead of the pin.
- `tests/wow_stubs.lua` models **Forever, not Classic**: on top of the kit's strict globals and
  strict widgets (a method the pinned build lacks reads as nil), a list of known absences, checked
  global writes, and a refused call on a protected frame in combat raises. `tests/test_methods.lua`
  checks every widget method the exercise reaches against the pinned build. Never add a stub
  because a test failed; confirm the API in the dump or source first.
- `pwsh Tools/deploy.ps1` copies the TOC, LICENSE and every TOC-listed file to
  `C:\Program Files (x86)\World of Warcraft\_forever_\Interface\AddOns\Shatter`, preserving
  relative paths, and refuses the `_anniversary_` client. After each implementation iteration,
  deploy and tell the user to `/reload`: it loads everything a deploy brings, a brand-new addon
  folder, new files and textures, and TOC changes (porting guide section 5, re-measured
  2026-11-16). A full client exit is only for a persistence test.
- In game: `/console scriptErrors 1` (errors are off by default on this client).
- **LibGlass-1.0 is embedded** (`.pkgmeta` externals, pinned to a release tag; never committed).
  The deploy ships it at that pin, from a clean cached copy (`Use-LibAt.ps1`, #84), and prints the
  commit. `$env:LIBGLASS` wins when it's set, and `-SiblingLibs` takes the sibling checkout
  `..\LibGlass` instead, to try library work. A pin that can't be resolved deploys nothing. CI
  fetches the pinned tag. Bumping the pin is a `.pkgmeta` change plus a deploy and in-game look.
  Material changes are LibGlass PRs. `Skin.lua` is the only place that decides colours: widgets report a state (`Skin.Paint`, `Skin.Hover`), and Flat must keep painting
  the pre-glass colours. WoW Forever (the default, #23) is the tooltip's backdrop on a window panel of
  its own; panes, buttons and rows keep Flat's 1 px backdrop, recoloured, so the layout never
  depends on the look. It needs no LibGlass, so it is also the fallback for the glass looks. Rounded masks only go where `Skin.Maskable` allows (LibGlass's sliced
  masks fail on boxes small in both directions); a widget's size is set before `Skin.Fill`. See `C:\Projects\WoW\References\Docs\EMBEDDED-LIBRARIES.md`.
- **`Data/NoDisenchant.lua` is generated** (#6): `python Tools/gen_no_disenchant.py --sparse
  <ItemSparse file> --item <Item file>`, on the paths `wago.py where <Table> --hotfix` gives (one build
  for both; the shared wago-tools skill). The server's hotfixed rows are read (owner, 2026-12-22, #85):
  they hold flagged items the build doesn't ship. They come from one client's cache, so check the ids
  a run says it dropped. Never edit it by hand: hand additions go in
  `Constants.NON_DISENCHANTABLE`. `ItemScanner:CanBeDisenchanted` is the one intrinsic check (queue,
  Mail, tooltip); `IsCandidateDisenchantable` adds the player's choices.
- **The material is Pearl** (`Glass.lua`, LibGlass r11; classic if an older copy wins). A skin is a
  body over it: a tint, plus grain and wash as factors of the instance's own `STYLE`. Nothing writes
  that `STYLE`.
- **Glass UI** (`Suite.lua`; `..\GlassUI\docs\SUITE.md`): Shatter is a dynamic member. At the first
  activation, before any window is built, it asks `GlassUI.Suite.Theme("Shatter")` once. When it
  follows, the suite's body (`Suite.Body`) replaces WoW Forever/Clear/Smoked, which stay saved, and its accent
  is written into `C.ACCENT` and the accent fills. It reports `live = false`: suite changes apply
  after a /reload. Flat is still the player's and is reported as `declined`. An inactive character
  never asks.

## Repository Practices
- Workflow: issue -> branch -> PR -> **manual review by the owner** -> merge. Agents do not run
  automated PR reviews or post review comments unasked. See
  `docs/WORKFLOW.md`.
- Keep changes scoped to the current milestone.
- Do not copy proprietary addon data or UI code from TSM, Postal, Gargul, or other addons.
- Update `CHANGELOG.md` for user-visible changes.
- Keep packaging compatible with CurseForge `.pkgmeta`; CI dry-runs the BigWigs packager and checks
  the zip holds exactly the TOC's files plus LICENSE.
- **Releases:** from 1.0.0 (owner, 2026-11-01), tags are `vX.Y.Z` for a release and
  `vX.Y.Z-betaN` / `vX.Y.Z-alphaN` for a pre-release (`v1.0.0-beta1` was the first). The tag
  name sets the file type: beta or alpha on CurseForge and Wago, a pre-release on GitHub. The
  Forever alphas before it were `v0.2.<buildnumber>-alpha` (`v0.2.80-alpha`). Keep
  `## Version: @project-version@`. Add a top changelog entry, merge it, then tag `main` and push
  the tag. The `v0.1.*` tags are the TBC releases: never move or delete them.
- **A release tag (`vX.Y.Z`, not an alpha or beta) updates both READMEs** in its prep PR
  (`RELEASING.md` §3): `README.md` and `README.curseforge.md` describe what this
  release does (new features, commands, options, changed limits) and nothing it no longer does.
  `README.curseforge.md` is a presentation page that links to the GitHub README for the full guide;
  it is tracked and never ships. The PR says whether it changed: the owner pastes it into CurseForge and
  Wago after the release (§4).
- **A tag publishes three times** (`C:\Projects\WoW\References\Docs\RELEASING.md`): CurseForge
  builds its own file from the webhook. `.github/workflows/package-check.yml` checks the zip, then
  its `release` job makes the GitHub Release (zip, `release.json`, the tag's changelog section)
  and its `wago` job uploads the same zip to Wago. The notes are the tag's own section
  (`## v1.0.0-beta1`), else, for a pre-release, `## v1.0.0`, else `## Unreleased`. The TBC history's own unreleased heading must never read
  `## Unreleased` again. Republish a tag where it failed with `gh workflow run package-check.yml -f
  tag=<tag> -f publish=github|wago|both`.
- Wago Addons: project **v63QE4Gb** (`## X-Wago-ID` in the TOC, https://addons.wago.io/addons/v63QE4Gb);
  the `WAGO_API_TOKEN` repo secret is set. The upload stops if Wago doesn't list the TOC's Forever
  patch yet; run the tag again once it does.
- CurseForge: project **1545161** (https://www.curseforge.com/wow/addons/shatter), the same project
  as the TBC releases; `## X-Curse-Project-ID: 1545161` is in the TOC. Files are told apart by
  flavor (Forever: flavor `forever`, game version type 88568, from `## Interface: 16001`) and by
  version line (0.2 Forever, 0.1 TBC). This repo's CurseForge webhook fires on every push but
  packages only tags (the TBC branch pushes made no files), so pushing a tag publishes. Check the
  real CurseForge artifact, not only the CI dry run: it must be tagged for Forever only, never TBC.
