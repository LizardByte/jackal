---
layout: product
title: Trail Ledger
description: A field journal you can keep in any text editor. Download a Markdown template or read a sample entry.
permalink: /examples/product/
product:
  name: Trail Ledger
  logo: /assets/example/trail.svg
  url: /examples/product/
  brand_styles: /assets/example/trail-ledger.css
  nav:
    - label: The journal
      url: '#features'
    - label: Field notes
      url: /blog/markdown-showcase/
    - label: FAQ
      url: '#faq'
    - label: Jackal examples
      url: /examples/
  footer:
    tagline: A field journal built with Jackal.
    action:
      label: View page source
      url: https://github.com/LizardByte/jackal/blob/master/example/examples/product.md
hero:
  eyebrow: A pocket field journal
  title: Take a hike.
  accent: Keep a story.
  description: >-
    Remember where the creek bends and the first wildflowers bloom. Start a trail journal with a
    simple Markdown template.
  actions:
    - label: Get the template
      url: '#download'
      primary: true
    - label: Read an entry
      url: /blog/markdown-showcase/
  image:
    src: /assets/example/ridge.svg
    alt: A winding creek leads through pines and a cabin to the snow-capped ridge at sunrise.
    width: 640
    height: 510
    presentation: bare
sections:
  - type: cards
    id: features
    title: From trailhead to notebook
    items:
      - title: Map the day
        description: Give each walk a date and a name. Add the distance, the starting point and where you turned back.
      - title: Notice the small things
        description: >-
          Record what you heard in the trees or sketch a landmark. Link photos from the same folder
          as your note.
      - title: Find your way back
        description: Search your notes for “bluebells” or “river crossing” when you’re choosing a route for next spring.
  - type: custom
    id: download
    template: field-note.html
  - type: faq
    id: faq
    title: Before you set out
    items:
      - question: What do I need to open the file?
        answer: >-
          Any plain text editor will work. Open the file in a Markdown reader to see the headings,
          lists and route table.
      - question: Can I write offline?
        answer: >-
          Yes. Save the template on your phone before you leave. Each entry is a file on your device,
          so you can write without a connection.
      - question: How do I keep more than one entry?
        answer: >-
          Make a fresh copy for each hike. Start the filename with the date, like
          `2026-01-02-creek-loop.md`, to sort walks in order.
---
