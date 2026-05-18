---
name: transcript-analysis
description: Run a structured per-session analysis on a moderated interview or concept testing transcript. Produces five deliverables — a full analysis doc, a tracker row, running signal updates, a behavioral cross-check flag, and a hypothesis/ideas Google Sheet — then publishes the analysis to Google Doc and posts a 3-bullet Slack top-line. TRIGGER when user says "analyze this transcript", "new session", "run analysis on P[n]", "code this transcript", or pastes a transcript with participant info. Requires a .context/ folder with a study framework file (hypotheses, themes, tracker schema). Skip for focus groups (multiple concurrent voices), survey responses, or usability task completion metrics.
---

# Transcript analysis

Runs a structured per-session analysis on a moderated research transcript. The goal is decision-grade output from a single session — no separate synthesis pass needed — and a tracker row that lets cross-participant patterns emerge as sessions accumulate.

---

## What you need from the user

Before running analysis, confirm:

1. **The study framework file** — hypotheses, themes, tracker schema. Usually at `.context/[study-name]-analysis-prompt.md` or `.context/attachments/[file].txt`. If it doesn't exist, ask the user to walk you through their research questions and hypotheses — then draft a framework file and save it to `.context/` for reuse.

2. **Participant info** — P_ID, name, role, company size, behavioral tier (if available), prototype modes reached. Should be filled into a session template if one exists.

3. **The transcript** — pasted directly or as a `.txt`/`.vtt` file. If a VTT file, strip speaker labels and timestamps before analysis; they add noise.

4. **The live tracker link** — Google Sheets URL. Read it with your spreadsheet MCP tool (e.g., `GoogleSheetsTools_readSheet`) before generating the tracker row to ensure column alignment.

---

## The four deliverables

### 1. Full analysis doc

Structure follows the study framework. Every section must exist in every session — if the transcript didn't generate signal, say so explicitly rather than omitting the section.

**Standard sections for concept testing studies:**

1. **Session summary** (3–5 sentences): who this participant is, their primary context (role, relevant screener attributes, behavioral tier if defined), and the one or two most important things from the session. No hypothesis scoring in the summary — just who they are and what stood out.

2. **Thematic sections** (one per theme in the framework): what the transcript reveals about each area. For each:
   - Surface what the participant *said* and what their account *reveals* — explicit statements plus implicit signals
   - Quote directly where possible; if paraphrasing, say so
   - Flag hedges, hesitations, "yes, but" moments, self-contradictions, conditions, workarounds, and prior attempts that failed

3. **Internal tensions**: contradictions or unresolved tensions *within this participant's own account*. Name the tension directly (e.g., "enthusiasm for recording vs. social anxiety about consent") and include the quotes that reveal both sides. These are often more informative than clean answers.

4. **Hypothesis assessment**: score each hypothesis against this transcript:
   - `S` — Supported: clear evidence, named unprompted or confirmed directly
   - `C` — Challenged: evidence goes against it
   - `M` — Mixed/nuanced: some support, some tension; describe the tension
   - `I` — Insufficient data: transcript didn't generate signal on this hypothesis
   
   Append parenthetical if there's a divergence worth noting (e.g., `S (account-first CRM model)`).

5. **Surprises and out-of-framework signals**: findings that don't fit neatly into the hypothesis structure — often the most useful signals. Flag these explicitly.

6. **Ambiguity flags / follow-up probes**: specific questions this transcript left open, with the probe you'd want to run in the next session.

7. **Behavioral data cross-check** (if concurrent event data exists): one or two self-report claims from the transcript that most need verification against behavioral data, with the suggested event name or query to check. If behavioral data has already been checked, note what was confirmed or complicated.

**Save the analysis to** `.context/P[N]_[Name]_analysis.md`.

---

### 2. Tracker row

Tab-separated values for all columns in the study tracker. Read the live sheet first to confirm column order — don't guess.

Generate the row immediately after the analysis. The user pastes it into the next empty row in the sheet. If any column is ambiguous from the transcript, flag it explicitly rather than guessing silently.

---

### 3. Running signal updates

For any hypothesis where this session shifts the running pattern, propose updated replacement text. Only hypotheses that changed — not all of them every session.

Format:
```
H[n] — [old running signal]
→ Updated: [new running signal incorporating this session]
Reason: [what this participant added]
```

Also flag:
- New out-of-framework signals worth adding to the tracker
- Recurrence of existing signals (even if the keyword COUNTIF wouldn't catch it — name it explicitly)

---

### 4. Behavioral flag

One self-report claim from this session that most needs event data verification, with:
- The claim as stated
- The Snowflake event name or query to check (if known)
- What confirmation vs. contradiction would mean for the analysis

If behavioral data was already cross-checked for this participant before the session, note what it confirmed or complicated. Don't re-run queries already done.

---

### 5. Hypothesis & ideas tracker (Google Sheet)

A persistent cross-session view that makes patterns visible without a separate synthesis pass. Two tabs: **Hypothesis Scores** and **Emerging Ideas**.

#### Architecture

`GoogleSheetsTools_writeSheet` always creates a new sheet — it cannot append to an existing one. So `.context/` is the source of truth and the sheet is a full rewrite each session.

Two local files in `.context/`:
- **`hypothesis-scores.md`** — accumulates one row per session (tab-separated), header on line 1
- **`emerging-ideas.md`** — accumulates one row per unique signal, updated in place each session

Each session: update the local files first, then write a new Google Sheet from the full accumulated data, then save the new URL to `.context/hypothesis-tracker-url.md`. Old sheet URL is replaced — the new one is always current.

#### First session only

No local files exist yet. Before writing anything:

1. Read the framework file to extract all hypothesis labels (H1–Hn) and one-line descriptions.
2. Create `hypothesis-scores.md` with header row: `Session | Participant | Role | Company Size | Behavioral Tier | H1 Score | H1 Notes | H2 Score | H2 Notes | ...` (one Score+Notes pair per hypothesis).
3. Create `emerging-ideas.md` with header row: `Signal Label | Description | First Seen | Sessions Seen | Participants`.

Then proceed to "What to write each session" below.

#### What to write each session

**hypothesis-scores.md — append one row:**
- `Session`: P[N]
- `Participant`: [Name]
- `Role`, `Company Size`, `Behavioral Tier`: from participant profile
- `H[n] Score`: S / C / M / I
- `H[n] Notes`: 1–2 sentence synthesis — what the transcript showed. Not a quote.

**emerging-ideas.md — update in place:**
- For each out-of-framework signal from Deliverable 1 Section 5:
  - If the signal label already exists: increment `Sessions Seen`, append `[Name]` to the `Participants` cell.
  - If it's new: add a row with `First Seen = P[N]`, `Sessions Seen = 1`, `Participants = [Name]`.
- Don't add signals already coded into a named hypothesis.

**Then write the Google Sheet:**
1. Call your spreadsheet MCP tool (e.g., `GoogleSheetsTools_writeSheet`) with both tabs — full content of both local files (all sessions to date, not just this one).
2. Save the returned URL to `.context/hypothesis-tracker-url.md` (overwrite — old URL is stale).

Return the sheet URL alongside the Google Doc link at the end of the session output.

---

## Publication pipeline

After all five deliverables are generated:

### Google Doc

Push the full analysis to a Google Doc via your Google Docs MCP tool (e.g., `GoogleDocsTools_writeDoc`) if available, or export to your team's preferred doc format. Share as appropriate for your team. Return the shareable link immediately — this is the stakeholder artifact.

Name format: `[Study Name] — P[N] [Name] Analysis | [Date]`

### Slack top-line

3 bullets + doc link. No more. Format:

```
**P[N] [Name]** | [Role] | [Location]
• [Bullet 1 — a finding stated sharply enough to be interesting, not fully explained]
• [Bullet 2 — same bar]
• [Bullet 3 — same bar]

[Google Doc link] · [Hypothesis tracker link]
```

Each bullet is a hook — it should leave something unsaid that requires the doc to answer. The "so what" or design implication lives in the doc, not Slack. If a Slack post fully satisfies the reader, they weren't going to open the doc anyway.

No hypothesis summary in Slack. No prototype-by-prototype breakdown. No list of out-of-framework signals. Just participant line → 3 bullets → doc link.

---

## Built-in style guardrails

Apply these to every analysis, every session. They're not optional.

**1. Hedge behavioral frequency claims from self-report.**
Don't state behavioral habits as settled facts when concurrent event data could verify them.
- Wrong: "She logs every call immediately after hanging up."
- Right: "She describes logging calls immediately after hanging up."

Reserve declarative statements for behaviors directly observed in the session. Self-report supports what a participant *says they do*, not verified frequency or regularity.

**2. Omit session logistics commentary.**
Don't include meta-commentary about session structure, participant order, or study mechanics.

Examples to omit:
- "the first participant to complete the full task flow"
- "unlike previous sessions, this participant had interactive prototype access"
- "this was the only remote session"

Session logistics belong in a study log, not in analysis. If prototype access mode is analytically meaningful (it limits what behaviors were observable), note it as a methodological constraint in the relevant section — not as a session highlight.

**3. Don't announce divergence dramatically.**
When a participant diverges from a hypothesis or prior participant's pattern — state what they did. Don't frame the divergence as notable.
- Wrong: "She is a clear exception to the pre-study assumption about X."
- Right: [in the hypothesis section] Score it M or C and describe what they did.

The divergence is the finding. It goes where findings go.

**4. Anchor inferences explicitly.**
If you're drawing an inference from thin evidence, say so: "one data point," "ambiguous wording," "may indicate." Don't present inferences at the same confidence level as direct quotes.

---

## How this compounds across sessions

The skill is most valuable when it runs the same framework on every session. The tracker accumulates. Cross-participant patterns become visible without a dedicated synthesis pass.

What to watch for as sessions accumulate:
- Hypothesis score patterns across the S/C/M/I columns
- Recurring out-of-framework signals (the same surprising thing named by multiple participants)
- Divergence in thematic codes that reveals segmentation (e.g., four sessions, four distinct CRM mental models)
- Self-report vs. behavioral tier divergence rates
- Internal tension patterns that recur across participants

When a pattern emerges at N≥3, it's directional. At N≥5, it's defensible for a readout. Don't wait for full study completion to start reading the tracker — the patterns compound as you go.

---

## Setting up the framework file (for a new study)

If no framework file exists yet, help the researcher create one. Ask for:

1. **Study name and one-sentence description** of what the team is trying to learn
2. **What decisions the findings need to support** — be specific. "Which voice use case to prioritize first" is useful. "General learnings about users" is not.
3. **Hypotheses** — what the team currently believes to be true. 5–8 is usually right. More than 10 creates noise; fewer than 4 misses coverage.
4. **Themes** — how the research is organized. Common for concept testing: workflow fit, interaction pattern, trust, social barriers, mental model of the feature, prototype-specific reactions, adoption signal.
5. **Tracker columns** — participant profile + session coverage + hypothesis codes + thematic signals + adoption intent. Offer a template if they don't have one.

Save the resulting framework to `.context/[study-name]-analysis-framework.md` so every subsequent session uses the same structure.

---

## Skip for

- **Focus groups**: multiple concurrent voices make per-person coding unreliable. Synthesize themes instead.
- **Survey open-ends**: use thematic coding at the question level, not per-respondent.
- **Usability task completion metrics**: binary pass/fail data doesn't need this framework.
- **First-eye read on a transcript the researcher hasn't read**: don't run analysis before the researcher has a first read — the skill augments judgment, it doesn't replace it.

---

## Example trigger phrases

- "New session. [participant info]. Transcript: [paste]"
- "Run analysis on P4's transcript"
- "Analyze this — [transcript pasted]"
- "Code the Fionn transcript"
- "Session 5 done. Here's the transcript."
- "Same framework as before. [transcript attached]"
