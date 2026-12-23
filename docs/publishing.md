# Publishing and migration

## Publishing routes

Create the routes your site needs. The front matter can contain just a layout and
permalink, plus a title for HTML pages. See the working files in the [example site](../example).

| File                | Layout         | Permalink            | Configuration                         |
| ------------------- | -------------- | -------------------- | ------------------------------------- |
| `feed.xml`          | `feed`         | `/feed.xml`          | `jackal.feed: /feed.xml`              |
| `sitemap.xml`       | `sitemap`      | `/sitemap.xml`       | Set the site's `url` and `baseurl`.   |
| `search-index.json` | `search-index` | `/search-index.json` | `jackal.search_index` for custom URLs |
| `search.html`       | `search`       | `/search/`           | `jackal.search: /search/`             |
| `tags.html`         | `tags`         | `/tags/`             | `jackal.tags: /tags/`                 |
| `404.html`          | `404`          | `/404.html`          | Excluded from search and sitemap      |

The `404` layout accepts an optional `image` URL or site-relative path and
`image_alt` in front matter. The image is decorative by default. Jackal hides
GIFs when the visitor prefers reduced motion.

Set `site.url` to the public origin. URLs in metadata, the feed, and the sitemap
include `baseurl`. `jackal.feed` adds the feed discovery link to the head.
Add a link to search in your navigation if you publish it. Search covers titled
pages and posts, including their text and tags. Set `search: false` to exclude
a page from search, or `noindex: true` to exclude it from search and the sitemap.
Use `sitemap: false` to exclude a page from the sitemap alone.

Jackal adds a clear button to `<input type="search">` fields. Clicking it or
pressing Escape clears the value and sends a bubbling `input` event. Listen for
an empty value to restore the unfiltered results. For a custom control, add
`data-no-clear` to the input to opt out.

The index skips search pages and secondary blog listings. It includes hero,
introduction and section text. For pages that loop over a data file, set
`search_data: products` to include the name, title, category, tagline and
description of each entry in `_data/products.yml`. Set `search_text` to replace
the page body in the index when a custom template needs a plain-text summary.

When migrating an existing blog, keep its `url`, `baseurl`, `timezone`, post permalinks, and
`/feed.xml` route. The feed publishes the latest 20 posts with their titles,
original publication dates, and canonical URLs as both links and GUIDs.
Use `jackal.feed_description` and `jackal.feed_excerpt_length` to customize
the feed description and the number of words in each entry's summary.

The `blog` layout lists one post per row with an optional thumbnail on the right.
It falls back to the first cover image. Set a post's `description` to choose the
preview text. Otherwise Jackal uses the excerpt, skips introductory headings
and callout markers, and previews the first two items of a leading list.
`excerpt_length` defaults to 32 words, with a 220-character cap.

Thumbnails open the article. Choose which details appear on blog rows and
post cards in the site configuration. These are the defaults.

```yaml
jackal:
  date_format: "%d %b %Y"
  blog:
    show_authors: false
    show_reading_time: false
    show_subtitle: false
    show_read_more: false
    show_excerpt: true
    show_tags: true
```

Set `last_updated` or `last-updated` on a post for a second date. Article
reading time remains independent of listing preferences. The top-level
`date_format`, `feed_show_excerpt` and `feed_show_tags` settings are fallbacks.

For pagination, enable `jekyll-paginate` under `plugins` and put the blog layout
in `blog/index.html`. The example uses `paginate: 10` and
`paginate_path: /blog/page:num/` in `_config.yml`. Adjust `paginate` to change
the number of posts on each page. Without the plugin all posts remain accessible.

## Posts and appearance

```yaml
layout: post
title: Field notes
description: Photos and notes from the first workshop.
cover: /assets/workshop.jpg
cover_alt: An overhead view of the workshop table.
thumbnail: /assets/workshop-thumbnail.jpg
tags: [events, workshops]
reading_time: true
authors:
  - name: Erin Lee
    avatar: /assets/erin.jpg
  - name: Taylor Green
    github: taylorgreen
github_repository: owner/repo
github_badges: [stars, issues]
share: true
```

Use `author` for a single author or `authors` for a list. Author names can be
keys in `_data/authors.yml`. Profiles accept `name`, `avatar`, `url`, and
`github`. Jackal uses the GitHub avatar when a profile sets `github` and omits
`avatar`. GitHub badges support stars, forks, open issues, license, and the
owner's follower count.

Post tags link to the configured tag archive. Posts link to adjacent posts.
Open Graph and Twitter cards use the page title and description by default.
Use `share_title`, `share_description`, and `share_image` to override them, or
`jackal.share_image` for a site-wide fallback image. A post cover also works as a
share image.

The tag archive groups names without regard to capitalization or surrounding
whitespace. Post links use the lowercase form of the tag. The original case
of each tag remains a valid bookmark. Counts include each post once, even
if it has two variants of a tag. Dates use `jackal.date_format` or `date_format`.

The theme control uses monitor, sun, and moon icons for System, Light, and Dark.
One button cycles through all three modes. Set `jackal.code.light` and `jackal.code.dark` independently to
`default`, `ayu`, or `slate`. A page can override either under `code`.

## Covers and screenshot galleries

Set `cover` to a path or URL on a page or post to place a full-width image below
the main navigation. The legacy `cover-img` field also works. Supply a list of
paths or image records for a carousel with previous and next buttons, keyboard
navigation and touch scrolling. The first image becomes the social preview
unless you set a separate share image.

```yaml
cover:
  - src: /assets/ridge.jpg
    alt: Morning light over the ridge
    caption: Looking east from the first rest stop.
  - src: /assets/creek.jpg
    alt: The creek below the bridge
```

Use `cover_alt` and `cover_caption` for a single path. Each caption overlays
the bottom of its image and moves with it, including when scrolling by touch.
Keep captions short so they fit beside the controls on small screens.
Provide separate alternative text for the image. A legacy `cover-img` list
can still use entries like `- /assets/ridge.jpg: View from the pass`.

The default crops the artwork to fill the banner. Set `cover_fit: contain`
to show a whole graphic or logo.

Multiple covers advance every five seconds and loop back to the first image.
Set `cover_interval` in front matter or `jackal.cover_interval` in site settings
to change the delay in seconds. Use `0` for manual navigation only. Readers
can pause and resume the slideshow. Hovering over the image suspends the timer,
as does scrolling it out of view or switching tabs. The slideshow starts
paused for readers who prefer reduced motion and pauses on keyboard focus.

For artwork loaded by JavaScript, set `dynamic_cover: true` and append image elements to
`[data-jackal-cover] [data-carousel-track]`. An empty track stays hidden,
and controls appear only when there are multiple images.

Enable `lightbox: true` in page front matter to turn a `gallery` section into
thumbnails. To add a gallery inside an article, use the same option and include
the gallery directly.

```liquid
{% include jackal/gallery.html items=page.screenshots label="Screenshots" %}
```

Each item has a `src` and descriptive `alt`. Add `thumbnail`, `caption` or
`dark_src` when needed. For a gallery populated at runtime, wrap thumbnail
links in a container with `class="jackal-gallery" data-jackal-gallery="Screenshots"`.
Each direct child is an anchor linking to the full-size image and containing
an image with alt text. Add `data-caption` to the anchor for an optional caption.
The links work without JavaScript. See the [working example](../example/getting-started.md).

Add a `carousel` section to a home or product layout to let readers browse
screenshots. Use the same `src`, `alt`, `caption`, `width`, `height`, and
optional `dark_src` fields as a gallery. A section carousel is manual by default.
Add `interval: 5` to the section to rotate every five seconds. The full-size
screenshot viewer always stays manual. Without JavaScript, all images appear in a list.
See the [examples gallery configuration](../example/examples/index.md).

## Page introductions and reader tools

The `page` and `catalog` layouts accept an optional `intro` block. The header
falls back to the page title, description and subtitle. The catalog layout also
supports the `before_content` and `after_content` include lists.

```yaml
intro:
  eyebrow: Getting started
  title: Choose your platform
  description: Follow the instructions for your device.
  actions:
    - label: View releases
      url: /releases/
      primary: true
scripts:
  - src: /assets/install.js
    type: module
```

### Icons

Use `jackal/icon.html` next to a visible label. The [catalog](../example/catalog/index.html)
uses both libraries. Jackal loads the pinned library from jsDelivr only on
pages that use it. Lucide icons in HTML templates are ready to clone.

```liquid
{% include jackal/icon.html name="git-fork" %} Forks
{% include jackal/icon.html library="fontawesome" name="star" style="regular" %} Stars
```

Choose `lucide` (the default) or `fontawesome` with `jackal.icon_library` in
`_config.yml` or `icon_library` in page front matter. Intro and action icons
accept the same option. Use names from the selected library. Font Awesome
Free supports `solid` (default), `regular` and `brands` where available.
Setting a library also enables notice icons. A custom `jackal.icon_include`
still takes precedence unless the include explicitly selects a library.

### Asset URLs

Jackal adds a build timestamp to local stylesheet and platform icon URLs.
Remote styles and URLs with a query string or fragment keep their original URLs.

Classic scripts are deferred by default. Use `type: module` for ES modules.

Use these includes in a Markdown page with `page.platforms` set to a list
of `name` and Markdown `content` pairs in front matter.

```liquid
{% include jackal/tabs.html tabs=page.platforms label="Platform" %}
{% include jackal/admonition.html type="note" title="Before installing" body="Save your work." %}
```

Groups with matching tab names in the same order stay synchronized. Use the
arrow keys, Home or End to switch tabs. Pass `index=0` to show the first
entry when each tab contains a list of Markdown strings. The script only loads
on pages with tabs. All panel content remains readable without JavaScript.

## Optional integrations

- Set `jackal.giscus` with `repo`, `repo_id`, `category`, and `category_id`
  from the [Giscus configuration generator](https://giscus.app/). Enable
  `comments: true` on a page or post. Use `mapping: specific` with `term` to
  retain a known discussion mapping when changing a page's URL.
- Set `jackal.analytics` to a GA4 measurement ID. Jackal loads it in production
  builds. For previews, use a config override with `jackal.analytics: false`.
- Set `jackal.social` to footer links with `label`, `url`, and an optional
  `icon`. Jackal includes Bluesky, Discord, Facebook, GitHub, Instagram, LinkedIn,
  Mastodon, Patreon, Reddit, RSS, X, and YouTube icons. Use a lowercase icon name
  when the visible label differs from the platform name. Set `jackal.share: true`
  for post sharing links site-wide, with `share: false` for individual posts.
  Choose `bluesky`, `linkedin`, `email`, `facebook`, `reddit`, or `x` in
  `jackal.share_platforms` or a page's `share_platforms` list.
- Set `jackal.edit_url` to the repository's edit URL up to the branch name.
  Jackal appends the source file's path.
- Set `mathjax: true` on pages using TeX math. MathJax loads on those pages.
- Set `affiliate_products` on a page to a list of `name` and `url` pairs.
  Jackal shows a disclosure and marks links as sponsored. Customize the
  disclosure with `jackal.affiliate_disclosure`.

## Moving a Beautiful Jekyll Next site

Jackal accepts existing front matter for `cover-img`, `thumbnail-img`,
`share-title`, `share-description`, `share-img`, `gh-repo`, `gh-badge`, and
`readtime`. It also accepts `full-width`, `before-content`, `after-content`,
`head-extra`, `footer-extra`, `css`, `js`, `ext-css`, and `ext-js` on an
individual page. The modern hook names use underscores. Put hook files in the
site's `_includes` directory and specify their filenames as a list.

Asset lists accept URL strings or mappings with `href` for styles, `src` for
scripts, and optional `integrity` and `crossorigin` fields. `sri` is accepted as
an alias for `integrity`. Dependencies in `ext-js` load before the page's
`js` and `scripts` files.

Use `layout: page` with `full_width: true` for a wide page with content hooks,
or `layout: catalog` for a data browser. Migrate existing markup to Jackal's
`jackal-grid`, `jackal-card`, `jackal-table-wrap`, `jackal-table`, `jackal-input`,
and `button` styles. The [release catalog example](../example/catalog/index.html)
shows a responsive table and filter built with Jackal styles and a small
plain JavaScript file. Use asset lists for page-specific CSS or behavior.
