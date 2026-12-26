---
layout: post
title: A home for each project
subtitle: Two designs from the same Jekyll theme
description: >-
  See how a neighborhood workshop and a trail journal use different layouts, palettes and navigation
  in a single Jekyll build.
author: Jackal maintainers
tags:
  - Examples
  - design
reading_time: true
cover_fit: contain
cover:
  - src: /assets/example/maple-makers-preview.jpg
    alt: The Maple Makers site
    caption: Maple Makers shares workshop dates and membership details.
  - src: /assets/example/trail-ledger-preview.jpg
    alt: The Trail Ledger site
    caption: Trail Ledger keeps route notes and field guides together.
---

A first-time visitor to [Maple Makers]({{ '/examples/community/' | relative_url }})
wants to know whether they can walk in on Saturday. Someone opening
[Trail Ledger]({{ '/examples/product/' | relative_url }}) on a phone at a
trailhead needs a file they can take offline. We built both pages in the
same Jekyll site. Start with the action each visitor came to take and
the differences in the two designs start to make sense.

## Put the next step in the headline area

Maple Makers has a weekly rhythm. The first button takes people straight
to the calendar and the second explains how to find the shop. The
`home` layout can also show recent posts. We turned those off here so
a visitor can always find the same three sessions in the same place.

Try this shortened version in `index.md`.

```yaml
---
layout: home
title: Maple Makers
show_posts: false
hero:
  title: Make it
  accent: together.
  actions:
    - label: Find a workshop
      url: '#workshops'
      primary: true
sections:
  - type: cards
    id: workshops
    title: What’s on at the shop
    items:
      - title: Open studio
        description: Drop in on Saturday from 10 am to 4 pm.
---
```

The button and the section share one small detail. The `#workshops`
fragment points to the section's `id`. Visitors can bookmark that
part of the page, even if the heading changes next month.

## Let the product speak for itself

Trail Ledger uses the `product` layout. The illustration sets the scene,
then a short sample lets readers inspect the file before downloading it.
The template is a plain Markdown file without front matter, so Jekyll
copies it to the published site as it is.

| Decision | Maple Makers | Trail Ledger |
| --- | --- | --- |
| First action | Find a workshop | Get the template |
| Main section | Weekly schedule | Journal features |
| Extra detail | Three steps for a first visit | A preview of the file |
| Common question | Can I borrow tools? | Can I write offline? |

The download block lives in an
[include](https://github.com/LizardByte/jackal/blob/master/example/_includes/field-note.html).
Adding it to the list of sections puts it between the feature cards and
the FAQ. The layout stays in the theme.

```yaml
sections:
  - type: custom
    id: download
    template: field-note.html
```

## Give each page its own palette

Both sites use the same header and footer. The `product` settings on
each page choose a local logo, a home link and a stylesheet. Set these
once under `jackal.product` in `_config.yml` if the whole site shares a brand.

```yaml
product:
  name: Trail Ledger
  logo: /assets/example/trail.svg
  url: /examples/product/
  brand_styles: /assets/example/trail-ledger.css
```

For Trail Ledger we sampled the green of the trees and paired it with a
paper background. The two values in each `light-dark()` declaration give
the reader a choice. Try the theme button in the header, then compare
the two sites again.

```css
:root {
  --jackal-paper: light-dark(#f3f5ec, #171d16);
  --jackal-accent: light-dark(#1c624d, #a8d7b5);
  --jackal-button: var(--jackal-accent);
}
```

{% include jackal/admonition.html type="note" title="Keep the useful defaults" body="Both pages inherit the theme switcher and LizardByte links. Each project can change its main navigation without repeating the footer in each file." %}

## Start with the closest example

Open the [workshop source](https://github.com/LizardByte/jackal/blob/master/example/examples/community.md)
for a calendar, numbered steps and membership questions. Use the
[journal source](https://github.com/LizardByte/jackal/blob/master/example/examples/product.md)
for a product with a download. Copy the assets you reference, then
[preview your site]({{ '/getting-started/' | relative_url }}) at a phone
width and follow the first button all the way to its destination.
