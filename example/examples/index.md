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
      - title: Language selection
        description: A hiking guide with English and French text, including a note count rendered by JavaScript.
        actions:
          - label: Visit the bilingual example
            url: /examples/localization/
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
    title: Product sites
    items:
      - title: Sunshine
        logo: /assets/example/sunshine.svg
        description: A device illustration, a download grid, and a light and dark screenshot.
        actions:
          - label: Visit Sunshine
            url: https://sunshine.lizardbyte.dev/
      - title: Themerr
        logo: /assets/example/themerr-icon.png
        description: A centered hero, an installation guide, and custom colors that default to dark mode.
        actions:
          - label: Visit Themerr
            url: https://themerr.lizardbyte.dev/
      - title: Koko
        logo: /assets/example/koko.svg
        description: An illustrated hero, media categories, and a development panel.
        actions:
          - label: Visit Koko
            url: https://koko.lizardbyte.dev/
  - type: cards
    id: lizardbyte-sites
    title: LizardByte sites
    items:
      - title: LizardByte
        description: An organization homepage with a searchable project directory and a blog for release notes.
        actions:
          - label: Visit LizardByte
            url: https://app.lizardbyte.dev/
      - title: GameDB
        description: A searchable game catalog with rotating cover art and screenshot galleries.
        actions:
          - label: Browse GameDB
            url: https://app.lizardbyte.dev/GameDB/
      - title: Dashboard
        description: Charts and tables for tracking stars, issues, and pull requests across repositories.
        actions:
          - label: View Dashboard
            url: https://app.lizardbyte.dev/dashboard/
      - title: libvirtualhid
        description: A C++ library overview with feature cards and a separate page for its Windows driver.
        actions:
          - label: Visit libvirtualhid
            url: https://app.lizardbyte.dev/libvirtualhid/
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
