---
name: meeting-decisions
description: Extract decisions from a meeting input (transcript, Fellow link, Gong call, Google Doc, Slack thread, pasted text) in two passes — decisions the owner influenced (high bar, traceable to specific research/framing they introduced) and decisions named in the room (lighter bar, anything decided regardless of involvement). Writes a structured markdown decisions log to a destination of the user's choice. TRIGGER when the user says "review this meeting for decisions", "what decisions came out of this meeting", "extract decisions from [transcript/recording/notes]", "decisions log from [meeting]", "what got decided in this", "log the decisions from my [1:1 / team meeting / call]", or shares a meeting transcript / Fellow link / Gong call URL / Google Doc of meeting notes and asks about decisions or impact-on-decisions. Pairs with the sibling `meeting-impact` skill — that one extracts adoption signals, methods that traveled, and stakeholder reach. SKIP for meetings where the user wants thematic synthesis rather than decisions (use `ux-research-analysis`), for live PR review (use `review`), or for general meeting summaries.
---

# Meeting decisions extractor

On-demand: feed in a meeting input, get a structured decisions log out. Two passes — high-bar (decisions the owner *influenced*, with a traceable cause-and-effect to research/framing they introduced) and lighter-bar (decisions *named* in the room, useful as a log even when the owner wasn't the cause).

Sibling of [`meeting-impact`](../meeting-impact/SKILL.md) which handles adoption signals, methods that traveled, and stakeholder reach.

## Inputs accepted

- **Local transcript file** — `.txt`, `.md`, `.vtt`, `.srt`. Exports from Otter, Zoom, Granola, Fellow, or your meeting tool of choice.
- **Pasted transcript text** — drop it directly in the chat.
- **Google Doc URL** — meeting notes pasted into a doc. Read with your Google Docs MCP tool (e.g., `GoogleDocsTools_readDoc`) if available.
- **Meeting notes URL** — share URL from your meeting notes tool (Fellow, Notion, etc.). Use `WebFetch` if publicly accessible.
- **Call recording URL or ID** — if your call recording tool (Gong, Chorus, etc.) has an MCP integration, use it. Otherwise export the transcript and paste.
- **Messaging thread URL** — if your messaging tool (Slack, Teams, etc.) has an MCP integration, use it to read thread content.

## Inputs to refuse — and what to ask for instead

- **Zoom recording URL** (video/audio only): no transcription tool wired in. Ask for the Zoom transcript export, or paste from Otter / Granola / Fellow.
- **Calendar invite link**: metadata only, no content. Ask for the actual notes or transcript.
- **Raw audio/video files** (`.mp3`, `.mp4`, `.m4a`): no whisper-style tool in scope.
- **Screenshots of meeting notes**: OCR not in scope. Ask the user to paste the text.

## Inputs to gather from the user

1. **The meeting input** (one of the accepted forms above).
2. **Context label** (one short phrase) — e.g. "Design review 2026-05-01", "AI UX team meeting 2026-04-30", "PM 1:1 2026-04-29". Used in the output header. Helps apply the right bar — 1:1s and group meetings have different decision-influence patterns.
3. **Owner identifier** — whose influence trace to apply. For a peer using this skill on their own meetings, that's them. For Nicole using this on someone else's meeting (e.g., reviewing a PM's call), explicitly ask whose research/framing should count as the influence trace. Default: assume the user themselves.
4. **Output destination** — ask:

   > Where should I write findings?
   > (a) a research brief or synthesis doc — paste the path/URL
   > (b) create a new doc — I'll suggest a sanitized filename; you can override
   > (c) print inline, don't write anywhere
   > (d) other path

   For (b), suggest a sanitized filename like `decisions-<YYYY-MM-DD>-<short-label>.md`. Confirm the full path before writing.

   **If you have a running decisions log:** append new entries, don't overwrite. Add newest on top.

## Two passes

### Pass 1 — Decisions the owner influenced (high bar)

The strongest receipts. Bar to include:

- The decision happened, changed shape, or got deferred *because of* something the owner specifically said, wrote, or built in (or before) this meeting
- The trail to their contribution is concrete: research surfaced, framing introduced, data anchored, artifact produced
- Cause-and-effect is clear enough to explain to a skip-level in two sentences

**Skip:**
- Decisions the owner attended the meeting for. Co-presence is not influence.
- Generic team alignment moments where multiple people reframed something together (no traceable individual cause).
- Decisions that align with the owner's prior research but where there's no documented trail of that research informing this meeting. Adopting the same conclusion independently is not influence.

**Sub-flag — `decision_changed_by_research`:** set true only when (a) the decision shifted direction (not just "approved as proposed") AND (b) the shift is traceable to specific research the owner surfaced (not generalized "they were in the conversation") AND (c) you could explain the cause-and-effect to a skip-level in two sentences.

### Pass 2 — Decisions named (lighter bar)

Anything decided or deferred in the meeting, regardless of the owner's involvement. Useful as a decisions log.

**Skip:**
- Status updates ("we're working on X")
- Hypotheticals not committed to ("we could do X")
- Action items / TODOs (those belong in a separate task tracker)

Deferred decisions count if there's a revisit trigger ("we'll decide once Anthony weighs in," "table until next sprint"). Deferred-without-revisit is also worth logging — flag it as such so the user can decide whether to chase it down.

## Output format

```markdown
## Decisions from <context>

**Date:** <YYYY-MM-DD>
**Source:** <input type — transcript file path / meeting notes URL / call ID / etc.>
**Owner:** <whose influence bar applied>
**Seed:** <"raw ledger at <path>" if a pre-extracted decisions.md was used; otherwise omit>

### Decisions influenced (high bar)

- **Decision:** <what was decided>
  - **What changed:** <vs. what would have happened otherwise>
  - **Traceable to <owner>:** <specific research / framing / artifact they introduced>
  - **Decision moment:** <date, who decided>
  - **`decision_changed_by_research`:** <true | false>

### Decisions named (lighter bar)

- **Decision:** <what was decided>
  - **Decided by:** <who>
  - **Revisit when:** <date or condition; "tbd" if not stated; "deferred-without-revisit" if no trigger>

---
_Draft — review before promoting to the canonical decisions tracker._
```

If a section has no qualifying entries, replace its body with `_(none in this meeting)_`. Do not invent.

If the entire meeting yielded nothing in either pass, output:
```markdown
## Decisions from <context>

_(no decision-worthy signal in this meeting — file under "the meeting was about something else" or "discussion only, nothing decided")_
```

## Anti-scope

- **Don't extract impact signals** (cross-team adoption asks, methods that traveled, stakeholder reach). Those belong in `meeting-impact`.
- **Don't extract action items / TODOs** unless they're a deferred-decision with a revisit trigger.
- **Don't promote anything to a canonical tracker.** Output is always a draft for the user's review.
- **Don't fabricate attribution.** If the speaker is unclear, mark "speaker unclear" or skip.
- Be terse. The user is reviewing this; long-winded entries waste their time.

## Related

- [`meeting-impact`](../meeting-impact/SKILL.md) — sibling skill for receipts categories (adoption signals, methods that traveled, stakeholder reach).
