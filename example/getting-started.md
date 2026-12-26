---
layout: page
title: Getting started
description: Build a small Jackal site with Jekyll and Bundler.
permalink: /getting-started/
lightbox: true
build_modes:
  - name: Local preview
    content: "Run `bundle exec jekyll serve` to preview your changes."
  - name: Static output
    content: "Run `bundle exec jekyll build` to generate the site in `_site`."
---

## Start with a local preview

With Ruby and Bundler installed, try the site you’re reading. Run these
commands in a terminal, then open the address Jekyll prints.

```sh
git clone https://github.com/LizardByte/jackal.git
cd jackal
bundle install
bundle exec jekyll serve --source example --config example/_config.yml
```

Change the headline in `example/index.md` and refresh the page. Try one
of the [example layouts](#make-it-your-own) when you’re ready to change
the design.

## Add Jackal to your own site

In a separate site directory, create a `Gemfile`. Replace `YOUR_THEME_REF`
with the [Jackal commit](https://github.com/LizardByte/jackal/commits/master/)
you want to use, then run `bundle install`.

```ruby
source "https://rubygems.org"
gem "jekyll-theme-jackal", git: "https://github.com/LizardByte/jackal.git", ref: "YOUR_THEME_REF"
gem "bigdecimal", "4.1.4"
```

Select the theme in `_config.yml` and give your site a title.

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

## Make it your own

Use the [examples gallery]({{ '/examples/' | relative_url }}) to choose a layout.
The [Jackal README](https://github.com/LizardByte/jackal#configure-a-site)
describes how to configure a logo, navigation, styles, and links to a parent site.

{% include jackal/gallery.html items=site.data.demos label="Example layouts" %}

## Let readers share posts

Add this to `_config.yml` to show all six sharing links at the end of each post.
See them in the [Markdown showcase]({{ '/blog/markdown-showcase/' | relative_url }}).

```yaml
jackal:
  share: true
```

To offer fewer choices, list the platforms under `jackal.share_platforms`.
To hide the links on one post, set `share: false` in its front matter.

## Build the site

Run the command for your chosen build mode in the same directory as your site’s `Gemfile`.

{% include jackal/tabs.html tabs=page.build_modes label="Build mode" %}

{% include jackal/admonition.html type="tip" body="Restart the preview server after editing `_config.yml`." %}

## Publish on GitHub Pages

Select **GitHub Actions** as the publishing source in the repository's
Pages settings. Follow the [Jackal build workflow](https://github.com/LizardByte/jackal/blob/master/docs/build-and-preview.md)
to preview a pull request and deploy the site. Check the navigation, images
and feed under the same base path you plan to publish.
