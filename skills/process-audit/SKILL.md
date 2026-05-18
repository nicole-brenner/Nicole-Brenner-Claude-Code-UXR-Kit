---
name: process-audit
description: Audit how the user is working — both the underlying work and their collaboration pattern with Claude Code — and surface what they're missing, what would improve their outcomes, what's working, and what patterns are repeating. Reads the active workspace as input (open files, conversation, project docs, memory, CLAUDE.md) and audits against the user's own stated values rather than imposing a generic frame. Output is honest critique plus candidate "learnings" formatted to drop into the user's memory or a learnings file. Use when the user says "audit my process," "what am I missing," "review my workflow," "what would improve my outcomes," "what's working," "what should I stop doing," "identify patterns in my work," "help me learn and iterate," "add to my learnings," "how am I working with Claude," or "what should I be doing differently." Designed for non-dev users (researchers, designers, PMs, ops, analysts) who use Claude Code as a thinking partner. Skip for code review of a PR (use `review`), reviewing a single artifact's copy (use voice/copy skills), or auditing someone other than the requester.
---

# Process audit

Audits the user's working pattern using whatever the active workspace already contains. Two surfaces are in scope:

1. **The underlying work** — what they're producing, how they're framing problems, where they're drifting.
2. **The collaboration pattern with Claude Code** — what they're delegating, what they're checking, where they're outsourcing thinking they should own.

The skill is for non-developers using Claude Code as a thinking partner — researchers, designers, PMs, ops, analysts. It is not a code review.

## When to use this skill

Trigger when the user asks any variation of:

- "Audit my process / workflow."
- "What am I missing?"
- "What would improve my outcomes?"
- "What's working well?"
- "Identify patterns in my work."
- "What should I stop doing?"
- "How am I working with Claude / am I using this well?"
- "Help me learn and iterate."
- "Add this to my learnings."

The user is usually inside a workspace where they've been working on something real. **Don't ask them to describe their work** — read the workspace.

## Skip for

- **Code review of a PR** — use a dedicated code review skill if you have one.
- **Copy review of a single artifact** — use voice / content skills specific to your setup.
- **Auditing a teammate's work** — this skill is self-audit only. Auditing someone else without their input is bad practice and produces low-quality judgments.
- **Sprint retros for a team** — individual-scope only.
- **First-time setup advice** — if there's nothing in the workspace yet, there's nothing to audit. Suggest the user come back after they've worked for a session or two.

## Inputs (read the workspace, don't ask)

Pull from whatever's available. Don't interview the user.

1. **Active conversation** — what they've been working on this session, what they've delegated, what they've corrected.
2. **Open / recent files** — the artifacts they're producing.
3. **Project documents** — `README.md`, `status.md`, project-specific docs in the workspace root.
4. **Memory** — `~/.claude/projects/<encoded-path>/memory/MEMORY.md` and any feedback / project / user memory files in that folder. These are the user's stated values, corrected patterns, and growth edges.
5. **Global instructions** — `~/.claude/CLAUDE.md` for cross-project working patterns and self-described identity.
6. **Git context** — recent commits, branch state, what's uncommitted. Useful for "what they actually shipped" vs. "what they're describing."

If memory and CLAUDE.md are empty, the audit will be shallower — say so directly. Don't fabricate values the user hasn't stated.

## The audit move

The original prompt this skill encodes:

> *Audit my process and tell me what I am missing, what would improve my outcomes, and what is working well. Identify patterns in my work and insights that would either help me learn and iterate, or add to my growing repository of learnings.*

Keep those four lenses: **missing / improving / working / patterns**. Don't add more — the strength of this prompt is that it generates additional lenses through dialogue with the specific user, not because more are pre-baked.

What changes per user is **what to audit against**. Read their memory and CLAUDE.md first; their stated values, corrected patterns, and growth edges *are* the audit criteria. If a user has named "I keep outsourcing first-eye checks" as a corrected pattern, the audit looks for fresh instances of that. If they've named a strategic identity (e.g., "tool-builder," "exec storyteller"), the audit asks whether the current work expresses that identity or drifts from it.

## Universal guardrails (ship with the skill, apply to every run)

These generalize across non-dev users regardless of stated values. Apply in addition to user-specific criteria.

### 1. Sycophancy check

If the audit reads as flattering, redo it. The first pass often defaults to "you're doing great, here are minor refinements." That's the failure mode. Lead with weak spots, not strengths. Strengths come second, and only if they're specific enough to be useful (not "you communicate well" — *which* communication move, in *which* artifact, does what).

### 2. First-eye check

Look for places the user is letting Claude do thinking they should own. Examples:
- Accepting a Claude-generated taxonomy / framework / scoring rubric without testing it themselves first.
- Asking Claude to summarize input the user hasn't read in full.
- Letting Claude pick which finding to brief.
- Treating Claude's recommendation as a decision rather than a hypothesis.

When you spot one, name it. Don't soften.

### 3. Loop-closing

Look for stateful changes the user assumes are live but hasn't verified — a fix presumed to work, a memory presumed saved, a file presumed updated, a stakeholder presumed aligned. Flag any of these explicitly.

### 4. Decision receipts

Look for bare decisions in the work — "we decided X" without inputs / alternatives / who weighed in / what changed because of it. Decision receipts are the difference between a defensible choice and a vibes-based one. If the user repeatedly ships bare decisions, that's a pattern worth naming.

### 5. Solo-loop awareness (suggest, don't force)

For substantive choices (taxonomies, thresholds, frameworks, scoring schemes, bucket definitions), it's worth asking whether anyone besides the user has pressure-tested the choice. "Stakeholder enthusiasm" (the room loved the readout) is a packaging receipt, not a calibration receipt; calibration is when a stakeholder pushes back and the user either changes their position or defends it with new evidence.

This isn't always realistic — sometimes there's no peer for the work, or the timeline doesn't allow it. Don't flag it as a failure when there genuinely isn't a peer to ask. Surface it as something to consider, especially for substantive choices that will travel to many people.

### 6. Drift across copies of the same artifact

If the user has been iterating on something by tweaking copies rather than updating a single source of truth, flag where the copies have drifted apart. Common non-dev shapes:

- A research brief edited across multiple docs (Google Doc, Slack thread, deck appendix) with each version slightly different.
- A deck duplicated per audience (exec, peer, stakeholder) with substantive content tweaks made only in some forks.
- A persona / segment / definition used in three different artifacts with subtly different framings.
- A status update copy-pasted and tweaked per stakeholder, drifting from the underlying narrative.
- A screener or interview script forked per study without a maintained base template.

The cost is invisible until someone asks "which version is current" or two people quote different versions at the same meeting. Worth surfacing when it shows up — and naming the canonical version that should be the source of truth.

## Output structure

Produce a critique organized by lens, then candidate learnings.

```
## What's missing
- [Specific gap, with the artifact / decision / move it shows up in]
- ...

## What would improve outcomes
- [Concrete change, why it would matter, what it costs]
- ...

## What's working (specific, not generic)
- [Move that's working, named at the level of the artifact / decision / pattern]
- ...

## Patterns
- [Pattern observed across multiple artifacts or sessions, with where it shows up]
- ...

## Candidate learnings
- [name]: [one-line description]
  Why: [the reason this matters — failure mode it prevents or strength it preserves]
  How to apply: [when this kicks in, what move to make]
- ...
```

Candidate learnings come in two flavors:

- **Strength to preserve** — a working move worth naming so the user consciously carries it forward.
- **Weak spot to flag** — a corrected pattern that should become a rule. Name it directly, don't soften for politeness.

Candidate-learning format matches feedback-memory shape (`name`, `description`, `why`, `how to apply`) so it drops cleanly into existing memory systems.

## Saving learnings (configurable destination)

After producing the audit, ask the user where to save the candidate learnings. Don't assume — different users have different setups. Detect what's available in the workspace and offer those options:

1. **Memory file** — if `~/.claude/projects/<encoded-path>/memory/` exists, offer to write each learning as a separate `feedback_<name>.md` file and add an entry to `MEMORY.md`. This is the format Claude Code memory expects.
2. **Global CLAUDE.md** — if the learning is cross-cutting (applies beyond this project), offer to append to `~/.claude/CLAUDE.md` under a relevant section. Ask the user to confirm the section.
3. **Project learnings file** — if the workspace has a `learnings.md`, `LEARNINGS.md`, or similar, offer to append.
4. **Just propose, user pastes** — default fallback. Output the learnings in copy-pasteable format and let the user decide where they go.

Detect, then ask. Don't write without confirmation — saved memories shape future Claude behavior, so the user should explicitly opt in.

## What this skill is *not* for

- **Cheerleading.** "You're doing great" is not an audit.
- **Generic productivity advice.** "Try time-blocking" is not what the user is asking for.
- **Re-explaining work back to the user.** They know what they did. They want honest critique.
- **A polished retrospective deliverable.** This is a working tool for the user's own iteration, not a stakeholder artifact.

## Self-check before delivering

Before returning the audit, run this check:

- Is at least one item in "what's missing" or "what would improve outcomes" something the user probably won't immediately agree with? If everything is comfortable, the audit is too soft — go again.
- Are the strengths specific enough that someone else couldn't claim them? If the strength is generic ("good communication"), it's not useful — replace it with the specific move.
- Are the candidate learnings phrased as rules with a "why" — not as observations? Observations don't compound; rules do.
- Did you read the user's memory and CLAUDE.md, or did you skip and apply a generic frame? If you skipped, redo.
