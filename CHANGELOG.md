# Changelog

## v1.0.4 - 2026-12-23

- The list of items the game never lets you disenchant is updated to the current client: Bough of the World Tree, Twisted Bough of the World Tree and Moonsilver Blade are no longer offered. It now also covers 206 items that only the game's servers list, such as Quel'Serrar, Seal of the Dawn, Rune of the Dawn, the Feralheart, Darkmantle and Soulforge sets, and Theramore and Darkspear gear.

## v1.0.3 - 2026-11-20

- `/shatter tooltip` and `/shatter skin` list their choices legibly again. They were separated by `|`, which the game hides along with the letter after it ("alwaysodifierever"); they now read `always/modifier/never` and `forever/clear/smoked/flat`.
- The list of items the game never lets you disenchant is updated to the current client: the new copy of Rhok'delar, Longbow of the Ancient Keepers is no longer offered.

## v1.0.2 - 2026-11-20

- Personal profiles work again. Since the 2026-11-20 hotfix, the game no longer tells addons the realm's name, so a character set to Personal quietly used the Global settings, and its mail session seemed to vanish. Shatter now knows each character by its full name ("First Surname"), and brings back what it saved under the old name and realm on that character's first login: the Personal choice and settings, and the mail sessions, including one still in progress (each unless the character already has its own). Only one mail session can be open: if two were left unfinished, the newer one is resumed, and the other comes back at a login after that one is closed, with its received items reserved meanwhile. Data saved under the first name alone (the game sometimes gave only that) could be another character's with the same first name, so Shatter asks once about each before taking it.
- Items received in a mail session are never offered for disenchanting while that session can't be found. Since the hotfix, a mail session started before it was out of reach, and the items taken from its mail were no longer held back.

## v1.0.1 - 2026-11-16

- Shatter's cast bar now follows the real Disenchant cast. It used to fill in 1.5 seconds and then wait for the 3-second cast to finish.
- Mail Mode: when Close Session is refused because the session still has unresolved work, the status line now says so. Before, it went blank.
- Ships LibGlass r12, whose fonts follow the client's language (Russian, Korean and Chinese text no longer shows boxes in the Glass addons that use its fonts). Shatter's own text uses the game's fonts and looks the same.

## v1.0.0 - 2026-11-14

The first stable release for WoW Forever: everything in the two betas below, plus:

- Measured odds leave out disenchants done near an Arcane Salvager. Its "Boosted Disenchanting" buff raises the chance of bonus materials, which would make the measured odds too high. Such a disenchant still counts in the session and its summary.
- Blue items at item level 20 or below, which Forever adds (mostly crafted gear), have disenchant brackets of their own in the game, armor and weapons apart. Their tooltip and the Expected Materials pane now say the estimate is unverified ("(estimate)", "(unverified)") until enough of them have been disenchanted, and their measured odds are kept apart from the level 21-25 blues. Measurements saved for blues at levels 1-25 are reset once, since they can't be split by item level.
- No more "This client is ...; Shatter was measured on ..." line at login. It was a note for the developer and now shows only in a development copy.

## v1.0.0-beta2 - 2026-11-04

- Mail Mode's "Selected mails" now works with Glass Mail: with Glass Mail loaded, a session can start from the mails ticked in Glass Mail's inbox, and the count follows your ticks. With Postal only, it reads Postal's checkboxes as before. Needs a Glass Mail version with its selection API.
- Settings, the Summary and the Raid tab no longer describe Shatter as an early plan: the pricing notes name Auctionator (the pricing addon that runs on Forever), the Settings footnote says Mail Mode's actions stay off until tested in game, and the Raid tab says what it's for. The licence now lists the libraries that ship with Shatter (LibGlass-1.0 and LibStub).

## v1.0.0-beta1 - 2026-11-01

The first beta, for the launch of WoW Forever. Versions now count from 1.0.0; the 0.2 alphas came before.

- Items the game says can't be disenchanted (enchanter-made wands, PvP insignias and rank gear, some quest items) are no longer queued, taken from the mail or given a disenchant tooltip. The list comes from the game's own item data. In a Mail session, such an item already received is marked failed rather than queued, and a received item left over keeps Close Session behind its confirm click.
- New default look, **WoW Forever**: the game's own window style (the tooltip's border and background), with matching buttons, panes and rows. Settings > Look (or `/shatter skin forever|clear|smoked|flat`) switches between WoW Forever, Clear glass, Smoked glass and Flat, immediately, even in combat. Without LibGlass, the glass looks show WoW Forever instead of Flat. With Glass UI loaded and followed, Glass UI's look still replaces every look but Flat.
- The glass is now LibGlass's **Pearl**, the Glass suite's theme: no grain, a softer light and a quieter outline. Clear and Smoked glass are bodies over it.
- Shatter follows **Glass UI**: with Glass UI loaded and its "Use Glass UI appearance" on for Shatter, the glass takes the suite's body (clear, smoked or class) and its accent. Settings then offers Glass UI or Flat, and the other looks are set in Glass UI. Choosing Flat in Shatter still turns the glass off. A change made in Glass UI applies after a /reload.
- Item tooltips show what an item disenchants into, wherever it appears (bags, bank, loot, chat links, vendors, the auction house): each material with its chance and amount, by falling chance, and the expected value when a pricing addon has prices. The measured odds are used once a bracket has them. Settings > Item tooltips (or `/shatter tooltip always|modifier|never`) shows them always, only while Shift, Alt or Ctrl is held, or never. Items Disenchant doesn't take and ignored items get nothing.
- Ignored items can be brought back: Settings lists them (Ignored items) with Remove for each and Reset all, which asks again before clearing. `/shatter ignored` lists them, and `/shatter unignore <itemID or link>` removes one. A removed item is back in the queue at once. Ignoring an item now says how to undo it, and the Skip and Ignore buttons explain the difference: Skip lasts until a /reload, Ignore until you remove it.
- Gear saved in an equipment set is never queued: a spare set (fire resistance, a second spec's weapons) can't be disenchanted by mistake. A second copy of the same item outside the set is still queued, and the queue follows changes to your sets.
- Possible upgrades can be kept: Settings > "Keep items at or above item level" leaves items at or above that level out of the Solo queue. Suggest fills it in from the lowest item level you have equipped (not the shirt or tabard), below which nothing is an upgrade. Off by default; with no level set, Settings says nothing is kept yet. Mail mode is unaffected.
- Mail Mode: a funnel recipient typed with a trailing space is now always trimmed.
- Essences with no auction price of their own are valued from the other size of the same tier: three lesser essences make one greater, so a lesser is a third of a greater and a greater three lesser. The expected value, the value filter and the tooltip count them, and the item's detail names the essence priced this way. An essence with its own price keeps it.
- Two value rules for the Solo queue, both off by default and both needing a pricing addon (Auctionator). Settings > "Only disenchant if worth more than vendoring" leaves out an item whose expected materials are worth no more than its vendor price; when only some of its materials have prices, it stays in. Settings > "Keep items worth at least N gold on the auction house" keeps items to sell instead; an item with no auction price isn't kept, and neither is a soulbound one. Mail mode is unaffected.
- Shatter Next can have a key: Options > Keybindings > Shatter > Shatter Next. One press disenchants the selected item, exactly like a click, and the key shows on the button. It does nothing while Shatter's window is closed.
- Mail Mode no longer thinks the mailbox is still open after you close it. Before, it could scan the inbox or try to take attachments with the mailbox closed, and the status didn't ask you to reopen it.

## v0.2.80-alpha - 2026-10-29

The first Forever alpha.

- Glass skins: Shatter's window and the Mail launch panel can be **Clear glass** (the new default), **Smoked glass** or **Flat** (the previous opaque look), matching the other Glass addons. Choose under Settings > Look or with `/shatter skin clear|smoked|flat`; the change applies immediately, even in combat. The glass comes from the embedded LibGlass-1.0. Without the library (a git checkout without `Libs`), Shatter stays Flat and Settings says so. Embeds LibGlass-1.0 r11.
- The Mail tab is now marked as the current tab in the Mail view, and hovering the Mail or Raid tab no longer leaves it highlighted.
- Expected materials learn from your disenchants: each real disenchant read from the loot window is counted for its quality, armor/weapon and item-level bracket, and from 20 disenchants a bracket's estimate blends the measured odds with the built-in table (shown as "measured"); the more you measure, the more it follows your results, and a rare material you have not seen yet keeps a share. Items above item level 92 are measured separately from Vanilla items. `/shatter yields` lists them, `/shatter yields reset` clears them.
- Shatter now targets World of Warcraft: Forever (Interface 16001). It continues the TBC Anniversary addon's history from `25886ea`; the TBC entries below are that history, and the TBC code is frozen at the tag `v0.1.22-alpha`.
- Ported item, spell, container and addon calls to the Forever (Retail) APIs through a `Shatter.API` adapter; the bag scan no longer errors on the removed `GetItemInfo`.
- The Enchanting gate now asks the spellbook for Disenchant directly, so real enchanters are no longer switched off; learning or unlearning Enchanting mid-session takes effect without a reload.
- Soulbound detection reads the container's bound flag instead of scanning (localized) tooltip text.
- Events the client refuses are reported in chat; if one Shatter needs to track a disenchant result is missing, Shatter Next stays disabled.
- Shatter Next now casts Disenchant by spell ID and targets the queued bag slot through Blizzard's secure targeting, so it works on non-English clients and a cast that fails to start can no longer use (equip) the item.
- Shatter Next acts on exactly one left click whatever your "cast on key down" setting is; right clicks and presses released off the button do nothing, and the button is never left armed between clicks.
- Shatter Next refuses (with a status message) while another spell is waiting for a target, while casting or channeling, for a locked item, and in combat.
- The Shatter window no longer raises blocked-action errors in combat: opening, closing, moving and resizing wait until combat ends, and Escape does not close it during combat.
- Expected materials now follow Vanilla disenchanting: Outland materials (Arcane Dust, Planar Essences, Prismatic Shards, Void Crystal) are gone, high-level greens show Illusion Dust and Greater Eternal Essence, blues Large Brilliant Shards, and epics Nexus Crystals. Items above Vanilla's item levels show "Expected Materials (unverified)".
- `/shatter sim` produces Vanilla materials from the same rules.
- Corrected uncommon shard chances (5% at 16-20, 10% at 21-25, 5% from 51) and weapon dust chances from 51.
- Mail Mode safety: a bag scan can no longer replace the mail disenchant queue, Shatter Next only disenchants items from the queue of the view you are in, a take is re-matched against the inbox as it is now, and a received item is identified by the bag slot it newly occupies (an identical item you already owned is never mistaken for it).
- A received mail item stays the sender's when you move or sort it: Shatter follows it by its item GUID, keeps it out of the Solo queue (also after a trip to the bank), and never disenchants a copy of your own that ends up in its old slot. Switching to Solo is no longer undone by a background inbox rescan.
- Mail sessions: Start New Session no longer replaces an active session (continue it, or close it first); Continue keeps changes made on the mailbox panel, and a narrower mail filter drops listed items you have not taken yet; a funnel recipient typed without pressing Enter is used; nothing but Start New Session creates a session.
- Mail Keep mode records the materials you keep instead of waiting for a return to yourself, so the session can complete.
- Postal "Selected mails" sessions keep the mails you selected when the inbox shifts, never take an unchecked identical mail instead (that one is left for you to take by hand), and switching to them on Continue uses the mails checked now; Postal is detected only when installed, loaded at most once per mailbox visit, and the selected count follows your checkbox clicks.
- Mail sessions saved before sessions were per character go back to the character that started them.
- Mail Mode reads all 16 attachment slots of a mail, and waits for item data the client has not cached yet instead of skipping those attachments.
- Mail actions (taking attachments and disenchanting mail items) are off until the mail flow has been validated on Forever; `/shatter mailtest` enables them for the current session.
- On a client build other than the one Shatter was measured on (1.60.1.70334), Shatter prints a one-line notice when it first activates (at login, or later if the spellbook loads late or login happened in combat).
- Price lookups through other addons (Auctionator, Auctioneer, TSM) can no longer raise errors in Shatter; a failing lookup simply shows no price.
- Dragging the minimap button now follows the cursor correctly when the minimap is scaled in Edit Mode.
- Added the Forever development scaffold: strict-stub Lua 5.1 test suite, TOC-driven deploy script for the `_classic_beta_` client, and a package-check CI dry run.

## TBC Anniversary history (before the fork)

## TBC: unreleased at the fork

- Improved Mail launch panel UX with tighter layout flow, clearer section spacing, and persistent funnel selector visibility.
- Improved Postal integration detection for Mail launch filters and now surfaces a Postal selected-mail option when Postal is installed, with a clear inactive-state hint when its Select module controls are unavailable.
- Polished the mailbox-attached Shatter Mail launch panel layout: tighter spacing, clearer primary/secondary session action styling, dropdown-style Funnel placeholder, and footer text kept fully inside panel bounds.
- Started the storyboard Mail Mode refactor with a mailbox-attached Shatter Mail launch panel and expand/collapse toggle button.
- Stopped auto-opening the large Mail session window on mailbox open; mailbox now shows the launch panel first.
- Scoped active Mail sessions by character instead of account-wide shared `activeMail`.
- Added startup gating so Shatter stays inactive on characters without Enchanting/Disenchant trained.
- Implemented Pass 2 mailbox launch-panel configuration with mail selection filters (`All`, `Mail from`, and Postal `Selected mails`) and return destination options (`Original`, `Funnel`, `Keep materials`).
- Wired `Start New Session` and `Continue Existing Session` to open/resume Mail sessions from the launch panel and apply saved selection/destination rules.
- Kept pending Mail Mode input items visible across mailbox refreshes when the client temporarily stops exposing attachment metadata.
- Fixed Mail Mode primary button enablement so `Take Attachments` receives both label and enabled state correctly.
- Kept Mail Mode's `Take Attachments` action clickable when selected item rows exist and made mailbox-frame detection more defensive.
- Clarified Mail Mode's first action by showing `Open Mailbox` when attachment intake is paused and the Blizzard mailbox is not open.
- Refined Phase 3 Mail Mode so the Input Queue is item-based while preserving source mail metadata internally.
- Started Phase 3 Mail Mode on a dedicated branch with durable mail sessions, mailbox auto-activation, Input/Output Queue UI scaffolding, read-only inbox scans, and guided attachment intake.
- Added a Settings profile selector with Global as the default and per-character Personal profiles.
- Reduced normal debug chat noise by moving routine disenchant flow and scan details to trace logging.
- Added explanatory tooltips to Settings controls.
- Restored the right-side inspection panel layout with compact Session and Generated sections.
- Added coin icon formatting to right-pane expected disenchant value.

## v0.1.22-alpha - 2026-05-16

- Moved Generated materials and session counters under the left queue and simplified the right pane to item details only.
- Increased the default/reset Solo window size and minimum bounds for the richer Phase 1 details layout.
- Rebalanced the Solo details pane so expected material names remain readable and Value stays available.
- Refined the Solo details pane into a compact inspection/results panel with generated material icons.
- Made the selected item details body scrollable and switched expected material rows to a safer two-line layout.
- Added queue item counts and a scrollable Solo queue list for larger inventories.
- Polished the selected item details pane with Expected Materials, Value, and Session sections.
- Added Phase 2 disenchant material estimates for Solo queue items using Shatter-owned Classic/TBC disenchant rules.
- Added optional expected value calculation from installed pricing addons: TSM, Auctioneer, or Auctionator.
- Added Settings controls for expected value filtering and value thresholds.
- Updated item detail text to show expected materials and value source when available.

## v0.1.12-alpha - 2026-05-16

- Tagged the first Shatter Phase 1 alpha release for CurseForge packaging and repository distribution.

## 0.1.0 - 2026-05-16

- Initialized the Shatter repository.
- Added CurseForge-style packaging metadata.
- Added project guardrails in `AGENTS.md`.
- Added the initial product and technical specification in `SPEC.md`.
- Added modular addon files for the Phase 1 Solo Mode foundation.
- Added saved variables, bag scanning, queue state, AltTracker-style UI shell, settings panel, and guided disenchant button scaffolding.
- Added development simulation mode for recording fake disenchant results without destroying items.
- Tightened Solo Mode eligibility so trade goods, enchanting materials, cloth bolts, and other non-equipment no longer enter the disenchant queue.
- Changed Settings into a real view state so it no longer renders over the queue and detail panels.
- Polished the Phase 1 Solo UI with a compact frame, header icon placeholder, clearer active/disabled mode tabs, improved queue row styling, user-facing item details, and a summary view.
- Hardened Skip and Ignore behavior with session tracking so skipped items stay out of the current queue while ignored items are removed immediately and persisted.
- Moved simulation behind debug/dev mode; real mode keeps the guided secure Disenchant macro flow and clearer status messages.
- Added a subtle header `SIMULATION` badge and explicit status warning only while debug simulation is enabled.
- Hardened real `Shatter Next` pending handling with timeout recovery, item-exists checks, bag-update result detection, and event debug logging.
- Added a bottom-right resize grip with drag-to-resize, Shift-drag-to-scale, right-click reset, tooltip guidance, responsive Solo layout, and persisted size/scale/position settings.
- Reworked Solo Mode scanning to use debounced event-driven scheduling with scan reasons, recursive-scan protection, quieter debug logging, and optional trace logging.
- Polished the Phase 1 Solo UI with a smaller default/reset size, lighter simulation badge, clearer diagonal resize grip, and tighter queue/detail alignment.
- Mirrored TSM's secure macro button pattern for guided disenchanting by using `*type1` / `*macrotext1`, client-aware click registration, and `/cast Disenchant;` plus `/use bag slot` macro text.
- Added a compact Shatter-owned cast/progress bar for disenchant casting, waiting-for-result, and simulation progress.
- Added a Solo queue order setting with per-mode saved-variable structure for Bag / Slot, FIFO, and LIFO ordering.
- Added CurseForge project metadata for project ID `1545161`.
- Fixed Settings view clipping at the smaller default size by moving settings controls into a reserved scrollable content area and hiding footer status text while Settings is open.
- Added a native Shatter minimap button with drag positioning, left-click toggle, right-click Settings, and a Settings checkbox to show or hide it.
