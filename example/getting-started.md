---
layout: page
title: Getting started
description: Build a small Jackal site with Jekyll and Bundler.
permalink: /getting-started/
lightbox: true
screenshots:
  - src: /assets/example/maple-makers-preview.jpg
    alt: Maple Makers community homepage
    caption: A community site with links to workshops and membership.
  - src: /assets/example/trail-ledger-preview.jpg
    alt: Trail Ledger product homepage
    caption: A product site with features and frequently asked questions.
---

## Add the theme

Select the theme in your `_config.yml` and give the site a title.

```yaml
theme: jekyll-theme-jackal
title: My project
description: News and resources for my project.
```

## Create a homepage

Create `index.md` with the `home` layout and a short introduction.

```yaml
---
layout: home
title: My project
hero:
  title: Welcome to my project
  description: Read the latest updates and learn how to get involved.
---
```

Use the [Jackal build workflow](https://github.com/LizardByte/jackal/blob/master/docs/build-and-preview.md)
to build your site in CI. For a local build, run `bundle install` in a Jackal
checkout and serve the site with `bundle exec jekyll serve --source /path/to/site`.

## Make it your own

Use the [examples gallery]({{ '/examples/' | relative_url }}) to choose a layout.
The [Jackal README](https://github.com/LizardByte/jackal#configure-a-site)
describes how to configure a logo, navigation, styles, and links to a parent site.

{% include jackal/gallery.html items=page.screenshots label="Example layouts" %}
