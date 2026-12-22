---
layout: home
title: Examples
show_posts: false
hero:
  title: One theme.
  accent: Different sites.
  description: Explore sample sites and see how Jackal handles Markdown, blog posts, and structured data.
sections:
  - type: cards
    id: sample-sites
    title: Sample sites
    items:
      - title: Maple Makers
        description: A fictional community homepage with workshops, membership details, and its own navigation.
        actions:
          - label: Visit the community example
            url: /examples/community/
      - title: Trail Ledger
        description: A fictional product site built with feature cards, a callout, and an expandable FAQ.
        actions:
          - label: Visit the product example
            url: /examples/product/
  - type: cards
    title: Project site examples
    items:
      - title: Sunshine
        logo: https://sunshine.lizardbyte.dev/assets/sunshine.svg
        description: A device illustration, a download grid, and a light and dark screenshot.
        actions:
          - label: Explore Sunshine
            url: /sunshine/
      - title: Themerr
        logo: https://themerr.lizardbyte.dev/assets/themerr-icon.png
        description: A centered hero, an installation guide, and custom colors that default to dark mode.
        actions:
          - label: Explore Themerr
            url: /themerr/
      - title: Koko
        logo: https://koko.lizardbyte.dev/assets/koko.svg
        description: An illustrated hero, media categories, and a development panel.
        actions:
          - label: Explore Koko
            url: /koko/
  - type: cards
    title: Content examples
    items:
      - title: Markdown showcase
        description: A cover image, two authors, tags, and a sample of everyday Markdown.
        actions:
          - label: Read the Markdown sample
            url: /blog/markdown-showcase/
      - title: Blog index
        description: A paginated list of articles with thumbnails and excerpts.
        actions:
          - label: Browse posts
            url: /blog/
      - title: Release catalog
        description: A filterable table generated from a Jekyll data file, with a JSON view of the same records.
        actions:
          - label: Browse releases
            url: /catalog/
      - title: Publishing
        description: Search, a post tag archive, and a custom 404 page.
        actions:
          - label: Search
            url: /search/
          - label: Browse tags
            url: /tags/
          - label: See the 404 page
            url: /404.html
  - type: carousel
    id: layout-gallery
    interval: 7
    title: Community and product layouts
    items:
      - src: /assets/example/maple-makers-preview.jpg
        alt: The Maple Makers homepage with its workshop and membership links.
        caption: Maple Makers community homepage
        width: 1120
        height: 684
      - src: /assets/example/trail-ledger-preview.jpg
        alt: The Trail Ledger homepage with its hiking journal and feature links.
        caption: Trail Ledger product homepage
        width: 1120
        height: 684
---
