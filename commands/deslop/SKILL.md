---
name: deslop
description: >
  Remove AI-writing tells from text by fixing what they hide: puffery, vague attribution,
  smoothed-over specifics, negative parallelisms, rule-of-three padding, AI vocabulary
  (delve, pivotal, showcase, foster, seamless), em dashes, chatbot residue, and LinkedIn-slop
  structure. Voice-neutral: keeps the writer's register. Bundles a lint script plus a pattern
  catalog derived from Wikipedia's "Signs of AI writing" field guide. Use whenever the user
  says "deslop", "de-slop this", "remove the AI tells", "this sounds like ChatGPT/AI",
  "too AI-sounding", "clean up this AI draft", "does this read as AI?", "check for slop",
  or pastes an AI-assisted draft (post, email, doc, PRD, CV, cover letter) and wants it
  to read as written by a person. Also use before publishing any AI-drafted LinkedIn or
  blog post. For rewriting into Ostap's personal voice, use prose-deslop instead; for
  data-and-evidence rigor on final formal docs, use amazon-writing.
---

# Deslop

Strip the patterns that make text read as machine-written, by fixing the underlying writing problem each pattern signals.

## The core idea

AI tells are symptoms. Language models regress to the mean: they replace specific, unusual facts with generic, positive, important-sounding ones, then decorate the result with a recognizable set of words and constructions. Swapping "pivotal" for "important" fixes nothing. The sentence still asserts significance instead of showing it. Wikipedia's AI-cleanup editors warn about exactly this: treating the signs as the problem "could just make detection harder" while the real defects stay.

So work from the deepest layer up:

1. **Substance**: puffery, vague attribution, smoothed specifics, empty balance, advice without steps, invented facts.
2. **Structure and rhythm**: over-structuring, bullets where prose belongs, recap and mic-drop endings, slogan stacks, uniform sentence shape.
3. **Sentence patterns**: "not X but Y", reflexive triplets, "serves as" for "is", rhetorical Q-and-A, colon reveals.
4. **Words**: AI vocabulary, stock phrases, decorative metaphor.
5. **Surface**: em dashes, bold, title case, emoji, chatbot residue.

The full pattern catalog, with fixes, lives in `${CLAUDE_PLUGIN_ROOT}/commands/deslop/references/catalog.md`. Read it on every invocation; it is the reference this skill applies.

## Two rules that override everything

**Never invent specifics.** Deslopping pulls toward concreteness, and the cheap way to be concrete is to make up a number, a name, or a quote. That is worse than the slop it replaces. When a vague claim needs a fact the input doesn't contain, don't make one up. Use an inline placeholder (`[X%]`, `[link]`) only when the sentence can't stand without the fact, like a slip estimate or a link the reader has to click. Otherwise keep the claim as strong as the input had it and list the evidence you'd want under "Needs input". A rewrite full of brackets is a template, not a draft. When a claim can't be supported at all, cut it.

When a source document exists (CV, profile, brief, earlier facts in the conversation), check the input's claims against it. Inflated or wrong facts matter more than any stylistic tell, and a model polishing a draft will happily carry them forward.

**Don't overcorrect into a new uniform style.** Models told to drop em dashes now produce only commas and periods in sentences clamped to 8-20 words. That has become a tell of its own. The aim is clear, specific, varied writing, not text tuned to dodge a detector. Plain "is" and "has", the same noun repeated, an honest "probably", a parenthesis, a long sentence followed by a short one: all of these are human signals. Catalog section 8 lists them.

## Process

### 1. Take in the text and its context

The text arrives pasted, as a file path, or as something Claude just wrote. Infer the register and destination from context (LinkedIn post, email, PRD, CV bullet, Slack). Only ask if the destination changes the rewrite and you truly can't tell. A casual Slack reply and a public LinkedIn post need different handling for short paragraphs.

### 2. Run the linter

```bash
"${CLAUDE_PLUGIN_ROOT}/commands/deslop/slop-lint" path/to/file.md
```

For pasted text, write it to a temp file first (`mktemp /tmp/deslop.XXXXXX`) and lint that. The linter reports word, phrase, formatting, and residue hits with line numbers, "hot paragraphs" (3+ word-level hits, the point where coincidence becomes a pattern), and rhythm checks (repeated starters, triads, slogan stacks, uniform sentence length).

Treat the output as a checklist, not a verdict. It can't see the substance layer, which matters most, and it flags some legitimate uses (a literal "landscape", a real correction phrased as "not X but Y"). Use judgment on every hit.

### 3. Rewrite, deepest layer first

First decide how much there is to fix. A clean lint does not mean clean text: a model writing under good style rules (no em dashes, no filler words, casual register) avoids almost every word- and sentence-level tell, and what remains is at the paragraph and document level. Before deciding, run catalog section 9 (tells that survive style rules): paragraph-shape uniformity, a tidy closer on every paragraph, breadth without a single concrete story, hedge-both-ways endings, casualness inserted on a schedule. Proper nouns are not the same as specifics; a draft can name ten tools and still never show one moment.

If both the linter and section 9 come up nearly empty, the right output is a verdict plus a few targeted before/after edits, not a rewrite. Rewriting clean prose to show effort is overcorrection: it sands off the writer's voice and can introduce the uniformity this skill exists to remove. Grammar and non-native phrasing are not tells; mention them separately if they'd embarrass the writer, and point to prose-deslop's Polish mode for a full pass.

When there is real slop, go through the catalog layers in order. For each sentence, ask what it is actually claiming and whether the reader learns anything. Many sentences shrink a lot; some disappear. Slop-heavy text typically ends up 20-40% shorter; that's a consequence of cutting padding, never a target.

Preserve:
- Every fact, number, name, and technical detail from the input. Meaning comes first.
- The writer's register and deliberate stylistic choices: casual lowercase, fragments, regional spelling, a joke that works.
- Quoted material, code, and anything inside blockquotes.
- Structure that serves the reader: genuine steps, specs, and comparison tables stay structured.

House punctuation rule: no em dashes in output. Choose the replacement by what the sentence needs (comma, parentheses, colon, period, or a regular dash), not the same substitute every time.

### 4. Re-lint the rewrite

Run `slop-lint` on the result. Remaining hits should be ones you kept on purpose. Check the rhythm section in particular: a rewrite that triggers `R-uniform` has overcorrected.

### 5. Deliver

Output the rewritten text first, in a code block if it is destined for another tool (LinkedIn, email client) so the formatting survives copy-paste, otherwise as plain markdown. Then a short note:

```
Changes
- Cut 3 significance claims ("marks a pivotal moment...") that had no supporting fact
- Replaced "It's not just X, it's Y" opener with the direct claim
- Merged 6 one-line paragraphs into 2
- 41% shorter

Needs input
- [X%] in paragraph 2: the draft said "significantly faster" with no number
```

Keep the note to substantive changes, typically 3-6 bullets. Don't list every word swap. Omit "Needs input" if there is nothing to fill in.

For near-clean input, skip the full rewrite: lead with the verdict and why (what the draft does right), then the handful of before/after edits worth making.

## Audit-only mode

When the user asks to *check*, *review*, or *flag* ("is this sloppy?", "what gives this away as AI?") rather than fix, don't rewrite. Report findings grouped by layer (substance first), each with the quoted phrase, the pattern name, and a one-line fix. End with the 2-3 changes that would matter most.

When the text is someone else's and the question is "was this written by AI?": report the signals and how strong they are, and never assert authorship. People and detectors both perform near chance at this unless they know the specific patterns, and LLM-flavored phrasing is spreading into human writing. Useful framing: whatever its origin, here is what's weak about the writing.

## Social posts

For LinkedIn and similar public posts, also apply catalog section 7 (hook formulas, broetry, "thrilled to announce", engagement-bait closers, hashtag walls). These posts are where slop does the most reputational damage, because readers there have learned the patterns. Open with the specific event or claim, write short paragraphs rather than one line per sentence, and end on the last concrete point.

## How this relates to the other writing skills

- **prose-deslop** turns text into Ostap's personal voice (format files for Slack, email, PRD, vision doc). It uses this skill's catalog as its list of tells. If the user wants the result to "sound like me", hand off to prose-deslop after the deslop pass, or use prose-deslop directly.
- **amazon-writing** enforces rigor on final formal documents: data instead of adjectives, no weasel words, narrative structure, specific next steps. It is stricter than this skill on qualifiers ("very", "probably"): deslop keeps an honest qualifier, while amazon-writing bans them in finalized docs. When both apply, run amazon-writing for rigor first, then deslop for anything rigor didn't catch.

## Example

Before (AI-assisted product update):

```
In today's rapidly evolving landscape, our team has been working tirelessly to deliver
a seamless experience. The new sync engine serves as a testament to our commitment to
reliability — it's not just faster, it's fundamentally more robust. This marks a pivotal
moment for our platform, underscoring our dedication to customers, partners, and the
broader community.
```

After:

```
The new sync engine is live. Syncs that used to take [X] seconds now finish in [Y], and
[what "more robust" means: fewer failures? recovery from dropped connections?].
```

```
Changes
- Cut the opener, the "testament" sentence, and the "pivotal moment" closer: none stated a fact
- Turned "faster" and "more robust" into slots for the concrete claims they implied
- 75% shorter

Needs input
- [X] and [Y]: before/after sync times
- What "more robust" refers to; the draft never said, so I didn't guess
```
