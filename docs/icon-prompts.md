# Toolshed and plugin icon generation

The icons were generated with the built-in image generation tool. Each
`plugins/<name>/assets/icon.png` is the original transparent PNG; the Codex
manifest uses it for both `interface.composerIcon` and `interface.logo`.
The parent Toolshed icon lives at `assets/icon.png` and appears beside the
main README title.

The Memento icon established the illustration style. The other plugin icons used
that icon as a style reference, with the prompts below. To revise this set,
preserve the rounded dark outlines, warm restrained colors, generous padding,
and distinct silhouettes. Keep lettering out of the artwork.

## Desktop icon surfaces

Every plugin packages its PNG under `assets/icon.png`. Codex plugin metadata
uses that asset for both `interface.composerIcon` and `interface.logo`. Each
skill also declares `icon_small` and `icon_large` in `agents/openai.yaml`, using
`../../assets/icon.png` to reuse the plugin's shared asset without overriding
the generated skill title. Codex's [plugin asset resolver](https://github.com/openai/codex/blob/rust-v0.169.0/codex-rs/skills/src/interface.rs)
supports these paths when they resolve inside the plugin's `assets` directory.

Claude Code's [manifest reference](https://code.claude.com/docs/en/plugins-reference#directory-listing-fields)
documents `icon` as an Anthropic directory-listing field and states that
Claude Code ignores it at load time. Toolshed does not add unsupported desktop
icon fields to Claude manifests. Skill-chip and card-header artwork depends
on the host's support.

## Toolshed

Uses the Memento and Actuary icons as style references.

This is the prompt as used, written when Toolshed held three plugins. When
regenerating the icon, name the plugins listed in the
[README](../README.md#plugins) instead.

Use case: logo-brand. Create one finished square icon for Toolshed, the parent collection that houses the Memento, Actuary, and Ostrich agent plugins. The two supplied images are STYLE REFERENCES ONLY: match their chunky friendly illustrated badge aesthetic, bold rounded dark-brown outlines, subtle tactile shading, warm cream and gold accents, muted teal, and rust-colored wood. Subject: one charming compact wooden toolshed, front view with a tiny hint of perspective, a strong simple teal pitched roof, warm rust timber walls, and a large open cream-lit doorway. One door is slightly swung open. Inside the doorway are just two very simple recognizable tool silhouettes, a short hammer and an open-ended wrench, mounted side by side. These must read as workshop tools at icon scale, not tiny clutter. Let the roof and doorway carry the main silhouette, with at most two broad timber seams, no tiny woodgrain or fussy hardware. A welcoming personal workshop, cheerful but practical. The icon should feel like the home of the existing icon family without combining the individual plugin icons into a collage. Centered compact composition filling about 70 percent of a square canvas with generous even transparent padding. True transparent background outside the symbol, no painted checkerboard. Match the reference icons' optical weight. No words, letters, numbers, signage, landscape, trees, grass, people, animal, sparkles, smoke, separate tool objects outside the shed, surrounding tile, mockup, or contact sheet. Output one actual high-resolution transparent PNG icon.

## Memento

Use case: logo-brand. Create one finished square plugin app icon for Memento, a personal knowledge and memory tool, first in a coordinated family of three tools called Memento, Actuary, and Ostrich. Subject: a distinctive upright little memory book with three visible stacked page edges and a single large ribbon bookmark, forming a very clear memorable silhouette. Style: beautifully designed flat editorial pictogram with a little handmade personality, bold rounded geometry, deep ink outlines of consistent substantial thickness, restrained solid color fills. The quality of a charming contemporary illustrated enamel badge translated into clean flat 2D, not a generic productivity icon. Let the book feel inviting and well-used without distressed textures. Composition: one centered large symbol occupying about 68 percent of a square 1024x1024 canvas; generous even breathing room; full-bleed solid warm light background, no outer tile border or rounded-square mask. It must read at 32px. Choose a harmonious restrained accent palette appropriate for a warm personable tools collection and establish it clearly for subsequent sibling icons. No words, letters, numbers, wordmark, sparkles, tiny decorations, photo, mockup, gradients, 3D, cast shadow, or surrounding objects. Output only the one actual icon asset, not a grid or presentation sheet.

## Actuary

Use case: logo-brand. Generate one finished square plugin icon, a sibling of the supplied Memento book icon. The supplied image is STYLE REFERENCE ONLY, not a subject to copy. Match its charming chunky illustrated badge style, bold rounded dark-brown outlines, simple shapes, warm restrained solid colors, subtle tactile finish, and optical weight. One large centered coherent symbol, about 68 percent canvas occupancy, generous even padding. Square canvas. True transparent background outside the symbol, no checkerboard painted into the image. Designed to stay recognizable at 32px. No words, letters, numbers, labels, wordmark, sparkles, mockup, outer tile frame, busy details, or surrounding decorative objects. Output a single actual icon asset, not a grid. Plugin: Actuary, which critically assesses the writing and structural design of agent skills. Subject: one friendly precision caliper with substantial simple jaws holding a small square cream-colored block snugly between them, a clear visual metaphor for measuring design quality. Caliper is muted teal, with one small warm-gold adjustment wheel. The mechanical silhouette should be obvious and plausible, with two opposing measuring jaws, one simple sliding bar. No measurement text, ruler ticks, calculator, spreadsheet, coins, or financial motifs. Use a gently diagonal composition if it improves compactness. Keep the block subordinate to the caliper.

## Ostrich

Use case: logo-brand. Generate one finished square plugin icon, a sibling of the supplied Memento book icon. The supplied image is STYLE REFERENCE ONLY, not a subject to copy. Match its charming chunky illustrated badge style, bold rounded dark-brown outlines, simple shapes, warm restrained solid colors, subtle tactile finish, and optical weight. One large centered coherent symbol, about 68 percent canvas occupancy, generous even padding. Square canvas. True transparent background outside the symbol, no checkerboard painted into the image. Designed to stay recognizable at 32px. No words, letters, numbers, labels, wordmark, sparkles, mockup, outer tile frame, busy details, or surrounding decorative objects. Output a single actual icon asset, not a grid. Plugin: Ostrich, a playful five-to-ten-minute distraction. Subject: an unmistakable cartoon ostrich with a plump charcoal-black and cream feathered body, two long peach-colored legs with splayed feet, and one long peach neck curving down into a tiny golden-sand mound so its head is completely buried. Side view, cheerful and lightly absurd, anatomically coherent with exactly two legs and one long neck. One simple cream wing patch and a tiny lifted tail. Large body, clear curved neck, minimal sand mound: no landscape, desert, sun, plants, or extra props. The whole bird and mound form one compact strong silhouette. Make the ostrich charming rather than distressed.

## Docent

Placeholder. The current `plugins/docent/assets/icon.png` was drawn by hand as
an SVG in the house style (a framed picture showing a play triangle, with a
docent's pointer touching it) and rendered to PNG. It was not made
with the image generation tool. To replace it with a generated sibling of the
other icons, use the Memento and Actuary icons as style references with a
prompt along these lines:

Use case: logo-brand / style-transfer. Create one Docent plugin icon matching the established Toolshed illustration style of the supplied reference icons. The input images are STYLE REFERENCES ONLY. Match their chunky friendly illustrated badge style, bold rounded dark-brown outlines, simple shapes, and warm restrained solid colors.
Asset type: square plugin icon, one centered coherent subject, filling about 68–72 percent of the canvas with generous even transparent padding. The final icon must stay recognizable at 32 pixels. True transparent alpha background.
Subject: a museum picture in a warm wooden frame, hanging from a single nail, whose canvas shows one large rust-red play triangle. A slim sage-green pointer stick reaches in from the lower right to touch the picture. No lettering, no people, no extra props.
