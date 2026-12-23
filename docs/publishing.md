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

Set `jackal.search_mode: overlay` alongside `jackal.search: /search/` to open
ordinary links to the search route in a dialog. Results appear after you
pause typing for 200 ms. The index loads on the first search. Clearing the
field removes the results.

Typing preserves the current URL and any active filters. Click **Search** or
press Enter to open the configured search page with the query in `?q=`.
Modified clicks, direct URLs and links with a query string also open that page.
Scroll through the results without moving the page underneath. Press Escape,
click the backdrop or use the **×** in the top corner to close the dialog.
Reopening it restores the query and results. The **×** inside the field
clears the query and keeps the dialog open.

![Live results in the search dialog](search-overlay.png)

Jackal adds a clear button to `<input type="search">` fields. Clicking it
clears the value and sends a bubbling `input` event. On the standalone search
page and in other filters, Escape does the same. Listen for an empty value to
restore the unfiltered results. For a custom control, add `data-no-clear` to
the input to opt out.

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
`jackal.blog.excerpt_length` defaults to 32 words, with a 220-character cap.

Thumbnails open the article. Choose which details appear on blog rows and
post cards in the site configuration. These are the defaults.

```yaml
jackal:
  date_format: "%d %b %Y"
  blog:
    excerpt_length: 32
    show_authors: false
    show_reading_time: false
    show_subtitle: false
    show_read_more: false
    show_excerpt: true
    show_tags: true
```

Set `last_updated` on a post for a second date. Use `reading_time: true`
on the post to show its reading time independently of listing preferences.

For pagination, enable `jekyll-paginate` under `plugins` and put the blog layout
in `blog/index.html`. The example uses `paginate: 10` and
`paginate_path: /blog/page:num/` in `_config.yml`. Adjust `paginate` to change
the number of posts on each page. Without the plugin all posts remain accessible.

## Standalone pages and navigation

Use `layout: minimal` for a [standalone page](navigation/minimal.png).
It keeps the normal page content, head, styles and scripts with a simple
home link in place of the navigation and full footer.

On desktop, the [expanded navbar](navigation/expanded.png) stays at the top
and [shrinks as you scroll](navigation/compact.png). The theme button cycles
through System, Light and Dark. These are the defaults in `_config.yml`.

```yaml
jackal:
  pin_navbar: true
  compact_on_scroll: true
  theme_switcher:
    enabled: true
    style: button
```

Set `pin_navbar: false` to let the navbar scroll away with the page.
Set `compact_on_scroll: false` to keep it at full height. Pinning starts
after the theme script measures the navbar. If the script is unavailable,
the navbar scrolls with the page so linked headings stay visible. On mobile
the navbar always scrolls with the page and keeps its normal height.

For a [theme dropdown](navigation/dropdown.png), set `theme_switcher.style`
to `dropdown`. Set `theme_switcher.enabled` to `false` to hide the control.

Use `navbar_extra: [language-switcher.html]` under `jackal` or in page front
matter to add header actions from includes. Set `title_separator: " | "` under
`jackal` to customize the separator, or `append_site_title: false` to use only
the page title. Landing pages already have independent titles.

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
`avatar`. The `github_badges` list accepts `stars`, `forks`, `watchers`,
`issues`, `license`, and `follow` for the owner's follower count.

Post tags link to the configured tag archive. Posts link to adjacent posts.
Open Graph and Twitter cards use the page title and description by default.
Use `share_title` and `share_description` to override the text. For the image,
Jackal checks the page's `share_image`, then `cover`, then `thumbnail`, and
finally the site-wide `jackal.share_image`. For a list, Jackal uses the first
path or the first record's `src`. An empty `thumbnail` hides the listing image.
Posts without descriptions use the same bounded summary in listings, search
snippets, RSS, and social previews.

Posts using custom layouts still publish article timestamps. Each author
can provide a `twitter` handle. Set `twitter_creator` on a page to override it
or `jackal.twitter_creator` as a fallback. Use `jackal.keywords` (a list) and
`jackal.theme_color` (a quoted CSS color) for the default metadata. Pages
can override these with `keywords` and `theme_color`.

The tag archive groups names without regard to capitalization or surrounding
whitespace. Post links use the lowercase form of the tag. The original case
of each tag remains a valid bookmark. Counts include each post once, even
if it has two variants of a tag. Dates use `jackal.date_format`.

The theme control uses monitor, sun, and moon icons for System, Light, and Dark.
One button cycles through all three modes.

## Syntax highlighting

Set `jackal.code.light` and `jackal.code.dark` independently in `_config.yml`.
The built-in choices are `default`, `ayu`, `slate`, `paper`, `midnight`,
`contrast-light`, and `contrast-dark`. Unknown names fall back to `default`,
which follows the site palette.

The gem also includes [79 Pygments styles](../_data/jackal/code_themes.yml).
Use the full name, including the `pygments/` or `pygments-styles/` prefix.

```yaml
jackal:
  code:
    light: pygments-styles/ayu-light
    dark: pygments-styles/ayu-dark
```

| Ayu Light | Ayu Dark |
| --- | --- |
| ![C++ code in Ayu Light](syntax/ayu-light.png) | ![C++ code in Ayu Dark](syntax/ayu-dark.png) |

Override either mode in a page or post's front matter. With the site settings
above, this page keeps Ayu Light and uses black and white in dark mode.

```yaml
---
code:
  dark: pygments/bw
---
```

Jekyll inlines only the selected Pygments styles on pages with highlighted
blocks. Selecting the same style twice emits it once. Styles without a base
text color use dark text on their light backgrounds. Site and page stylesheets
load afterward, so a rule like `.highlight .mf` can override numeric literals.

Jackal adapts the [Pygments styles from Beautiful Jekyll Next](https://github.com/LizardByte/beautiful-jekyll-next/tree/8de303e7982859cef0fba8f3f32a81ef009aedd7/_includes/pygment_highlights)
and includes their [license](../_includes/jackal/code-themes/LICENSE).
Some foreground colors differ from the originals to improve contrast.
For example, Vim uses a lighter blue for comments, headings, and prompts on
black. Everforest Light line numbers inherit the code block's text color.

## Covers and screenshot galleries

Set `cover` to a path or URL on a page or post to place a full-width image below
the main navigation. Supply a list of paths or image records for a carousel
with previous and next buttons, keyboard navigation and touch scrolling.
The first image also supplies the post thumbnail and social preview. Set
`thumbnail` or `share_image` to override either image independently.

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
Provide separate alternative text for the image.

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

## Close buttons

Use the same **×** as search and the screenshot gallery in your own native
dialogs. With `dialog=true`, the include renders a `<form method="dialog">`,
so place it outside other forms. The optional `label` sets the accessible
name and tooltip and defaults to `Close`.

```liquid
<dialog id="details" closedby="any" aria-labelledby="details-title">
  <div class="jackal-dialog-heading">
    <h2 id="details-title">Issue details</h2>
    {% include jackal/close-button.html dialog=true label="Close issue details" %}
  </div>
  <p>Details go here.</p>
</dialog>
```

Open the dialog with `showModal()`. Set `closedby="any"` to also dismiss it
by clicking the backdrop. Jackal handles backdrop clicks for browsers that
support native dialogs but lack `closedby`.

For a panel with its own close handler, omit `dialog=true`. The include
renders a plain `type="button"` control. Supply an `id` to connect it to
your script.

```liquid
{% include jackal/close-button.html id="close-player" label="Close player" %}
```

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
  For [self-hosted Giscus](https://github.com/giscus/giscus/blob/main/SELF-HOSTING.md),
  set `hostname` to the HTTPS host without its scheme. Set `lazy_loading: false`
  to load immediately.
  - Use `theme` for a Giscus theme name, a full stylesheet URL, or a path on
    the Giscus host such as `/themes/dark.css`. Jackal passes it through unchanged.
  - For a stylesheet on your Jekyll site, set `jackal.giscus.theme_path` to
    `/assets/giscus.css` and the top-level `url` to the site's public HTTPS
    origin. Jackal adds `baseurl` automatically. This overrides `theme` only
    when both `theme_path` and `url` are set.
  - If the stylesheet and Giscus have different origins, the stylesheet server
    must allow the Giscus origin via CORS. For the default host, use the
    response header `Access-Control-Allow-Origin: https://giscus.app`.
- For [Utterances](https://utteranc.es/), install the app on a public
  repository with issues enabled. Set `jackal.utterances.repo` to
  `owner/repository` and optionally set `issue_term` (default `pathname`),
  `theme` and `label`. If both services are configured,
  `comments: true` prefers Giscus. Choose `comments: utterances` or
  `comments: giscus` per page, or disable both with `comments: false`.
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

### Analytics providers

Configure only the providers the site uses. The existing GA4 setting is
optional. If a tag manager container already loads GA4, omit the separate
measurement ID to avoid counting visits twice.

```yaml
jackal:
  gtm: GTM-EXAMPLE
  cloudflare_analytics: "your-32-character-beacon-token"
  matomo:
    uri: https://stats.example.org/analytics/
    site_id: 1
```

Use the [Cloudflare beacon token](https://developers.cloudflare.com/web-analytics/faq/),
[Tag Manager container ID](https://developers.google.com/tag-platform/tag-manager/web)
or [Matomo site ID](https://developer.matomo.org/guides/tracking-javascript-guide).
Only production builds include the loader. Set `jackal.analytics: false`
to disable every provider or `analytics: false` on a single page. For a
migration, move the selected provider settings under `jackal` explicitly.

## Moving a Beautiful Jekyll Next site

### 1. Preserve the public addresses

Build the existing site once and keep the output outside the source tree.
Save a list of the public pages, redirects, feeds, downloads and generated
data endpoints. Record the title, canonical URL, summary and share image
for a representative release post. Check an existing tag bookmark with
its original spelling and capitalization.

Start a parallel config such as `_config_jackal.yml`. Copy the site's
`url`, `baseurl`, `timezone`, `permalink`, collections, defaults, plugins,
exclusions and pagination paths. Keep its current publishing workflow
until the preview works. Replace the old theme declaration with
`theme: jekyll-theme-jackal` in this config.

### 2. Map the site settings

| Beautiful Jekyll Next setting | Jackal destination |
| --- | --- |
| `navbar-links` | `jackal.nav` entries with `label` and `url`. Use `items` for a dropdown. |
| `avatar`, `title-img` | `jackal.product.logo` and `jackal.product.logo_size`. Keep artwork in the site. |
| `social-network-links` | `jackal.social` entries with a label, full URL and optional icon. |
| `share-links-active` | `jackal.share` and a list in `jackal.share_platforms`. |
| `site-css`, `site-js` | `jackal.styles`, `jackal.scripts` |
| `date_format` | `jackal.date_format` |
| `feed_show_excerpt`, `feed_show_tags` | `jackal.blog.show_excerpt`, `jackal.blog.show_tags` |
| `excerpt_length` | `jackal.blog.excerpt_length` and `jackal.feed_excerpt_length` |
| `rss-description`, `gtag` | `jackal.feed_description`, `jackal.analytics` |
| `giscus` | `jackal.giscus` with `repo`, `repo_id`, `category_id`, `reactions_enabled` and `input_position` |
| `edit_page_button` | `jackal.edit_url` pointing to the repository edit URL up to the branch and site directory. |

Review the [optional integrations](#optional-integrations) before enabling
third-party services.

For example, a project at `https://example.org/tool/` can use the following
configuration. Replace the addresses and artwork with the site's own.

```yaml
theme: jekyll-theme-jackal
title: Tool
url: https://example.org
baseurl: /tool
jackal:
  product:
    logo: /assets/mark.svg
  umbrella:
    url: https://example.org/
  nav:
    - label: Documentation
      url: /docs/
    - label: Support
      url: /support/
      scope: umbrella
```

Documentation resolves to `/tool/docs/` and Support to `/support/`. In
templates, pass project paths through `relative_url` once. Use
`absolute_url` for canonical and share URLs. Load a shared profile before
the site config to reuse organization settings. Each site can override
its own palette, logo and navigation. A later YAML list replaces the
earlier list in full.

### 3. Port layouts and content

Keep release templates that add project-specific content and set their
parent to `layout: post`. Check site-owned files named like theme layouts
or includes, since Jekyll gives local overrides priority. Move site-specific
extensions to hooks where possible. Copy the route stubs from the
[publishing routes table](#publishing-routes) only for features you use.

Convert these settings in front matter, site defaults, and any generators
that write pages. Jackal ignores the old keys.

| Beautiful Jekyll Next | Jackal |
| --- | --- |
| `cover-img` | `cover` with paths or [image records](#covers-and-screenshot-galleries) |
| `thumbnail-img`, `share-img` | `thumbnail`, `share_image` |
| `share-title`, `share-description` | `share_title`, `share_description` |
| `gh-repo`, `gh-badge` | `github_repository`, `github_badges` (use [badge names](#posts-and-appearance) such as `stars`) |
| `readtime`, `last-updated`, `full-width` | `reading_time`, `last_updated`, `full_width` |
| `before-content`, `after-content` | `before_content`, `after_content` |
| `head-extra`, `footer-extra` | `head_extra`, `footer_extra` |
| `ext-css` and `css` | One ordered `styles` list |
| `ext-js` and `js` | One ordered `scripts` list |

Convert path-to-caption pairs to records with `src` and `caption`. Omit
image overrides that match the first cover. Put hook files in the site's
`_includes` directory and specify their filenames as a list.

List dependencies before the files that use them. Supply URL strings or
records with `href` for styles and `src` for scripts. Rename `sri` to
`integrity` and preserve any `crossorigin` value. Put site-wide assets under
`jackal.styles` and `jackal.scripts`.

Use `layout: page` with `full_width: true` for a wide page with content hooks,
or `layout: catalog` for a data browser. Migrate existing markup to Jackal's
`jackal-grid`, `jackal-card`, `jackal-table-wrap`, `jackal-table`, `jackal-input`,
and `button` styles. The [release catalog example](../example/catalog/index.html)
shows a responsive table and filter built with Jackal styles and a small
plain JavaScript file. Use asset lists for page-specific CSS or behavior.

### 4. Test the staged site and switch publishing

Run the following from a checkout of the Jackal revision you intend to pin.
Adjust the site path. Jackal owns the Ruby bundle, so the consumer can
use it without maintaining a second set of gem versions.

```sh
bundle install
bundle exec jekyll serve --source ../tool --config ../tool/_config_jackal.yml
```

- Compare the old and new route lists. Try a deep link, the 404 page,
  one redirected URL and a downloaded file under the real project path.
- Inspect the RSS feed, sitemap and search index. Confirm that an article
  appears only once, search finds its text and the links include the base path.
- Check a release with a heading first, a post without a cover, the last
  blog page and a tag with mixed capitalization. Inspect the generated
  metadata as well as the visible page.
- Try both color modes, keyboard navigation, mobile widths and a browser
  with reduced motion. Check that a project can load its own assets even
  when the parent site's assets are unavailable.
- Follow [Build and preview](build-and-preview.md) to pin the build and
  preview-comment workflows to the same revision. Use that workflow's
  rendered artifact to check generated catalogs and deployment paths.
- Switch the Pages source to GitHub Actions at cutover. Verify the published
  site before retiring a shared workflow. Migrate every caller first.
  Keep the previous deployment revision and Pages source setting available
  in case you need to roll back.
