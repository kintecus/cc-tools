# AI writing tells: catalog

A field guide to the patterns that make text read as machine-written, organized by layer from deepest to shallowest. Fix in this order. A rewrite that only swaps words leaves the substance problems in place and just makes them harder to spot.

Each entry: **what it looks like**, **what is actually wrong**, **fix**. IDs match the `slop-lint` output where the pattern is mechanically detectable; entries marked *(judgment)* need a reader.

Sources and attribution are at the bottom.

## Contents

1. [Substance](#1-substance) - text that sounds informative and says nothing
2. [Structure and rhythm](#2-structure-and-rhythm) - slop in the shape of the text
3. [Sentence patterns](#3-sentence-patterns) - constructions models reach for by reflex
4. [Vocabulary, stock phrases, and metaphor](#4-vocabulary-stock-phrases-and-metaphor)
5. [Formatting and punctuation](#5-formatting-and-punctuation)
6. [Chatbot residue](#6-chatbot-residue) - text copied out of a chat window
7. [Social posts](#7-social-posts) - LinkedIn-specific patterns
8. [Don't overcorrect](#8-dont-overcorrect) - what human text looks like, and what is NOT a tell
9. [Tells that survive style rules](#9-tells-that-survive-style-rules) - what instructed 2026 models still do

---

## 1. Substance

The root cause: models regress to the mean. They replace rare, specific facts with common, generic, positive ones. The subject gets simultaneously less specific and more exaggerated, like a portrait fading into a blurry sketch while the caption shouts louder about how important the sitter is.

**C1 Significance puffery** *(partly detectable)*
- Looks like: "marks a pivotal moment", "serves as a testament to", "reflects broader trends", "setting the stage for", "an indelible mark", "deeply rooted", "evolving landscape", "has shaped discussions about X, Y, and Z".
- Wrong: asserts importance instead of demonstrating it. Usually an arbitrary detail gets tied to a grand theme.
- Fix: state the fact and let the reader judge. If the significance is real, show the consequence ("cut onboarding from 3 days to 4 hours").

**C2 Trailing analysis** (`S-ing`)
- Looks like: a sentence ending in ", highlighting/underscoring/reflecting/showcasing/ensuring/contributing to ...".
- Wrong: unearned interpretation bolted onto a fact. Often attributed to a source that never said it.
- Fix: delete the clause. If the interpretation matters, make it its own claim with its own support.

**C3 Vague attribution** *(partly detectable)*
- Looks like: "experts argue", "studies show", "industry reports", "observers note", "widely regarded", "several publications" (when one is cited), "such as" before what is actually the complete list.
- Wrong: borrows authority that isn't there, inflates one source into consensus.
- Fix: name the source, or own the claim, or cut it.

**C4 Smoothing the specific** *(judgment)*
- Looks like: "a leading expert in the field" where the draft or source had "wrote the Kubernetes scheduler"; "a revolutionary titan of industry" for "inventor of the first train-coupling device".
- Wrong: the sharpest, most informative detail got averaged away.
- Fix: restore the specific. If the input never had one, flag `[specific needed: what exactly did they do?]`.

**C5 Made-up specifics** *(judgment)*
- Looks like: invented people ("Sarah, a marketing manager..."), round illustrative numbers presented as data, fabricated citations.
- Wrong: fabrication. Worse than vagueness.
- Fix: real example or none. **Never introduce a specific the input doesn't support** - use a visible placeholder (`[X%]`, `[customer name]`) and list it under "Needs input".

**C6 Portable sentences** *(judgment)*
- Looks like: "We're committed to delivering value to our customers." "AI can transform your business."
- Test: could this sentence move unchanged into another company's doc or another topic? If yes, it carries no information.
- Fix: a sentence only this writer, about this subject, could write. Or delete.

**C7 Canned notability** (`P-presence`, partly)
- Looks like: "featured in numerous leading publications", "has been covered by national and regional media", "maintains an active social media presence", "his website identifies him as...", "records list her as...".
- Wrong: focuses on the sources and their classification instead of what they say.
- Fix: name one outlet and what it said, or state the fact directly ("He is a retired IAS officer", not "His website identifies him as a retired IAS officer").

**C8 Vague connection** (`P-assoc`)
- Looks like: "is associated with", "in connection with", "connected to" where a direct relation exists.
- Fix: state the relation. "Taught violin at the Knokke-Heist academy", not "became associated with musical education in Knokke-Heist".

**C9 Source-hedging disclaimers** (`B-hedge`)
- Looks like: "While specific details are limited...", "not widely documented", "based on available information", "should be understood as symbolic rather than literal", "does not by itself establish...", "should not be confused with...".
- Wrong: the writer (model) failed to find something and narrated the gap, or added a corrective framing nobody asked for. The "not documented" claim is itself usually unverified. The "rather than" and "does not establish" variants are a mid-2026 pattern.
- Fix: find the fact or don't mention the topic.

**C10 Superficial balance / both-sides filler** *(judgment)*
- Looks like: every point followed by "however"; "While X has benefits, it also has drawbacks"; "AI is powerful. However, it has limitations."
- Wrong: the text never commits. Balance as a tic, not as analysis.
- Fix: take a position. Name the one limitation that matters to this reader and why.

**C11 Challenges-and-outlook closer** (`S-despite`)
- Looks like: "Despite its [praise], X faces challenges..." ending in vague optimism; a "Future outlook" section.
- Fix: name the challenge and what is being done about it, or cut the section. (Mentioning challenges is fine; the rigid formula is the tell.)

**C12 Advice with no steps** *(judgment)*
- Looks like: "optimize your workflow", "be strategic", "stay consistent", "prioritize what matters".
- Fix: the actual step. "Post Tuesday to Thursday, 8-10am."

**C13 Telling the reader how to feel** (`S-tell`)
- Looks like: "Surprisingly,", "Interestingly,", "That last point matters more than it sounds", "This is where it gets interesting".
- Fix: show the surprising thing; cut the label.

**C14 Fake-profound lines** *(judgment)*
- Looks like: "Growth is a mindset, not a metric." "The future isn't coming. It's already here."
- Fix: say what you measure, or what changed, and when.

**C15 Hollow promises**
- Looks like: "everything you need to know", "the ultimate guide", "master X in minutes".
- Fix: describe what the piece actually covers.

---

## 2. Structure and rhythm

**R1 Over-structured short answers** *(judgment)*
- A three-paragraph reply with "Overview / Key points / Conclusion" headers and bold labels.
- Fix: three paragraphs.

**R2 Bullets for everything / inline-header lists** (`F-label`)
- Bullets where two sentences of prose would carry the relationship between ideas; every bullet starting with a **Bold label:**.
- Fix: prose when the items relate to each other; bullets only for genuinely parallel, scannable items (steps, specs, action items).

**R3 Headings on tiny sections; "X and Y" headings**
- A header over one or two sentences. Title patterns like "Awards and Recognition", "Challenges and Legacy", "Impact and Significance".
- Fix: fold into the surrounding paragraph; use a heading that names the content.

**R4 Recap ending** (`P-summary`)
- "In conclusion", "Overall", "To sum up", a closing paragraph restating the piece.
- Fix: end on the last useful point or the next action. The reader was just there.

**R5 Mic-drop ending** *(judgment)*
- A final aphorism or one-line "deep" statement.
- Fix: end on the clearest concrete sentence.

**R6 Slogan stacks** (`R-stack`)
- Several one-sentence paragraphs in a row, each a punchline. "I quit my job. / I built a product. / Nobody came."
- Not a tell: short paragraphs in chat and Slack, or a single-sentence paragraph used once for emphasis. The tell is the stacked drumbeat.
- Fix: merge into a paragraph that carries the actual story.

**R7 Fragment drumbeat** *(judgment)*
- "Code. Content. Customers. Every day."
- Fix: one full sentence. (A single deliberate fragment in a casual register is fine.)

**R8 Repeated starters** (`R-starter`)
- "It saves time. It saves money. It saves your sanity."
- Fix: one sentence with the real number.

**R9 Uniform rhythm** (`R-uniform`)
- Every sentence the same length and shape. A 2026 variant: models told not to use em dashes produce only commas and periods, in sentences clamped to roughly 8-20 words. Monotone punctuation is now its own tell.
- Fix: vary length where the content calls for it. A long sentence that carries a chain of reasoning, then a short one. Use parentheses, colons, and semicolons where they're the natural choice.

**R10 Tables for two facts**
- A 2x2 table comparing price and speed.
- Fix: "A is cheaper; B is faster."

---

## 3. Sentence patterns

**P1 Negative parallelism** (`S-notx`)
- "It's not X, it's Y." "Not just X, but also Y." "Y rather than X." "Not a plan. Not a hope. A system." "The question isn't whether, it's when."
- Wrong: argues with a misconception nobody held. Sometimes legitimate (correcting a real, stated misunderstanding); the tell is frequency and the absence of anyone who believed X.
- Fix: state Y directly. "It drafts replies for you to approve."

**P2 Rule of three** (`R-triad`)
- Reflexive triplets: "fast, simple, and powerful"; "authenticity, consent, and dignity". Strongest when there are several per paragraph, or in contexts nobody decorates (commit messages, status updates).
- Fix: keep the one item that is true and provable. Two or four is fine when that's the real count.

**P3 Copula avoidance** (`P-copula`, `V-boasts`)
- "serves as", "stands as", "functions as", "represents", "boasts", "features", "offers" in place of "is" and "has". Measurable: "is"/"are" frequency dropped over 10% in academic writing after 2023.
- Fix: "is", "has". "The gallery has four rooms", not "The gallery features four separate spaces".

**P4 Rhetorical Q and A** (`S-qa`)
- "Why does this matter? Because..." "The result? ..."
- Fix: make the statement.

**P5 Colon reveal** (`S-reveal`)
- "The best part: it's free." "Here's the kicker:"
- Fix: "It's free."

**P6 Faux insight** (`S-faux`)
- "What nobody tells you", "the part most people miss", "here's what most get wrong".
- Fix: state the insight with its evidence.

**P7 Signposting** (`S-tell`)
- "You might be wondering...", "This is where it gets interesting", "The useful part is that...", "Imagine a world where...".
- Fix: deliver the thing being signposted.

**P8 Hedge stacking** (`S-hedge`)
- "may potentially", "could possibly", "might help to". One honest hedge is fine; stacked hedges are a tic.
- Fix: commit, or give the actual uncertainty ("worked in 2 of 3 pilots").

**P9 Synonym cycling** *(judgment)*
- Rotating names for the same thing: "the agent... the assistant... the tool". Older models were tuned with repetition penalties and do this heavily.
- Fix: pick one name and repeat it. Repetition is clearer than variety for technical referents.
- Caveat: some writers are taught at school to avoid repeated words, so this alone doesn't mark AI text. It's still worth fixing for clarity.

**P10 Vivid "just" equations**
- "Posting without a plan is just gambling with your time."
- Fix: say what actually happens.

**P11 Range and audience templates** (`P-whether`)
- "From startups to enterprises", "from strategy to execution", "Whether you're a beginner or a pro".
- Fix: say who it's for or which two steps you actually handle.

**P12 Rhetorical self-correction** (`S-rather`)
- "It's fast. Or rather, it's instant."
- Fix: "It's instant."

**P13 "Refers to" leads**
- "Historic churches of X refers to the historic churches..." treating a topic label as an entity.
- Fix: start with the subject.

---

## 4. Vocabulary, stock phrases, and metaphor

One of these words is coincidence. Three in a paragraph is a pattern (`slop-lint` flags "hot paragraphs"). Take the lists literally: a word being overused does not make its synonyms suspect, and literal senses are fine (an underscore character, a physical landscape).

### Overused words (`V-*`)

By model era (dates approximate), useful for guessing when and how text was generated:
- 2023 to mid-2024: additionally, boasts, bolstered, crucial, delve, emphasizing, enduring, garner, intricate/intricacies, interplay, key, landscape, meticulously, pivotal, underscore, tapestry, testament, valuable, vibrant.
- Mid-2024 to mid-2025: align with, bolstered, crucial, emphasizing, enhance, enduring, fostering, highlighting, pivotal, showcasing, underscore, vibrant.
- Mid-2025 to mid-2026: emphasizing, enhance, highlighting, showcasing, plus notability vocabulary (independent coverage, trade publications, profiled in).
- Mid-2026 on: challenge, clearer, dependable, echoed, foster, leverage, matters, multifaceted, practical, prioritize, quietly, steady, universally.

By family, with the plain alternative:

| Family | Words | Usually means |
|---|---|---|
| Exploration | delve, dive into, deep dive, unpack, explore | discuss, look at, or nothing |
| Abstract nouns | tapestry, landscape, realm, sphere, ecosystem, fabric | name the actual thing |
| Monuments | testament to, beacon of, embodiment of, hallmark of | cut; show the evidence |
| Importance | pivotal, crucial, vital, paramount, critical, key (adj.) | give the number or consequence |
| Commentary verbs | showcase, highlight, underscore, emphasize, spotlight | show, or cut the clause |
| Gardening | foster, cultivate, nurture (abstract objects) | say what people do |
| Corporate | leverage, utilize, harness, capitalize on | use |
| Uplift | elevate, enhance, empower, supercharge, unlock, amplify | name the result |
| Quality | seamless, robust, cutting-edge, state-of-the-art, best-in-class, world-class | the measured property |
| Complexity | intricate, multifaceted, nuanced, interplay | name two of the factors |
| Care | meticulous, painstakingly, carefully crafted | what was checked, how many |
| Liveliness | vibrant, rich, bustling, thriving, dynamic | a count or a concrete detail |
| Travel | journey, embark, navigate, voyage, path | start, do, handle |
| Hype | game changer, revolutionary, groundbreaking, transformative, paradigm shift | what changes, for whom |
| Intensifiers | truly, incredibly, deeply, profoundly, remarkably, fundamentally | cut, or the number |
| Drama | quietly, silently, subtly (on plain events) | cut; "costs rose 12% in March" |
| Fit | align with, resonate with, speak to | what people actually do (reply, buy) |
| Stiff verbs | authored, relocated, utilized, attempted, passed away | wrote, moved, used, tried, died |

Sentence-opening transitions (`V-transition`): Additionally, Furthermore, Moreover, Notably, Importantly. In isolation these are weak signals (plenty of human essays use them); in clusters, strong.

### Stock phrases (`P-*`)

- Throat-clearing: it's worth noting, it's important to note, it should be noted, let's dive in, without further ado, buckle up, here's the thing, the truth is, the reality is, let me be clear.
- Filler frames: at its core, at the end of the day, ultimately, when it comes to, in terms of, with regard to, in the world of, plays a role in, navigate the complexities of, the ins and outs of.
- Era openers: in today's fast-paced world, in the digital age, in an era of, now more than ever.
- Sales: look no further, unlock the power of, take it to the next level.
- Vague future: the future is bright, the possibilities are endless, only time will tell.

Fix for nearly all: delete and start with the point.

### Metaphor (`M-*`)

- Personified abstractions: data that "whispers", dashboards that "get honest", trends that "reveal".
- Things that "live" or "sit" somewhere ("where your data lives").
- Machinery as decoration: fuel, engine, rocket, catalyst, springboard, flywheel, north star.
- Magic: secret sauce, silver bullet, holy grail, magic.
- Stacked images: "a north star that fuels the engine of growth".

Fix: drop the image and say the literal thing. Keep a metaphor only if it explains something the literal version can't.

---

## 5. Formatting and punctuation

- **Em dashes** (`F-emdash`): the classic tell, especially spaced " — " used for punchy asides. A July 2026 study found Claude was the only current model using em dashes more than professional writers. House style here: never use em dashes. Replace with a comma, parentheses, colon, period, or a regular dash, chosen by what the sentence needs, not always the same one.
- **Bold sprinkled mid-sentence** (`F-bold`): let the sentence carry emphasis.
- **Bold-label lines** (`F-label`): "**Speed:** fast. **Price:** low." Write a sentence about the one that matters.
- **Title Case Headings** (`F-titlecase`): use sentence case.
- **Emoji as bullets or heading decoration** (`F-emoji`): plain text.
- **Exclamation inflation** (`F-exclaim`): ordinary sentences don't need them.
- **Mixed curly and straight quotes** (`F-quotes`): pick one, usually straight.
- **Unicode bold/script letters** (`F-unicode`): screen readers can't read them; plain text.
- **Markdown in the wrong place**: `**`, `#`, or headers pasted into email, LinkedIn, or forms that don't render them.
- **Hashtag walls** (`L-hashtags`): three relevant ones or none.

---

## 6. Chatbot residue

Text clearly lifted from a chat window. Delete on sight, and treat its presence as a sign the rest needs a full pass.

- Openers (`B-opener`): Certainly!, Absolutely!, Great question!, Of course!
- Sycophancy (`B-syco`): You're absolutely right, what a great idea.
- Offers (`B-offer`): Would you like me to..., Let me know if you'd like a shorter version, I hope this helps, feel free to reach out.
- Lead-ins (`B-leadin`): "Here is a polished version of your post:".
- Placeholders (`B-placeholder`): [Your Name], [Company], [insert statistic], XX%. Fill or cut. Leaving one in shipped text is the most embarrassing failure.
- AI disclaimers (`B-disclaimer`): as an AI, as of my last knowledge update.
- Citation debris (`B-cite`): contentReference, oaicite, turn0search0, `utm_source=chatgpt.com`, `utm_source=openai`, `referrer=grok.com`. Remove, and verify the claim each was attached to.
- Customer-service register: "I have carefully reviewed...", apologizing for inconvenience that "may have" been caused, "If there are specific issues, please point them out".

---

## 7. Social posts

Apply when the input is a LinkedIn post, tweet/thread, or similar public short-form.

- Broetry: one sentence per line, top to bottom (see R6). Use short paragraphs.
- Hook formulas (`L-hook`): "I was fired. Best thing that ever happened.", "Unpopular opinion:", "Stop doing X." Open with the specific event or claim.
- Announcements (`L-thrilled`): "I'm thrilled/humbled/excited to announce". "I joined Acme to lead growth."
- Emphasis bait (`L-sink`): "Read that again.", "Let that sink in." If the line needs a second read, rewrite it.
- Engagement closers (`L-bait`): "Agree?", "Thoughts? 👇". Ask a real, specific question or nothing.
- Lesson lists (`L-list`): "7 lessons I learned from..." with generic lessons. One lesson with its story.
- Humblebrag preambles (`L-humble`): "I don't usually post this, but...". Post it without the preamble.
- Thread markers on non-threads (`L-thread`): 🧵, "1/".
- Self-aware closers (`L-closer`): "That's it. That's the post." Just stop.
- P.S. repost asks (`L-repost`).
- Quality announcements (`L-nofluff`): "no fluff, just value", "real talk". Deliver it instead.
- Fake vulnerability arc *(judgment)*: "I failed. I was broke. Then I discovered X." Tell what happened, with dates and numbers.
- Contrarian template (`L-contrarian`): "Everyone says X. They're wrong." Make the claim and back it; skip the strawman.
- Comment slop: "Great insights!", "Thanks for sharing, this is gold." Reply to something specific or don't.

---

## 8. Don't overcorrect

The goal is clear, specific writing, not text that dodges a detector. Patterns observed to be **more common in human writing** than in AI text, which a rewrite should feel free to use:

- Plain "is", "are", "has", "there is".
- Plain verbs: wrote, moved, used, tried, died.
- Definitive and superlative statements when true: "the only", "was the first", "one of the best".
- An occasional honest qualifier or intensifier: "very", "perhaps", "tends to", where it reflects real uncertainty or emphasis. (amazon-writing bans these in finalized formal docs; that stricter rule wins there.)
- Some ordinary wordiness: "in order to", "the fact that". Don't strip every one; prose that has been compressed to telegraphic is its own oddity.
- Repeating the same noun for the same thing.
- Varied punctuation and sentence length.

Things that are **not** reliable tells, so don't "fix" them for that reason alone:
- Perfect grammar.
- Mixing casual and formal registers (common in technical people, non-native speakers, and multi-author docs).
- Formal or academic prose in general. Only specific words are overrepresented, not formality as such.
- A single transition word.
- Text with citations, or text without them.

These are features to keep, not evidence of authorship. A model under good style rules produces all of them on request, so their presence never means "a human wrote this, nothing to fix". See section 9.

Judging someone else's text: humans (and detectors) perform near chance at telling AI from human writing, except heavy LLM users who learn the specific patterns. Report the signals you see; never assert authorship. And it doesn't have to be AI to be slop. Critique the writing on its quality, which is observable, rather than its origin, which usually isn't.

---

## 9. Tells that survive style rules

Sections 3-6 describe default chatbot output. A current model working under a good style guide (no em dashes, no AI vocabulary, plain verbs, casual register, "no filler") avoids nearly all of it, and the linter comes back clean. What it doesn't fix is the shape of the thinking. Check these whenever the input is AI-assisted, *especially* when the lint is clean. Learned from an Opus draft written under a long-standing CLAUDE.md style guide: 0 lint hits, and initially misjudged as human.

**D1 Paragraph-shape uniformity** (`R-parashape`)
- Body paragraphs of near-identical length (e.g. 91/72/71/91 words) and identical internal shape: topic sentence, three or four supporting sentences, a closer. Sentence length can vary while paragraph length stays flat; the uniformity has moved up a level.
- Fix: let paragraphs follow the content. One idea might need two sentences; the main story might need eight.

**D2 A tidy closer on every paragraph** *(judgment)*
- Each paragraph ends on a wrap-up line or small moral ("...before doing the same for the real product.", "...and I'm still not sure if it's good or bad."). Humans often stop a paragraph mid-thought and continue in the next.
- Fix: cut the closers that only restate; let some paragraphs end on a fact.

**D3 Breadth without a story** *(judgment)*
- Covers every expected topic of the genre (year in review: what I built, what died, how I work, a worry, what stays the same) and goes deep on none. Names tools and projects, which looks specific, but never shows one moment: no "the week X broke and Y happened", no number, no quote.
- Proper nouns are not specifics. "A lot of projects died" without naming one is C4 at the scale of the whole piece.
- Fix: this can't be fixed by editing. Ask for one concrete story and build the piece around it; drop topics that are only there for coverage. List under "Needs input".

**D4 Hedge-both-ways ending** *(judgment)*
- A reflective piece closes on "it's a slippery slope, I'm not sure if it's good or bad" or "only time will tell, but...". It reads as honest uncertainty, but it's the model's default refusal to take a position (C10).
- Fix: ask what the writer actually thinks, even tentatively, and why. Genuine uncertainty names what would settle it.

**D5 Scheduled casualness** *(judgment)*
- Informal beats inserted at regular intervals to satisfy a voice rule: "That's cool.", "What's really cool about it is...", "And no blank page.", "honestly", a lowercase start, a comma splice. One per paragraph, never clustered where emotion would actually spike.
- Fix: keep the ones that carry meaning; cut the ones that are decoration. Real casualness is uneven.

**D6 The grounding closer**
- An essay ends with "What hasn't changed is...", "At the end of the day, the fundamentals still matter", or a return to first principles. Stock ending for reflective pieces.
- Fix: end on the most concrete point, or on the open question the writer genuinely has.

**D7 Imitated voice quirks** *(judgment)*
- Style rules describing the writer's quirks (non-native phrasing, lowercase, fragments) get applied evenly and on schedule, which makes them read as performance. A grammar slip that a model put there on purpose is still a slip in published text.
- Fix: keep the quirks that sound like the writer's actual voice. Fix slips the writer wouldn't want in public.

---

## Sources and attribution

- Wikipedia contributors, "Wikipedia:Signs of AI writing" (WikiProject AI Cleanup), revision as of November 2026. https://en.wikipedia.org/wiki/Wikipedia:Signs_of_AI_writing. Text licensed CC BY-SA 4.0; this catalog paraphrases its observations and does not reproduce its text.
- Wikipedia essays "Don't be quick to assume that text is AI-generated" (WP:NOTAI) and User:Guninvalid, "Even if it's not AI, it's still slop".
- Simon Hoiberg / FeedHive, "AI Slop Detector: 120 patterns of AI writing slop", MIT License, https://github.com/FeedHive/ai-slop-detector, via the reformatted list at User:Guy Macon/AI Slop Detection (October 2026).
