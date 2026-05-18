---
name: concept-test-guide
description: Generate a moderator guide for a concept test or prototype validation study. Reads a live research brief (Google Doc), extracts hypotheses, loads prior session analyses if the study is already in flight, and produces a calibrated discussion guide with prototype tasks, hypothesis tracking table, pre-session checklist, and probes tuned to what's been learned so far. TRIGGER on "write a discussion guide for [study]", "generate a guide for [wave/round]", "turn this brief into a guide", "script for the study", "I need a moderator guide", "moderator guide for my next sessions", "write a guide for [concept/prototype]", or "session script for [study name]". Also trigger when the user shares a Google Doc research brief and asks for a script or guide. SKIP when the task is writing a recruitment screener (use `screener-writing`); reviewing or testing a live SurveyMonkey screener URL (use `screener-test`); or writing a generic discussion guide with no brief — `screener-writing` handles that case.
---

# Concept Test Moderator Guide Generator

Generates a moderated concept testing discussion guide calibrated to a specific study — its hypotheses, its prototypes, and what's been learned from prior sessions if the study is already running.

This is **not** the same as `screener-writing`'s generic discussion guide mode. That mode builds structure from scratch given a brief summary. This skill reads the actual live artifacts — brief, participant roster, prior session analyses — and produces a guide that reflects accumulated knowledge. The difference shows up in the moderator notes: a calibrated guide tells you "4 of 7 participants missed the primary affordance entirely" rather than "ask about discoverability."

---

## Step 0: Gather inputs before writing anything

### 1. Read the research brief

If the user shares a Google Doc link, extract the file ID and call your Google Docs MCP tool (e.g., `GoogleDocsTools_readDoc`) if available. The doc is too large for a single read — it will be truncated. Extract these sections specifically:

- **Research questions** — the open questions the study is answering
- **Hypotheses** — labeled H1, H2, etc. if present; otherwise extract the belief statements
- **Target users** — who's being recruited and any sampling notes (who NOT to over-index on)
- **Prototypes / stimuli** — what's being shown, links if present
- **Session structure recommendation** — often in a "Working Notes" or "Notes for Testing" section
- **Expected outcome** — what product decisions the study should inform

If the Google Doc is truncated, the full content is saved to a local file — read it directly. The file ID of the saved output is in the tool result.

If no Google Doc is provided, ask the user for: the study name, research questions, hypotheses (even informal ones), prototype links or screenshots, and session length.

### 2. Read prototype screenshots

If the user attaches screenshots of prototypes, read them with the `Read` tool. Note:
- What the prototype is showing (screen, state, interaction)
- What interaction affordances are visible
- What the scenario/persona framing appears to be (names in the UI, context shown)
- Which prototype is A vs. B if there are multiple

### 3. Check for prior session analyses

Ask the user for the study assets folder path, or look for it in context. Common locations are study-specific folders the researcher has set up outside the active workspace.

Read the MEMORY.md index at `~/.claude/projects/<encoded-path>/memory/MEMORY.md` to find:
- `project_participant_roster.md` — names, roles, file paths, session dates
- `project_cross_participant_findings.md` — hypothesis state, cross-session patterns
- Any other project memory files for this study

If prior session analysis files exist, read them (or a representative sample — most recent 2–3 if there are many). Extract:
- **Hypothesis state per file** (Supported / Mixed / Challenged / Insufficient)
- **Named patterns** that appeared in multiple sessions
- **Probes that surfaced useful signal** vs. ones that led nowhere
- **Surprises or out-of-framework signals** worth continuing to probe
- **Specific quotes** that reveal mental model language participants are using

If this is a first session (no prior analyses), skip this step and note "first session — no prior calibration data."

---

## Step 1: Extract and structure the hypothesis set

From the brief, build a hypothesis table. This becomes the backbone of the moderator notes section.

For each hypothesis:
- **Label** (H1, H2, etc.)
- **Belief** (short version — what the team thinks is true)
- **Test signal** (what observable behavior or statement would confirm / challenge it)
- **Where in the guide** it gets tested (which part, which task)
- **Current state** (if prior sessions exist): S / M / C / I + brief note from the data

If no explicit hypotheses exist in the brief, derive them from the research questions and expected outcomes. Label them H1, H2, etc. and note they were derived.

---

## Step 2: Build the guide

Use this structure. Adjust timing based on session length (default 60 min). Mark optional sections `[SKIP IF TIME]`.

### Pre-session checklist

Include:
- Prototype links (both, confirmed working)
- Behavioral profile check: where to find it (screener sheet tab, behavioral data profile, memory file)
- Feature adoption segment for this participant (if defined in study framework)
- Role type flag — note any screener-flagged qualifications or caveats
- Behavioral context signals from screener (usage frequency, context of use, etc.)
- Any hypothesis that this participant is especially relevant for
- Any flag from the participant roster memory

### Session intro (2–5 min)

Template:
> "Thanks for making time. I'm [moderator], I work on the research team at [your company]. Today we're looking at some early concepts for [surface/area — behavior frame, not feature name]. Nothing here is final — we're trying to understand how these ideas fit into your actual day before we commit to building them.
>
> Think out loud as you go — your real reactions are more useful than what you think I want to hear. No wrong answers. And I'm the one being tested here, not you.
>
> We record sessions — the recording stays with our research team. Is that okay?"

### Part 1: Baseline (10–15 min)

Two subsections:

**1a. Work context and habits**
- Open question about their day and role (no feature framing yet)
- Probe context, where they do work, what happens after a key workflow moment
- Probe for any relevant capture or logging behavior — let them surface it

**1b. Feature/behavior use today**
- Surface the behavior the study is about without naming the concept
- Let them bring it up; ask directly only if they don't
- If they describe using the feature: what for, are they still using it
- If they haven't tried it: any sense of why not (don't reveal the feature exists — note discoverability gap if they can't name it)

**Observer note:** Note whether they name the specific product feature, a native OS equivalent, or a competitor tool. This distinction matters for mental model mapping.

### Part 2+: Prototype sections (one per prototype)

For each prototype:

**Setup scenario** (read aloud before showing anything):
A first-person scenario framed around the participant's actual workflow context. Use names from the prototype if possible (or their own clients). Don't name the feature — describe the situation it fits into.

**Explore**
- Share the screen / link
- "Take a look — tell me what you're seeing."
- Silent observation period (at least 60 seconds before prompting)
- Note: do they find the primary affordance on their own?

**Tasks** (one at a time)
- Framed as realistic scenarios, not directed questions
- No coaching while they interact — think-aloud prompt only if they go quiet > 30 seconds
- After each task: "What were you thinking there?" / "What did you expect to happen?"

**Probe set** (post-task)
Include:
- Comprehension check: did the output / result match what they expected?
- Trust probe: is there anything they wouldn't trust or rely on?
- Effort probe: does the time cost change whether they'd use it?
- Social/contextual probe: when would this feel appropriate vs. awkward?
- CRM mental model probe: where do they expect this content to end up? (ask *before* the prototype reveals it)
- Adoption probe: if this were available tomorrow, would they use it — in what moment?

**Debrief per prototype**
- What would have to be true for them to rely on it?
- Anything that would make them *not* use it, even if it worked perfectly?

### Final section: Prioritization (5–10 min)

- "If one thing we showed you were available tomorrow — which would you start with? Why?"
  → Don't offer options. Listen for how they frame the choice.
- "What would you need to see from it in the first week to keep using it?"
- "Does any of this feel like it would actually change how you work — or is it more of a nice-to-have?"
- "Is there a moment from your actual week where any of this would have been genuinely useful — not hypothetically, a specific moment?"

Wrap: "Anything we didn't cover that you think matters?" / Thank and next steps.

---

## Step 3: Moderator reference section

### Hypothesis tracking table

| Hypothesis | Short belief | Watch for | Signal type | Prior sessions: state |
|---|---|---|---|---|
| H1 | ... | ... | Spontaneous vs. prompted | S/M/C/I + note |
| ... | | | | |

### Patterns from prior sessions

If prior session data exists:
- List named behavioral patterns that appeared in 2+ sessions (with participant count)
- For each: what to watch for, what probe to use, what NOT to say that would lead the participant
- Surprises or out-of-framework signals worth continuing to probe
- Specific language participants have used (their terms, not the team's) that are worth tracking

Format each as:
```
**[Pattern name]** (first seen P___, recurred in P___, P___)
What it looks like: [observable behavior or quote]
Probe to use: "[specific question]"
Don't say: [coaching phrase to avoid]
```

If no prior sessions: "First session — calibrate future guide versions after analysis."

---

## Output

Ask the user for the study assets folder path before writing. If it's already in context (memory file, prior message), use it.

Save the guide as `discussion-guide.md` in the root of the study assets folder (not in a subfolder). After saving, note the path.

Do not also save a copy in the workspace `.context/` folder — the study assets folder is the canonical location.

---

## Core conventions

**Open before you probe.** Never embed the specific angle in the opening question. The open surfaces the participant's frame; the probe sharpens it. Order matters.

- Bad: "Tell me about a time you were too busy to type a note."
- Good: "Tell me about the last time you needed to capture something during your workday." → *probe: what were you doing at the time?*

**Behavioral baseline before prototype.** Establish what they actually do now before showing any stimulus. Minimum 10 minutes. Prevents anchoring.

**Task framing, not directed questions.** "Show me what you'd do if you had just finished a meeting" — not "would you use this?"

**Check assumed behaviors before assuming them.** If the brief assumes a particular behavior or context: ask about it before any feature-specific questions. Don't assume the behavior exists.

**Probe the hesitations.** "Yeah, I guess" and "maybe" are the most interesting responses. Always probe: "What would make you more confident about that?" / "What would need to be different?"

**Let silence work.** 30 seconds of the participant thinking is data. Don't fill it. Use a think-aloud prompt ("what's going through your mind?") only if they go silent for >30 seconds.

**Watch for proxying.** "Not me, but my colleagues would definitely use this" — probe whether the endorsement is genuine proxy awareness (they really know the use case isn't theirs) or face-saving (they want to engage but not commit). Prior sessions show the distinction: if their behavioral data confirms low personal use, the proxy claim is likely genuine.

---

## Limitations

**Brief-driven calibration.** If the brief has weak hypotheses or vague research questions, the guide's probe logic will be thin. Push back if needed.

**Prior sessions are a prior, not a constraint.** Patterns from P1–P7 should inform probes, not close them. A new participant may invalidate a prior finding — the guide should leave space for that.

**Prototype fidelity affects task structure.** If the prototype is partial or click-through only, adjust tasks to match what's actually testable. Don't write tasks that require behavior the prototype doesn't support.

**This skill generates structure and probes — the session is still the moderator's judgment.** Don't hand the guide to a participant or read it verbatim. It's a scaffold.

---

## Relationship to other skills

- Use `screener-writing` for building the recruitment screener that precedes this study, or for a generic discussion guide without a live brief.
- Use `transcript-analysis` after sessions to generate per-participant analyses that feed back into the next version of this guide.
- Use `interview-observer-brief` to generate stakeholder observer invites for specific participants in the study.
