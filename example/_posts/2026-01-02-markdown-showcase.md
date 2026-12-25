---
layout: post
title: Markdown showcase
subtitle: A morning hike along the creek
last_updated: 2026-01-05
description: >-
  Turn a pocket notebook into a field guide. Try the Markdown behind a route table, a pull quote and
  a packing list.
authors:
  - name: Jackal maintainers
    avatar: /assets/example/jackal.svg
    url: /about/
  - name: Trail Ledger
    avatar: /assets/example/trail.svg
    url: /examples/product/
cover: /assets/example/ridge.svg
cover_fit: contain
cover_alt: A creek winding past a cabin toward a snowy ridge at sunrise.
share_image: /assets/example/trail-ledger-preview.jpg
tags:
  - markdown
  - examples
reading_time: true
permalink: /blog/markdown-showcase/
route_tabs:
  - name: Field note
    content: |
      | Stop | Distance | What I noticed |
      | --- | ---: | --- |
      | South gate | 0 km | Frost on the latch |
      | Footbridge | 2 km | Fresh tracks in the mud |
      | Ridge | 4 km | Red roof just visible |
      | South gate | 6 km | First bus of the morning |
  - name: Markdown
    content: |
      ```markdown
      | Stop | Distance | What I noticed |
      | --- | ---: | --- |
      | South gate | 0 km | Frost on the latch |
      | Footbridge | 2 km | Fresh tracks in the mud |
      | Ridge | 4 km | Red roof just visible |
      | South gate | 6 km | First bus of the morning |
      ```
---

At the bottom of my pack I found a notebook with a single line in it.
“Six kilometres, good view.” I couldn't tell you which trail that was.
On Friday I tried again, this time with a pencil in my pocket and a rule
to write something down every time I stopped.[^route]

## Morning loop

We left the **south gate** just before sunrise. By the time we reached
the footbridge the frost had melted everywhere except in the grooves
between the boards. One set of tracks led down to the water. *Nothing
came back up.*

> From the ridge we could see the whole walk at once. The footbridge
> looked like a matchstick laid across a green ribbon.

Here’s how I set that passage apart from the rest of the entry. A single
`>` at the start of each line makes a blockquote.

```markdown
We left the **south gate** just before sunrise.

> From the ridge we could see the whole walk at once. The footbridge
> looked like a matchstick laid across a green ribbon.
```

### Four stops, six kilometres

Switch to **Markdown** to see the source for the table. The colon in
`---:` lines the distances up against the right edge of the column.

{% include jackal/tabs.html tabs=page.route_tabs label="Route table" %}

### Packing for a second visit

1. Bring the notebook with the elastic strap.
2. Put the pencil somewhere reachable with gloves on.
3. Leave a page for sketches.
   - Draw the shape of the tracks at the crossing.
   - Mark the bend where the cabin first comes into view.

{% include jackal/admonition.html type="tip" title="Leave room for a return trip" body="Add a **Next time** heading before you close the file. On the next walk, start there." %}

## From a notebook to a post

I saved the entry as `_posts/2026-01-02-morning-loop.md`. Jekyll reads
the YAML at the top of the file to pick a layout and group related walks.
The first paragraph below the closing dashes becomes the excerpt.

```yaml
---
layout: post
title: Morning loop
subtitle: Six kilometres along the creek
tags:
  - walks
  - field-notes
---
```

### Add an illustration

Save your artwork alongside the site, then use the image's alt text to
describe what matters in the scene. Jekyll's `relative_url` filter keeps
the path working when the site lives under a project directory.

```markdown
{% raw %}![Sun rising over two peaks]({{ '/assets/example/trail.svg' | relative_url }}){: width="72" height="72" }{% endraw %}
```

![Sun rising over two peaks]({{ '/assets/example/trail.svg' | relative_url }}){: width="72" height="72" }

### Try it on your own walk

[Download the blank field note]({{ '/assets/example/field-note.md' | relative_url }}){: download="field-note.md" }
from [Trail Ledger]({{ '/examples/product/' | relative_url }}) or
[read the source for this post](https://github.com/LizardByte/jackal/blob/master/example/_posts/2026-01-02-markdown-showcase.md)
to see how the tabs, tip and footnote fit together.

[^route]: This route and its landmarks are fictional. The distances are here to demonstrate table alignment.
