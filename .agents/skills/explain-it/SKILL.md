---
name: explain-it
description: >
  Explain a topic from this codebase, or a general idea in the context of this
  codebase. Use when the user asks what something is, how it works, or to
  explain a concept, or says /explain-it, "what is", "how does this work",
  "explain", "diagram", "in HTML", or "3b1b". Do not use to implement a
  feature, fix a bug, or review a diff.
---

# explain-it

Answer one question. The answer is an artifact the user can look at. A chat paragraph is only the pointer to that artifact.

This skill does not start the feature, bug, or new-repo loop. Read the code. Do not change it.

## Ground the answer

1. Restate the question in one sentence.
2. If the topic can live in this repository, search and read the code before you explain it. Use the names the code uses.
3. If the question is general, find where this codebase meets that idea. When it does not, say that in one sentence, then explain the idea.
4. Do not invent files, functions, or behavior. A gap in the code is part of the answer.

## Choose the format

Climb as high as the host can actually produce. The user naming a format stops the climb.

| The user asks for | Produce |
|---|---|
| text only | 80% STE prose in the chat |
| a diagram or an image | one diagram |
| HTML, a page, or interactive | the HTML page |
| a video, 3b1b, or 3Blue1Brown | a rendered explainer video |

When the user does not name a format:

1. **Video**, when the topic is a change over time (a flow, a lifecycle, an algorithm taking steps) and the host can render video.
2. **HTML page**, otherwise. This is the default.
3. **A diagram alone**, when the host cannot write an HTML file.
4. **Prose**, when the host cannot write a file or make an image.

A script, a storyboard, or a description of a video is not a video. If the host cannot render one, make the HTML page.

## Video

Render a short explainer in the style of 3Blue1Brown. One mechanism. Shapes move to show the change. The camera does not cut away to a talking head. Narration uses the same names as the code and follows the prose rules below.

Keep it under one minute unless the user asks for longer. Write the file somewhere the user can play it, and do not commit it unless they ask.

## HTML page

Write one self-contained file at `explain/<slug>.html`. CSS and script go in the file. The page must open with no install and no network.

The page teaches the one question. Its title is that question. Show the mechanism, not a brochure. Include a diagram drawn as inline SVG so every label matches the code. Add one interaction that changes the picture: a step control, a hover that names a part, or a short animation of the flow.

Words on the page follow the prose rules below. Put file paths next to the claim they support.

Do not commit the file unless the user asks.

## Diagram

One picture, one idea. Prefer inline SVG. Use the host image tool only when the user asks for an image, or when the subject is a physical thing SVG cannot show. Labels use the code's names. Spelling on a generated image must be checked against the code. If a label is wrong, fix it or discard the image.

## Prose

Use these rules for narration, page copy, captions, and a text-only answer. This is about 80% of the way to ASD-STE100. Keep the structure rules. You may use a normal technical word when the STE dictionary would force an awkward substitute. Do not rename a code identifier.

- One topic in each sentence. Descriptive sentences have at most 25 words. An instruction has at most 20 words and uses the imperative.
- One instruction in a sentence. Do not join two actions with "and".
- Active voice. Simple present, simple past, or simple future. Keep the subject, the verb, and the articles. Do not use contractions. Do not use a semicolon.
- Split a long sentence. Do not delete words to get under the limit.
- One topic in a paragraph, and at most six sentences.
- A stack of nouns that modifies another noun is at most three words.
- Use a vertical list for three or more steps or conditions.
- The same thing has the same name every time. Define a project term at the first use. After that, use that name.
- Do not use a technical noun as a verb.

Full STE, including the approved dictionary only, applies when the user asks for ASD-STE100 itself.

## Reply

Tell the user the one-sentence answer and the path of the artifact. Do not paste the page into the chat.