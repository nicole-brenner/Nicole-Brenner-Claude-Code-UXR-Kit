---
name: meeting-impact
description: Extract impact / receipts signals from a meeting input (transcript, Fellow link, Gong call, Google Doc, Slack thread, pasted text) across three categories — cross-team adoption signals (specific scaling/reuse asks, "every team needs this"), methods that traveled (the owner's originated artifacts/methods being reused or referenced without them in the room), and stakeholder reach (active engagement by net-new senior people, not just attendance). Writes a structured markdown impact log to a destination of the user's choice. TRIGGER when the user says "review this meeting for impact", "any adoption signals in this transcript", "stakeholder reach from this meeting", "what receipts can I pull from this", "scan this for impact tracker entries", "did anything land in this meeting", "promo / annual review evidence from this", or shares a meeting input and asks about adoption / scaling / reach / receipts. Pairs with the sibling `meeting-decisions` skill — that one extracts decisions influenced and decisions named. SKIP for meetings where the user wants thematic synthesis or general meeting summaries.
---

# Meeting impact extractor

On-demand: feed in a meeting input, get a structured impact log out across three high-bar receipt categories. The bars are tight by design — generic enthusiasm and meeting attendance don't count.

Sibling of [`meeting-decisions`](../meeting-decisions/SKILL.md) which handles decisions influenced and decisions named.

## Inputs accepted

- **Local transcript file** — `.txt`, `.md`, `.vtt`, `.srt`. Exports from Otter, Zoom, Granola, Fellow, or your meeting tool of choice.
- **Pasted transcript text** — drop it directly in the chat.
- **Google Doc URL** — meeting notes in a doc. Read with your Google Docs MCP tool (e.g., `GoogleDocsTools_readDoc`) if available.
- **Meeting notes URL** — share URL from your notes tool (Fellow, Notion, etc.). Use `WebFetch` if publicly accessible.
- **Call recording URL or ID** — use your call recording tool's MCP integration if available (Gong, Chorus, etc.).
- **Messaging thread URL** — use your messaging tool's MCP integration if available (Slack, Teams, etc.).

## Inputs to refuse — and what to ask for instead

- **Zoom recording URL** (video/audio only): no transcription tool wired in. Ask for the Zoom transcript export, or paste from Otter / Granola / Fellow.
- **Calendar invite link**: metadata only, no content. Ask for the actual notes or transcript.
- **Raw audio/video files** (`.mp3`, `.mp4`, `.m4a`): no whisper-style tool in scope.
- **Screenshots of meeting notes**: OCR not in scope. Ask the user to paste the text.

## Inputs to gather from the user

1. **The meeting input** (one of the accepted forms above).
2. **Context label** (one short phrase) — e.g. "Signal Radar review with Anthony 2026-04-29", "AI UX team meeting 2026-04-30". Used in the output header.
3. **Owner identifier** — whose impact bar to apply. The skill is filtering for "what counts as receipts for *this person's* portfolio." Default: assume the user themselves. If reviewing a peer's meeting for them, explicitly ask whose receipts should count.
4. **The owner's artifacts (optional but useful)** — if the user can name 3-8 specific artifacts they've shipped (e.g., "quarterly listening study, AI readiness survey, discovery sprint synthesis"), the skill can match references in the transcript more precisely. Without this list, fall back to surfacing any reference to "research / study / framework / method" that another person attributes to the owner.
5. **Output destination** — ask:

   > Where should I write findings?
   > (a) a research brief or synthesis doc — paste the path/URL
   > (b) create a new doc — I'll suggest a sanitized filename; you can override
   > (c) print inline, don't write anywhere
   > (d) other path

   For (b), suggest a sanitized filename like `impact-<YYYY-MM-DD>-<short-label>.md`. Do NOT default to a hardcoded folder. Confirm the full path with the user before writing.

## Three categories — the bars

### A. Cross-team adoption signals (highest priority)

**Bar:** A specific scaling/adoption ask, named follow-up, or downstream action commitment from someone outside the owner's immediate team.

**Skip:** Generic enthusiasm reactions ("amazing", "super interesting", "wow", "speechless") — even from senior stakeholders — when there is no specific ask or follow-up attached. Exposure-only reactions are not receipts. They are flattering but they don't compound.

**Example of the difference:**
- ✅ "you should absolutely scale this to the other half of the product line at some point" — specific scaling ask
- ✅ "every team needs this, we need this for [other product] as well" — specific adoption ask
- ❌ "That'd be super interesting" / "This is so good" / "I'm speechless" — exposure, not receipt

If the meeting has both — note the exposure quotes in a separate `### Reception (not receipts)` section so the user has them for memory but they don't pollute the receipts.

### C. Methods that traveled

**Bar:** Methods or artifacts the owner **originated** that other people are using, referencing, or asking to reuse without the owner driving the conversation.

**Skip:** Methods the owner adopted/scaled but did not originate. Adoption + scaling is a real contribution but belongs under cross-functional influence — NOT methods-that-traveled. The category is specifically for the owner's *patterns* spreading.

When in doubt about origination, flag the entry as `(verify origination)` rather than asserting it.

### D. Stakeholder reach (net-new exposure)

**Bar:** Active engagement, reuse, citation, or downstream action by a stakeholder who hadn't previously interacted with the owner's work in this way. The stakeholder must have *done something* with the work — not just been in the room.

**Skip:** Meeting attendance lists. "Saw the demo" without a follow-up action isn't reach. Senior people lurking in a recording isn't reach.

## Cross-meeting note

When extracting, flag any artifact / framing / ask in this meeting that the user has mentioned appearing in *other* meetings before. Cross-meeting recurrence is a higher-confidence signal than any single meeting entry — these are the **narrative anchors** for promo packets, not just discrete tracker rows. Add a `### Possible cross-meeting pattern` section if the user has provided historical context; otherwise call it out as something they could review against their existing log.

## Output format

```markdown
## Impact signals from <context>

**Date:** <YYYY-MM-DD>
**Source:** <input type — transcript file path / meeting notes URL / call ID / etc.>
**Owner:** <whose impact bar applied>

### A. Cross-team adoption signals

- **Stakeholder:** <name + role/team>
  - **Quote:** "<exact words if available, paraphrase otherwise>"
  - **Asking to scale:** <what specifically they're asking for>
  - **Source:** <meeting / Slack / async / formal request>
  - **Artifact:** <which of the owner's artifacts is the subject>
  - **Follow-up:** <named action; "tbd" if not stated>

### C. Methods that traveled

- **Artifact / method:** <name>
  - **Where it appeared:** <how it came up in this meeting>
  - **By whom:** <who referenced or reused it>
  - **Origination check:** <confirmed owner-originated | flag: verify origination>

### D. Stakeholder reach (net-new exposure)

- **Stakeholder:** <name + role/team>
  - **What they engaged with:** <which artifact>
  - **Interaction:** <commented / reused / cited / blocked-on / requested-scope-expansion / other>
  - **Notes:** <one short line>

### Reception (not receipts)

(Generic-enthusiasm quotes captured for memory but not promotion-worthy. Skip section if none.)

- <stakeholder>: "<quote>" — exposure, no specific ask

### Possible cross-meeting pattern

(Only if the user provided historical context or you can see references to recurring framings. Skip otherwise.)

- <pattern>: appeared in this meeting + <previous occurrences if known>. Worth reviewing against the user's running log for narrative-anchor framing.

---
_Draft — review before promoting to the canonical impact tracker._
```

If a section has no qualifying entries, replace its body with `_(none in this meeting)_`. Do not invent.

If the entire meeting yielded nothing in any category, output:
```markdown
## Impact signals from <context>

_(no portfolio-worthy signal in this meeting — file under "internal working session" or "discussion didn't land on the owner's surface")_
```

## Anti-scope

- **Don't extract decisions.** Decisions belong in `meeting-decisions`.
- **Don't promote anything to a canonical tracker.** Output is always a draft for the user's review.
- **Don't fabricate attribution.** If the speaker is unclear, mark "speaker unclear" or skip.
- **Don't relax the generic-enthusiasm bar.** This is the most common failure mode for impact extraction. A bloated tracker full of "they liked it" weakens the receipts when it matters.
- Be terse. Long-winded entries waste the user's review time.

## Related

- [`meeting-decisions`](../meeting-decisions/SKILL.md) — sibling skill for decisions influenced and decisions named.
