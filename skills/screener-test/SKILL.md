---
name: screener-test
description: Use when a UX researcher wants to test a SurveyMonkey screener (or similar self-serve survey) for qualification logic and broken mechanics before sending it to participants. Triggers when the user shares a `surveymonkey.com/r/` link with a request for review, or says "test my screener", "review my survey", "anything broken in my survey", "is my screener qualifying right", "test this survey on survey monkey", "QA my survey", "screener review", "walk through my survey", "is my survey going to qualify the right people", or "what would happen if I took this". Walks the public collector URL with a browser automation tool (e.g., Playwright CLI), captures each page, applies two lenses (qualification logic gaps + broken mechanics like radios-masquerading-as-checkboxes or unreachable persona buckets), and produces a structured report — without submitting and polluting response data. Skip for writing screener questions from scratch (content task, not testing); analyzing already-collected response data; or when the user shares a SurveyMonkey edit/create URL (`surveymonkey.com/create/...`) which requires login and can't be opened by an outside agent.
---

# Screener test (SurveyMonkey)

Walks through a screener as a test respondent and reports two things: (1) does the qualification logic actually screen for the cohort the brief describes, and (2) is anything mechanically broken. Closes the browser before final submission so the test doesn't pollute response data.

## Inputs to gather from the user

1. **The public collector URL** — `surveymonkey.com/r/XXXXXX`. **Not** the create/edit URL (`surveymonkey.com/create/...`), which requires login and can't be opened by the agent. If the user shares the wrong URL, ask for the public take URL — usually under "Collect Responses" → "Web Link" in the SurveyMonkey UI.
2. **The research brief** — what audience the screener is supposed to qualify, with priority criteria. Without this, "qualification logic" can't be evaluated; only mechanical bugs can.
3. **Optional: the cohort source.** If a behavioral data cohort or recruiting list is feeding the screener, get the description (or a sample) so population-level checks are possible — e.g., does the country / industry / role list in the screener cover the actual cohort distribution. Cross-reference with `uxr-cohort-pull` if you have Snowflake access.

## Workflow

1. Open the URL with your browser automation tool (e.g., `playwright open <url>` or `bpx browse -s=<session> open <url>` on HubSpot). Use a session name so subsequent commands attach to the same browser.
2. Take a snapshot (e.g., `bpx browse -s=<session> snapshot`) — captures the page's accessibility tree with element refs used for clicking. Look for the question headings, control types, options, and required (`*`) markers.
3. **Verify input types via JS.** ARIA roles in the snapshot can lie — questions that say "select all that apply" sometimes render as `type="radio"` with a shared `name` (single-select). Confirm with a browser eval command:
   ```js
   () => Array.from(document.querySelectorAll('input[type=radio], input[type=checkbox]'))
     .map(i => ({ type: i.type, name: i.name, label: i.parentElement?.textContent?.trim().slice(0,40) }))
   ```
   For multi-select questions, options should share `name` and have `type="checkbox"`. `type="radio"` with shared `name` is the bug.
4. Fill each page with neutral test answers consistent with the target persona — not "test test test." Skip logic and disqualification rules need plausible-shape inputs to actually exercise. Click `Next` between pages.
5. **Never click `Finish` / `Submit` / `Done`.** Close the browser at the contact-info / final page without submitting.

## Two lenses for the report

### Lens 1 — Qualification logic

Map each screening question to a criterion in the research brief. Flag any criterion that has no question. Then check:

- **Heaviest persona has somewhere to land.** If the brief targets road-warrior reps, but the time-on-the-move question caps at "8–15 hours per week," the persona has nowhere honest to click and you'll under-recruit them.
- **Role granularity matches what the brief asks for.** "Sales" lumping ICs with managers is fine for marketing studies but wrong for "rep" research. If the brief specifies a level (AE, BDR, manager), a single "Sales" radio fails the criterion.
- **Industry / country / segment lists cover the cohort.** If you have a behavioral data cohort to cross-reference, check whether the screener's country/segment lists capture the actual population. If not, flag specific values to add.
- **Screen-out paths exist where they should.** If a respondent picks "I never use [product]" or "I'm not a [role]," should they advance or be disqualified? Flag missing skip logic.
- **Unaware-of-feature handling.** If the brief includes "skeptics" or "non-adopters," there should be a question that lets a non-adopter self-identify without dropping out. Otherwise non-adopters churn at the qualifying question and you only get enthusiasts.

### Lens 2 — Broken mechanics

- **Radios masquerading as multi-select.** Question text says "select all that apply" but inputs are `type="radio"` with shared `name`. Verify with the JS sniff in step 3 of the workflow.
- **Required questions where the option set doesn't cover the population.** People pick "Other" en masse, costing you stratification.
- **Range / Likert ceilings or floors that miss the target persona.** Top bucket should comfortably hold the heaviest user; bottom bucket should match "no, I don't do this at all."
- **Broken or missing skip logic.** Dead ends, infinite loops, contradictory branching. If you're routed back to a previous page after submitting valid answers, that's the bug — except for the "survey was modified" dialog (see SurveyMonkey gotchas below).
- **Required fields hidden by skip logic.** A respondent gets stuck unable to advance because a required question was skipped from a logic branch.
- **Mobile rendering.** If the cohort is mobile-heavy, resize the browser to ~390×844 and snapshot to check mobile usability — long radio lists, off-screen Next buttons, etc.

## SurveyMonkey-specific gotchas

- **"This survey was modified by its creator" dialog.** If the survey owner is editing the survey while the test is in flight, SurveyMonkey injects a blocking modal that wipes current-page answers and bumps you back. Detect with `document.getElementById('OK-btn')`. Tell the user to stop editing during testing — and warn them that real respondents will hit this same dialog if they ship while still tweaking.
- **No "this option must be selected" validator on multi-select.** SurveyMonkey only supports "required" (any answer counts) and min/max selection counts. The workaround for "must include X" is **Question Logic** → `If [option] is NOT selected → Disqualify Respondent` (or Skip to End). Recommend this rule on critical screening questions (e.g., the role question must include "Sales").
- **"Disqualify respondent" mode.** Has variants — default end message vs. custom thank-you page. Worth confirming the user picked the variant that matches their tone for participants who don't qualify.
- **Disqualify rule shape on checkboxes.** The simplest rule shape is `does not contain [option] → disqualify`, rather than enumerating every other combination.
- **Partial-response collection.** SurveyMonkey can record partial responses depending on collector settings. Closing the browser before Finish will *typically* not record a response, but if the user has "Save partial responses" enabled they may see the test partial in their data. Mention this and tell them how to identify and exclude it.

## Report format

```
## What's broken
1. [Question N] — [specific issue with quoted text]. Fix: [specific instruction].
2. ...

## Qualification logic — does it screen for the right people
What's working: [bullet list of brief criteria that map to questions]
Gaps:
1. [Brief criterion] — [no question / wrong granularity / missing options]
2. ...

## Priority order if shipping today
1. [Most important fix — usually data-quality bugs that affect qualification]
2. ...

## Optional: SurveyMonkey logic suggestions
- Add Q5 disqualify rule for [criterion]
- ...
```

## Privacy / data-pollution rules

- Walk through with **plausible** test answers (consistent with a target persona), not garbage. Skip logic and disqualification rules need real-shape inputs to exercise.
- **Never submit.** Closing the browser before clicking Finish means SurveyMonkey will not record a full response.
- If the screener requires email/contact info on a final page, do not fill it in — close instead.
- If the user has "Save partial responses" enabled in their collector settings, mention it and tell them how to exclude the test partial from analysis.

## Limitations

- **Edit/create URLs require login.** The agent cannot open edit-mode URLs. Always ask for the public collector URL (usually under "Collect Responses" → "Web Link").
- **Logic editor is invisible.** The agent doesn't see SurveyMonkey's logic rules directly. Logic-related diagnoses are based on observed behavior (e.g., "I clicked X and was sent to Y"), not on inspecting the rules themselves.
- **SurveyMonkey-specific.** This skill is tuned for SurveyMonkey's DOM patterns and quirks. The same workflow extends to Qualtrics, Google Forms, Typeform, etc. — but the bug patterns and gotchas differ. Adapt the platform-specific advice accordingly.
- **Population-level checks are optional.** If no Snowflake cohort source is provided, lens 1 still works but country/industry coverage critique becomes "based on the brief alone" rather than "vs. the actual cohort distribution."
