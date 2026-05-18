---
name: screener-writing
description: Use when a UX researcher wants to draft, review, expand, or edit a recruitment screener OR a moderated interview discussion guide. Three trigger modes — (1) Screener from scratch: "draft a screener", "write a screener", "build me a screener", "screener for [study]", or sharing a research brief and asking for a screener. (2) Screener review/edit: pasting screener text or Google Doc link with "review this screener", "improve this draft", "make this less leading", "are these questions biased". (3) Discussion guide: "write a discussion guide", "draft an interview guide", "build a moderation script", "interview questions for [study]", "guide for [session]", "what should I ask in this session", or sharing a research brief and asking what to cover in the session. Produces neutral, hidden-qualifier content — open questions first, probes indented, no leading or concept-revealing phrasing — with appropriate structure for the format (screeners: company-standard gates + programming notes + quota table; guides: task-based prompts + observation scaffolds + moderator notes). Skip when (a) user shares a live SurveyMonkey collector URL — that's `screener-test`; (b) user wants to analyze already-collected screener responses — that's analysis, not authoring.
---

# Screener and discussion guide writing

Drafts and edits recruitment screeners. Output is a markdown screener doc that's ready to transcribe into SurveyMonkey, with per-question programming notes and a quota table for your recruiting team.

Screeners and discussion guides need a specific register: neutral, balanced, no embedded answers, single-barrel questions. The principles are the same for both; the output format differs.

---

## Discussion guide mode

Use when the researcher needs a moderation script for a session they're running — not a screener to qualify people, but a guide for what to ask and observe once the participant is in the room.

### Inputs to gather (guide mode)

1. **The research question** — what the team is trying to learn. Not "reactions to the prototype," but the underlying question (e.g., "does voice interaction fit into how this person already works?"). This drives topic order and probe depth.
2. **What the team currently believes** — hypotheses the guide should test. Even informal hunches count ("we think people use this in their car"). These become the underlying probe logic.
3. **The prototype or stimulus** — what the participant will interact with, and in what mode (full prototype, partial, demo, screenshots). Affects task structure.
4. **Session length and format** — determines how many topics to cover. A 45-min session gets 3 topics with real depth, not 7 topics rushed.
5. **Audience context** — any screening data or behavioral data already known about participants. Affects warm-up framing.

### Core conventions (guide mode)

**Open before you probe.** Never embed the specific angle in the question itself.
- Bad: "Tell me about a time you were too busy to type a note."
- Good: "Tell me about the last time you needed to capture something during your workday." → *probe: what were you doing at the time?*

The open question surfaces the participant's own frame. The probe sharpens it. Order matters.

**Warm-up before prototype.** Establish behavioral context before touching the stimulus — what they actually do now, not reactions to the thing you're testing. Minimum 10 minutes before showing anything. This prevents anchoring.

**Task-based prompts, not directed questions.** "Show me what you'd do if you had just finished a meeting and needed to log it" — not "would you use voice for this?"

**Check assumed behaviors first.** If the brief assumes people drive between meetings: "Tell me about a typical day in terms of moving around" before any driving-specific questions. Don't assume the behavior exists.

**Probe the hesitations.** If a participant says "yeah, I guess" or "maybe" — that's more interesting than the yes. Probe: "What would make you more confident about that?" / "What would need to be different?"

**Observer scaffolds.** Every task section includes: what to watch for (non-verbal cues, hesitation points, workarounds), what not to say (prompts that would coach the behavior), and an out-loud-thinking reminder.

### Standard discussion guide structure

**Welcome + logistics (2–3 min)**
- Session purpose (no concept reveal — use the behavior frame, not the feature name)
- Recording consent reminder
- Encourage thinking out loud
- "There are no wrong answers — we're testing the design, not you"

**Warm-up (8–10 min)**
- Role and context questions: what do they actually do day-to-day, what tools they're in, where they work, what makes their day variable
- One anchor question: "Walk me through yesterday / a typical workday"
- Behavioral establishment: the specific behaviors relevant to the study, from their own account

**Core topics (bulk of session)**
Each topic:
1. Open question (their frame, no concept embedded)
2. Indented probes (specific angles, if the open doesn't get there)
3. Observer note: *what to watch for, what success and failure look like as a behavior*

For concept testing: core topics come before prototype exposure. Their existing mental model matters more than their reaction to the design.

**Prototype / stimulus tasks (if applicable)**
- One task at a time, stated as a realistic scenario
- No directed questions while they interact — silent observation + think-aloud prompt if they go quiet
- Debrief each task before moving to the next: "What were you thinking there?" not "Did you like it?"

**Closing (5 min)**
- "Anything that surprised you?"
- "Anything missing that would matter in your real work?"
- Space for things they held back
- Next steps and thank-you

### Output (guide mode)

A markdown guide saved to `.context/<study-slug>-discussion-guide.md`. Structure:

```
## [Study Name] — Discussion Guide
**Session length:** [X] min  
**Prototype mode:** [Full / Partial / Demo-only / Screenshots / None]  

### Welcome + consent [2 min]
...

### Warm-up [8 min]
Q: [Open question]
  → Probe: [If they don't get there]
  → Probe: [Specific angle]
  🔍 Watch for: [Behavioral signal]

### [Topic 1] [X min]
...

### Prototype tasks [X min]
**Task 1:** "[Scenario-framed task]"
  → If stuck: [Minimum hint, not a direction]
  🔍 Watch for: [...]
  Debrief: "What were you thinking when [X]?"

### Closing [5 min]
...

### Moderator notes
- Don't say: [Coaching phrases to avoid]
- Flag for synthesis: [Specific signals worth capturing per participant]
```

---

## Inputs to gather from the user

1. **The research brief** (Google Doc link, paste, or summary). At minimum: target audience, sampling notes (which biases to avoid — e.g., "don't only recruit voice enthusiasts"), study type, session length, target N.
2. **Cohort source** if any — behavioral data cohort, recruiting list, partner panel. Affects which gates are still needed (e.g., if the cohort is already filtered to a specific user segment, you don't need a "do you use [feature]" gate, but you still want to confirm at the screener stage in case the cohort definition is loose).
3. **Logistics** that change copy: session date window, compensation amount, recording / screen-share consent requirements, accessibility expectations.
4. **In review mode**: the existing draft. If it's a Google Doc link, read it with your Google Docs MCP tool (e.g., `GoogleDocsTools_readDoc`) or fetch via `WebFetch` before reviewing.

If the brief is missing, ask. Don't draft a screener without one — you'll guess at qualifying criteria and get them wrong.

## Core conventions (apply to every screener)

### Hide qualifying answers

The biggest screener antipattern is telegraphing the right answer through option phrasing. A respondent reading "Yes, I use [your feature] **very often**" knows that's the desirable answer and clicks it whether or not it's true.

- **Bad:** "How often do you use [your feature]?" → "Yes, very often" / "No, never"
- **Good:** Behavior matrix with a neutral frequency scale (Daily / Weekly / Monthly / Tried it / Never) where the qualifying answer isn't visually distinct from the disqualifying ones.
- Same rule for "this is my normal day" — descriptive tails on scale options bias responses.

### Single-barrel questions

One concept per question. "How often do you drive between meetings and take notes on your phone?" is two questions. Split it.

### Balanced answer scales

If the scale has "very often," it must also have "never." If "agree," then "disagree." Don't lop off either end. "Prefer not to say" / "Not sure" / "Other" defaults on demographic and attitudinal questions.

### Don't reveal the concept until consent

The intro shouldn't name the specific concept being tested. "Mobile productivity for sales work" is fine; naming the specific feature telegraphs the study and biases self-selection toward people who like the idea on its face.

### Programming notes per question

Every gate question gets a programming note inline: `Programming note: Continue only if (a) is selected. Otherwise [TERMINATE].` This lets the researcher transcribe to SurveyMonkey without re-deriving the logic.

### Stratification quota table as a deliverable

A table at the end of the screener with target counts per bucket — not just "recruiting preference" notes scattered through the questions. Your recruiting team uses this directly for sourcing.

## Standard screener structure

Order matters. Hard gates first (cheap to terminate), behavioral and stratification questions in the middle, logistics + contact at the end.

### Part I — Intro & consent
- Brief description (audience + session length + thank-you, no concept reveal)
- Q1: Participant consent (link your company's research participation agreement, e.g., `[YOUR_CONSENT_URL]`). Decline → terminate.

### Part II — Core eligibility (hard gates, terminate fast)
- Employment status (full-time / part-time / retired / not working) → terminate non-FT unless brief says otherwise
- Country (set per brief — adjust to match your study's language and market scope; non-listed → terminate).
- B2B vs B2C (or whichever segmentation matters) → terminate off-segment
- Primary role (the canonical "are you the right person" question — list common adjacent roles so the qualifying role doesn't stand out)
- Tenure in role
- Company size

### Part III — Tools & product usage (hard gates, indirect)
- Product check: list [your product] among 4–5 competitors. Continue only if [your product] selected. Avoids telegraphing.
- Product access pattern: web vs. mobile app (or relevant channel). Gate on whichever the study needs.
- Frequency of use of the gating product/feature
- Device / platform if relevant (iOS vs. Android, desktop OS, etc.)

### Part IV — Behavioral context (qualifying + stratification)
- The actual workflow questions the study is about. E.g., for a hands-free study: how much time on the move, hands-busy frequency, meeting volume, current note-capture behavior.
- Behavioral signal questions that capture **what people actually do**, not just frequency claims. These double as synthesis input even from non-qualifiers.
- **Include at least one open-text anchor question in plain language.** E.g., "In your own words, describe what your workday looks like when you're away from your desk." Open-text can't be gamed the way closed options can — it surfaces the participant's primary use case before any checklist pattern-matching can mask it. Participants who clear all the gates but whose open-text reveals a fundamentally different use case are caught here, not in synthesis after you've already scheduled them.

### Part V — Attitudinal stratification (no disqualification)
- Frequency matrix across related behaviors (the "how often do you use [each tool]" matrix)
- Attitude question (open / skeptical / avoid)
- Barriers question (privacy / accuracy / trust / faster-to-type / haven't tried) — captures trust signal even from people who don't qualify; useful synthesis input.

### Part VI — Logistics & follow-up
- Session window availability (with concrete dates so people self-select honestly)
- Time zone (dropdown)
- Recording / screen-share / remote-control consent (explicit, separate from general UX agreement) → terminate if not comfortable
- Equipment requirements (webcam, mic, quiet space, work device with relevant app installed) → terminate if can't meet
- Accessibility needs (open text, optional)
- Recent-study cooldown ("participated in a [your company] research study in the last 60 days?") → flag, may DQ per quota policy

### Part VII — Contact details
- Full name, work email, job title, optional phone

### Stratification quotas (researcher reference, not shown)
A table with bucket → target count. Buckets typically include: heavy-user mix, attitudinal mix (enthusiast / light / skeptic), platform mix (iOS vs. Android), behavior mix (e.g., 5+ meetings/week).

### Programming summary (for internal use)
- Hard gates list (the AND of all terminate conditions)
- Stratification variables (which questions feed which buckets)
- Watch-for items (synthesis input from non-qualifiers, accessibility notes, cooldown flags)

### Open items for kickoff
- What's still TBD from the brief (compensation, exact dates, allow managers Y/N, backup-list routing). Goes at the bottom so it's not lost in the screener body.

## Anti-patterns to flag (and fix in review mode)

When reviewing a draft, flag these:

1. **Telegraphed qualifying answers.** "Yes, very often" / "this is my normal day" / "I love voice." Replace with neutral matrix or balanced scale.
2. **Concept revealed in intro.** Replace with the broader behavior frame.
3. **Double-barreled questions.** Split.
4. **Gates buried in the middle.** Move hard terminates to Part II / III so people don't waste time answering 15 questions before being DQ'd.
5. **Stratification preferences scattered as inline "recruiting preference" notes** with no consolidated table. Pull them into a table at the end.
6. **Missing standard tail-block items.** Most common omissions: accessibility, recent-study cooldown, explicit recording consent (separate from UX agreement), concrete date window for sessions.
7. **Missing barriers / non-qualifier value questions.** "Why don't you use [thing]?" captures synthesis input from people who DQ on usage frequency. Don't lose them.
8. **Range ceilings that miss heavy users.** If the brief says "field reps who drive 8+ hours a week," top scale option must be "more than 15 hours" (or similar), not "8+." Heaviest persona needs somewhere honest to land.
9. **Role granularity wrong.** "Sales" lumping ICs with managers when brief asks for reps specifically.
10. **Required questions where option set doesn't cover the population.** People pick "Other" en masse and you lose stratification.
11. **"Select all that apply" without a primary-activity qualifier.** A multi-select checklist tells you which behaviors someone has *ever* done, not which is primary. Follow every multi-select behavioral checklist with a forced single-select: "Which of these do you do most often?" Same options. This is the difference between a participant who logs calls daily and one who checked the box because they did it once — a distinction that determines whether they're actually living the use case you're studying.
12. **Feature-specific frequency before general behavior frequency.** Asking "how often do you use [feature X] in [product Y]" before establishing whether they use the underlying behavior at all lets external habits bleed into product-specific answers. Participants who use the behavior in other tools (e.g., Siri, OS dictation, a competitor) will report higher product-specific use than their actual usage warrants. Ask general behavior first ("how often do you use [behavior] in any tool?"), then product-specific ("and specifically in [product]?"). The contrast surfaces confusion. Apply this any time the feature being studied has close analogs in tools the participant already uses.

## Standard defaults to bake in (adapt for your company)

- **Legal:** Link to your company's research participation agreement URL in Q1 consent.
- **Country gate:** Set per study scope. Match to the language of the session and markets you're researching.
- **Product gate:** List your product among 4–5 named competitors so the qualifying answer isn't visually distinct.
- **Cooldown:** "Participated in a [your company] research study in the last 60 days?" — flag yes responses.
- **Recording consent block:** Explicit consent for video/audio recording, screen-share, and remote prototype control as separate sub-bullets. Decline → terminate.
- **Recruiting handoff:** Open items section at the bottom flagging what to confirm at kickoff (comp amount, exact session window, manager-perspective allowance, backup-list routing).

## Output

A markdown doc, saved to `.context/<study-slug>-screener.md` or your study folder (or returned in chat if the user wants to review first). Structure follows the seven parts above. Stratification quota table at the bottom. Programming summary + open items below that.

## Handoff to `screener-test`

Once the draft is reviewed, the researcher transcribes into SurveyMonkey, publishes a collector URL, and runs `screener-test` against the live URL. They're sequential but not auto-chained — there's a manual transcription step in between. Mention `screener-test` as the next step at the end of the draft delivery so the researcher knows the QA path.

## Limitations

- **Brief-driven.** If the brief is vague on sampling notes, hypotheses, or audience, the screener will be too. Push back and ask before drafting; don't paper over a thin brief with screener questions.
- **Company-baked.** Default gate structure is a starting point. Adapt the product gate, legal link, and country list to your company's setup and study scope.
- **SurveyMonkey-shaped.** Programming notes use SurveyMonkey vocabulary (`[TERMINATE]`, "select all that apply" with multi-select assumption). Translate if the platform is Qualtrics / Typeform / Google Forms.
- **Discussion guides are not session scripts.** The guide gives you structure and probes; what happens in the session is still your judgment. Don't hand the guide to a participant or treat any section as a script to read verbatim.
