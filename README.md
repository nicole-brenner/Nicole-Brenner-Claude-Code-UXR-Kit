# Nicole Brenner's UXR Claude Code Kit

A set of Claude Code skills built for UX researchers, designers, PMs, and anyone doing research-adjacent work. Each encodes working knowledge from a real research task — not theory, not "best practice in general," just things that worked once and were worth keeping.

## What's in here

### Skills

- **[`transcript-analysis`](skills/transcript-analysis/SKILL.md)** — Per-session analysis for moderated interviews and concept testing. Produces five deliverables per session: a full analysis doc, a tracker row, running signal updates across hypotheses, a behavioral cross-check flag, and a hypothesis/ideas Google Sheet. Includes a publication pipeline (Google Doc + 3-bullet Slack top-line). Framework is study-agnostic; you bring the hypotheses and tracker schema. Built-in style guardrails prevent the most common analysis errors (dramatized divergence, unhedged self-report, session logistics commentary).

- **[`concept-test-guide`](skills/concept-test-guide/SKILL.md)** — Generate a moderator guide for a concept test or prototype validation study. Reads a live research brief (Google Doc), extracts hypotheses, loads prior session analyses if the study is already in flight, and produces a calibrated guide with prototype tasks, hypothesis tracking table, pre-session checklist, and probes tuned to what's already been learned. Pairs with `transcript-analysis`.

- **[`screener-writing`](skills/screener-writing/SKILL.md)** — Draft or review a moderated-study recruitment screener. Produces neutral, hidden-qualifier screener content with standard gates (B2B, English-speaking, consent), per-question programming notes, and a consolidated stratification quota table. Two modes: draft from a research brief, or review/tighten an existing draft.

- **[`screener-test`](skills/screener-test/SKILL.md)** — Test a live SurveyMonkey screener using a browser automation tool. Applies two lenses (qualification logic + broken mechanics), produces a structured report. Catches "radios masquerading as checkboxes," ceiling-too-low range questions, and missing screen-out logic. Never submits — won't pollute response data.

- **[`interview-observer-brief`](skills/interview-observer-brief/SKILL.md)** — Generate a stakeholder observer invite for a moderated session. Looks up a participant in a Google Sheets recruiting tracker, combines screener data with behavioral profile data, and formats a ready-to-send invite with observer expectations, a notetaking link, and a participant brief.

- **[`meeting-decisions`](skills/meeting-decisions/SKILL.md)** — Extract decisions from a meeting input (transcript, notes doc, pasted text). Two tiers: decisions the researcher influenced (traceable to research or framing they introduced) and decisions named in the room. Pairs with `meeting-impact`.

- **[`meeting-impact`](skills/meeting-impact/SKILL.md)** — Extract impact receipts from a meeting input across three categories: cross-team adoption signals, methods that traveled, and stakeholder reach. Output formatted for an impact tracker or promo materials. Pairs with `meeting-decisions`.

- **[`uxr-cohort-pull`](skills/uxr-cohort-pull/SKILL.md)** — Pull a behavioral cohort from a data warehouse for research recruiting. Encodes the pattern for event-type discovery, time-horizon sanity checks, cohort SQL, pool sizing, and a two-file CSV output (working file + recruiting-platform import-ready file). **Requires setup:** fill in your data warehouse schema details in `references/canonical-tables.md` before using.

- **[`process-audit`](skills/process-audit/SKILL.md)** — Audit how the researcher is working — both the underlying work and their Claude Code collaboration pattern. Audits against the user's own stated values, not a generic frame. Designed for non-dev users (researchers, designers, PMs, ops, analysts). Output: honest critique plus candidate learnings formatted to drop into memory or a learnings file.

### Prompts

`prompts/` holds reusable prompt fragments you can paste directly into a session without triggering the full skill:

- **[`transcript-analysis-style-guardrails.md`](prompts/transcript-analysis-style-guardrails.md)** — The style guardrails baked into `transcript-analysis`. Paste into any analysis session where you're not using the skill (e.g., Claude.ai, non-standard study format).

## Who this is for

UX researchers, designers, PMs, ops partners, and anyone doing research-adjacent work using Claude Code. Most skills assume:

- A Google Workspace (Docs, Sheets) — used for publishing analysis docs and reading briefs
- `transcript-analysis`, `concept-test-guide`, `meeting-decisions`, `meeting-impact`, and `process-audit` work with pasted text and have no external dependencies
- `screener-test` requires a browser automation tool (the skill uses a generic reference — adapt to your tooling)
- `uxr-cohort-pull` requires data warehouse access and upfront schema configuration (see `references/canonical-tables.md` in that skill)

## Install

```bash
git clone https://github.com/nicole-brenner/Nicole-Brenner-Claude-Code-UXR-Kit.git ~/Nicole-Brenner-Claude-Code-UXR-Kit

# Symlink the skills you want (or all of them)
ln -s ~/Nicole-Brenner-Claude-Code-UXR-Kit/skills/transcript-analysis      ~/.claude/skills/transcript-analysis
ln -s ~/Nicole-Brenner-Claude-Code-UXR-Kit/skills/concept-test-guide       ~/.claude/skills/concept-test-guide
ln -s ~/Nicole-Brenner-Claude-Code-UXR-Kit/skills/screener-writing         ~/.claude/skills/screener-writing
ln -s ~/Nicole-Brenner-Claude-Code-UXR-Kit/skills/screener-test            ~/.claude/skills/screener-test
ln -s ~/Nicole-Brenner-Claude-Code-UXR-Kit/skills/interview-observer-brief ~/.claude/skills/interview-observer-brief
ln -s ~/Nicole-Brenner-Claude-Code-UXR-Kit/skills/meeting-decisions        ~/.claude/skills/meeting-decisions
ln -s ~/Nicole-Brenner-Claude-Code-UXR-Kit/skills/meeting-impact           ~/.claude/skills/meeting-impact
ln -s ~/Nicole-Brenner-Claude-Code-UXR-Kit/skills/uxr-cohort-pull          ~/.claude/skills/uxr-cohort-pull
ln -s ~/Nicole-Brenner-Claude-Code-UXR-Kit/skills/process-audit            ~/.claude/skills/process-audit
```

Restart Claude Code. Skills appear in your `available_skills` list and trigger on the phrases described in each `SKILL.md`'s `description` field.

### Updating

```bash
cd ~/Nicole-Brenner-Claude-Code-UXR-Kit && git pull
```

## How the skills work

Each skill is a directory:

```
skills/<skill-name>/
├── SKILL.md              # frontmatter + instructions Claude follows when triggered
├── references/           # optional — files Claude loads as needed
└── assets/               # optional — templates / scripts the skill points to
```

The `description` in each `SKILL.md` is the trigger logic. Edit it if the default phrasing doesn't match how you'd actually ask.

## Adapting for your stack

Several skills reference specific tools by name (Google Docs MCP, SurveyMonkey, etc.) because those are the tools I use. If your stack is different, edit the relevant `SKILL.md` `description` and instructions. The methodological content — what to analyze, what to produce, in what order — is the part worth keeping. The tool names are just wiring.

`uxr-cohort-pull` requires the most adaptation: fill in `references/canonical-tables.md` with your data warehouse table names, column names, and recruiting platform identifier before using it.

## Contributing

This is a personal kit. The value of these skills is opinionated, specific working knowledge — universalizing them usually makes them less useful. If something is factually wrong (a SQL pattern that no longer works, a SurveyMonkey behavior that changed), open an issue or send a PR.

If you want to adapt this kit for your team, fork it — that's the right move.

---

Built by [Nicole Brenner](https://nicolebrenner.substack.com). UXR-flavored by design — reflects how I work, not how Claude Code "should" be used in general.
