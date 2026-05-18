---
name: interview-observer-brief
description: Generate a stakeholder observer invite for a moderated user interview. Looks up a participant by name or email in a recruiting tracker (Google Sheets or similar), combines screener data with behavioral profile data, and formats a ready-to-send invite with observer expectations, a notetaking link, and a participant brief. TRIGGER on "create internal meeting copy for a user interview with [name or email]", "generate observer invite for [name]", "stakeholder invite for [participant]", "write up [name] for the interview invite", or any phrasing that asks for a participant brief ahead of a moderated session. SKIP for discussion guide writing (that's a separate task), screener drafting (use `screener-writing`), or cohort pulls (use `uxr-cohort-pull`).
---

# Interview observer brief

Generates a stakeholder-ready observer invite for a moderated user interview. Output is copy-pasteable into a calendar invite or Slack message.

## Inputs to gather

1. **Participant identifier** — name or email. Required.
2. **Recruiting tracker** — Google Sheets URL or file ID containing participant data. If this is the first request in a session and no sheet has been established, ask. Once provided, reuse for the session.
3. **Notetaking doc link** — shared Google Doc for observer notes. Ask if not already established for the study.

If the researcher has used this skill in this session already, reuse the sheet and notetaking link from context — don't re-ask.

## How to look up the participant

Read the sheet fresh each time using your Google Sheets MCP tool (e.g., `GoogleSheetsTools_readSheet`, format: CSV). Extract the row matching the participant name or email (case-insensitive). Parse:

- **Identity columns:** Name, Email, Company, Location, Role(s)
- **Screener columns:** Mobile freq, Time on move, Voice in HS (or equivalent)
- **Notes column:** flags, data quality issues, researcher annotations (e.g., management-only, added for international representation, ⚑ data quality)
- **Behavioral profile column:** the pre-written summary of product behavior — use it as written; don't re-derive or hallucinate

Sheet column names may vary slightly by study. Match on intent, not exact header text.

## Observer invite format

---

**Research Interview Observer Invite — [Full Name]**

---

**A few things before we start:**
- Please **join on mute with camera off**
- You're welcome to **Slack me directly** with any questions during the session
- If there's time at the end, I'll open it up for the group

**Notetaking doc** — please make a copy and share it back with me:
[notetaking doc link]

---

**About Your Participant**

**[Full Name]** | [Company] | [Location]
**Role:** [Role(s)]

**Screener profile:**
- [Bullet per screener signal — mobile frequency, time on move, voice usage, etc.]
- [Any notes/flags from the Notes column — surface these, don't suppress]

**How they actually use [your product] (last 90 days):**
[Summarize the behavioral profile column. Lead with the most distinctive or surprising signal. Keep to 3–5 short paragraphs covering the dimensions most relevant to the study. If any signals are particularly relevant to the study topic, call them out explicitly.]

---

## Data quality handling

If the behavioral profile column is empty, notes say "churned," or the account has no recent activity — flag this prominently in the behavioral section rather than omitting it. Stakeholders need to know before the session, not after. Example language: "⚑ No reliable usage data available — [reason if known]. Screener responses may still be valuable."

If the participant isn't found in the sheet, say so and ask for clarification before generating placeholder content.

## Tone

The participant summary is for internal stakeholders (PMs, designers, engineers joining as observers). Write in plain prose — not bullet soup, not corporate hedging. Lead with what's distinctive about this person. A light editorial voice is fine; this isn't a formal report.

## Output

Return the formatted invite in the chat. Don't save to disk unless asked. The researcher will copy-paste it.

## Limitations

- **Sheet-dependent.** If the recruiting tracker hasn't been shared, ask before proceeding — don't guess at participant data.
- **Behavioral profile is pre-written.** The behavioral summary column is authored by whoever ran the cohort pull or behavioral analysis. Summarize it faithfully; don't reinterpret or add interpretations not present.
- **One participant at a time.** If asked to batch multiple invites, generate them sequentially and confirm format after the first before continuing.
