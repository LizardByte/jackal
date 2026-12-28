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
| `licenses.md`       | `licenses`     | `/licenses/`         | Optional `_data/licenses.yml`         |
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

## Licenses and attributions

Create [a licenses page](../example/licenses.md) and link to its permalink
from `jackal.footer`. The page works with just this front matter.

```yaml
---
layout: licenses
title: Licenses & Attributions
permalink: /licenses/
---
```

Page content replaces the default introduction. Jackal puts its dependencies
and the site's entries in one alphabetical list. Comment providers appear
when configured for the site.
Jackal lists the pinned Lucide, Font Awesome, and MathJax versions from
[its license data](../_data/jackal/licenses.yml). Renovate updates each version
alongside its [cdnjs tag and integrity hash](../_includes/jackal/cdn.html).
The Font Awesome entry covers the bundled brand icons and optional CDN files.
Its version is the CDN release. Jackal uses the running Jekyll version for
the Jekyll entry.

Add site dependencies to [`_data/licenses.yml`](../example/_data/licenses.yml)
as a mapping keyed by dependency ID. For example, a site that enables pagination
can credit the plugin it uses.

```yaml
---
jekyll-paginate:
  name: Jekyll Paginate
  url: https://github.com/jekyll/jekyll-paginate
  license: MIT
```

Each entry accepts an optional quoted `version` and `license_url`. Local URLs
respect `baseurl`. The layout skips IDs already in [Jackal's catalog](../_data/jackal/licenses.yml)
so an old site entry cannot replace a theme version. Remove those entries and
their Renovate annotations when migrating.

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

The bundled [Pygments](https://pygments.org/docs/styles/) and
[Pygments Styles](https://pygments-styles.org/) collections have separate terms.
Jackal includes their [license notices](../_includes/jackal/code-themes/LICENSE).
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
uses both libraries. Jackal loads each library from cdnjs only on pages
that use it. Lucide icons in HTML templates are ready to clone.

Keep the cdnjs URL and `integrity` attribute together in each icon or MathJax
tag. Renovate's HTML manager updates both when the library version changes.
Run `ruby script/verify-cdn.rb` to check the hashes against the published files.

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
  when the visible label differs from the platform name. Footer navigation
  stays centered with or without the edit link. Social links are centered
  on a separate row.
- Set `jackal.share: true` to show sharing links on posts. By default, Jackal
  shows all six platforms in order — `bluesky`, `facebook`, `linkedin`, `reddit`,
  `x` and `email`. Set `jackal.share_platforms` to choose a subset or a
  different order. A post can override the list with `share_platforms` or
  disable sharing with `share: false`.
- Set `jackal.edit_url` to the repository's edit URL up to the branch name.
  Jackal appends the source file's path.
- Set `mathjax: true` on pages using TeX math. MathJax loads on those pages.
- Set `affiliate_products` on a page to a list of `name` and `url` pairs.
  Jackal shows a disclosure and marks links as sponsored. Customize the
  disclosure with `jackal.affiliate_disclosure`.

### Crowdin language picker

Jackal styles the bottom-left language picker from
[shared-web](https://github.com/LizardByte/shared-web/tree/master/examples/jekyll)
using the site's surface, border, text and accent colors. It follows the
theme switcher, including on landing pages.

For a LizardByte site, load the shared-web bundle before the site's initializer.
Use a published version in place of `latest` to pin the bundle.

```yaml
jackal:
  scripts:
    - https://cdn.jsdelivr.net/npm/@lizardbyte/shared-web@latest/dist/crowdin.js
    - /assets/js/crowdin-init.js
```

In `assets/js/crowdin-init.js`, call `globalThis.initCrowdIn('LizardByte', 'jekyll');`.
Sites migrating from Beautiful Jekyll Next can keep those two scripts and
remove `crowdin-bootstrap-css.css`. Jackal makes no requests to Crowdin on
its own.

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

Start a parallel config such as `_config_jackal.yml`. Keep the site's
`url`, `baseurl`, `timezone`, `permalink`, collections, exclusions and
pagination paths. Review the defaults and plugins before copying them.
Replace the old `theme` or `remote_theme` with `theme: jekyll-theme-jackal`
and remove `jekyll-remote-theme` from the new config. Leave the current
publishing workflow in place while testing.

Jackal's reusable workflow installs the frozen bundle from the revision
you pin. Jekyll 3 is no longer supported. For a [custom build](../README.md#use-jackal),
remove any conflicting Jekyll pin or match the exact version required by the
[theme gemspec](../jekyll-theme-jackal.gemspec).

### 2. Map the site settings

The tables use dots to show nesting. In YAML, place `nav` inside `jackal`
as in the [example project](#example-project-configuration).

#### Navigation and branding

| Beautiful Jekyll Next setting | Jackal destination |
| --- | --- |
| `navbar-links` | `jackal.nav` entries with `label` and `url`. Use `items` for a dropdown. A configured `jackal.product.nav` takes priority. |
| `navbar-extra` | `jackal.navbar_extra`, a list of include filenames |
| `avatar`, `round-avatar` | `jackal.product.logo`, `jackal.product.round_logo` |
| `title-img` | For a wordmark, set `jackal.product.logo` and `jackal.product.logo_only: true`. Set `logo_size` in pixels. |
| `theme-switcher`, `theme-switcher-style` | `jackal.theme_switcher.enabled`, `jackal.theme_switcher.style` (`button` or `dropdown`) |
| `page-col`, `text-col`, `link-col` | `background`, `text`, `accent` under `jackal.colors.light`. Move the `dark-` variants under `jackal.colors.dark`. |
| `page-img`, `navbar-img`, `footer-img` | `page`, `navbar`, `footer` under `jackal.backgrounds` |
| `pygments-theme-light`, `pygments-theme-dark` | `jackal.code.light`, `jackal.code.dark`. Keep the `pygments/` or `pygments-styles/` prefix. |
| `post_search` | Publish the [search page and index](#publishing-routes), set `jackal.search` and add a navigation link. Use `jackal.search_mode: overlay` for live search. |
| `site-css`, `site-js` | `jackal.styles`, `jackal.scripts` |

The [desktop navbar](#standalone-pages-and-navigation) is pinned and shrinks
on scroll by default. Set `pin_navbar` or `compact_on_scroll` to `false`
under `jackal` to disable either behavior. There is no per-page equivalent
of `nav-short`. Check any
custom header or footer CSS against the [branding options](../README.md#branding-overrides).

Jackal bundles the 79 [Pygments styles](#syntax-highlighting) from the two
collections above. If you used `beautiful-jekyll-og`, omit that mode's setting
to follow the site palette or explicitly choose another style.

#### Metadata, blog and sharing

| Beautiful Jekyll Next setting | Jackal destination |
| --- | --- |
| `language`, `title-on-all-pages` | Top-level `lang` and `jackal.append_site_title` |
| `author` | For footer credit use `jackal.copyright`. Set `author` or `authors` on posts or in post defaults for bylines. |
| `keywords`, `mobile-theme-col` | `jackal.keywords` as a YAML list and `jackal.theme_color` as a quoted color |
| `social-network-links` | `jackal.social` entries with a label, full URL and optional icon. |
| `share-links-active` | Enable `jackal.share` for all services or limit them with `jackal.share_platforms`. Use `x` for Twitter. |
| `date_format` | `jackal.date_format` |
| `feed_show_excerpt`, `feed_show_tags` | `jackal.blog.show_excerpt`, `jackal.blog.show_tags` |
| `excerpt_length` | `jackal.blog.excerpt_length` and `jackal.feed_excerpt_length` |
| `rss-description` | `jackal.feed_description` |
| `edit_page_button` | `jackal.edit_url` pointing to the repository edit URL up to the branch and site directory. |

If another service reads the feed, compare the item GUIDs and summaries
before switching. Jackal uses the canonical post URL as the GUID and
omits the old `dc:creator` element.

#### Comments and analytics

Preserve the repository and discussion or issue mapping so existing posts
keep their threads. Check `comments` in both post defaults and front matter.
With both providers configured, `comments: true` selects Giscus. Use
`comments: utterances` to select Utterances or `comments: false` to opt out.

- Move `giscus` to `jackal.giscus`. Rename `repository` to `repo`,
  `repository-id` to `repo_id`, `category-id` to `category_id`,
  `reactions-enabled` to `reactions_enabled`, `input-position` to
  `input_position` and `lazy-loading` to `lazy_loading`. Keep `hostname`,
  `category` and `mapping`. Jackal sets `data-emit-metadata` to `0`.
  Keep Giscus theme names, URLs and widget paths in `theme`. Move a stylesheet
  hosted by your own site to `theme_path` and check the
  [site URL and CORS requirements](#optional-integrations).
- Move `utterances` to `jackal.utterances`. Rename `repository` to `repo`
  and `issue-term` to `issue_term`. Keep `theme` and `label`.
- Move the GA4 measurement ID from `gtag` to `jackal.analytics`. Move
  `gtm`, `cloudflare_analytics` and `matomo` under `jackal` with the same
  names. Matomo uses `uri` and `site_id`. If you used `matomo.opt-out`,
  provide the opt-out link yourself. Check for duplicate tracking in
  [analytics providers](#analytics-providers).

#### Example project configuration

For a project at `https://example.org/tool/`, save the following as
`_config_jackal.yml`. Replace the addresses and artwork with the site's own. Copy
[search.html](../example/search.html) and [search-index.json](../example/search-index.json)
into the site root to enable the search link.

```yaml
theme: jekyll-theme-jackal
title: Tool
url: https://example.org
baseurl: /tool
jackal:
  product:
    logo: /assets/mark.svg
    palette: forest
  code:
    light: pygments-styles/ayu-light
    dark: pygments-styles/ayu-dark
  search: /search/
  search_mode: overlay
  umbrella:
    url: https://example.org/
  nav:
    - label: Documentation
      url: /docs/
    - label: Support
      url: /support/
      scope: umbrella
    - label: Search
      url: /search/
```

Documentation resolves to `/tool/docs/`, Support to `https://example.org/support/`
and Search to `/tool/search/`. In templates, pass project paths through
`relative_url` once. Use `absolute_url` for canonical and share URLs.

To reuse [organization defaults](../README.md#shared-settings-across-pages-and-sites),
load the shared config first, for example with
`config_files: _org.yml,_config_jackal.yml` in the build workflow. Each site
can override its own palette and logo. A later list replaces an earlier
list in full, so include every link you want to keep when overriding `nav`.

### 3. Port layouts and content

Jekyll gives site-owned layouts and includes priority. Check for files that
would shadow the new theme, especially `_layouts/page.html` and
`_layouts/post.html`. Move site-specific extensions to hooks where possible.

| Existing page | Jackal layout |
| --- | --- |
| `home` listing posts | Use `blog` on the existing `index.html`. Keep `jekyll-paginate`, `paginate` and `paginate_path` for a paginated archive. Jackal's `home` is a landing page. |
| `page`, `post`, `minimal` | Keep the layout name. Check the [standalone page](#standalone-pages-and-navigation) if you used `minimal`. |
| Custom layout inheriting `base` or `default` | Use `layout: jackal` for the shared frame or `layout: page` for an article. Use `layout: post` for release templates that add content around a post. |

Keep the public URLs of your [publishing routes](#publishing-routes).
Replace old feed, tag and 404 templates with the corresponding route stubs.
Use a single generator per URL. For example, if you keep `jekyll-sitemap`,
skip the theme's `sitemap.xml` stub.

Convert these settings in front matter, site defaults, and any generators
that write pages. Jackal ignores the old keys.

| Beautiful Jekyll Next | Jackal |
| --- | --- |
| `cover-img` | `cover` with paths or [image records](#covers-and-screenshot-galleries) |
| `thumbnail-img`, `share-img` | `thumbnail`, `share_image` |
| `share-title`, `share-description` | `share_title`, `share_description` |
| `gh-repo`, `gh-badge` | `github_repository`, `github_badges`. Change `star`, `watch` and `fork` to `stars`, `watchers` and `forks`. Keep `follow`. |
| `readtime`, `last-updated`, `full-width` | `reading_time`, `last_updated`, `full_width` |
| `show-avatar: false` | `hide_logo: true` |
| `social-share`, `language` | `share`, `lang` |
| `amazon_products`, `amazon_tags` | Supply explicit `name` and `url` records in `affiliate_products` instead of selecting products by tag. |
| `before-content`, `after-content` | `before_content`, `after_content` |
| `head-extra`, `footer-extra` | `head_extra`, `footer_extra` |
| `header-extra` | For visible content above the body, use `before_content`. For navbar controls, use `navbar_extra`. |
| `ext-css` and `css` | One ordered `styles` list |
| `ext-js` and `js` | One ordered `scripts` list |

Convert path-to-caption pairs to records with `src` and `caption`. The first
cover supplies the default thumbnail and social image. Keep `thumbnail: ""`
to hide the image in listings. Set `description` for a hand-written summary.
Check [post metadata](#posts-and-appearance) when a release generator
supplies authors or social images.

Put hook files in the site's `_includes` directory and specify their filenames
as a list. For a repeated banner after a post or page, define a
[named callout](../README.md#shared-calls-to-action) under `jackal.callouts`.
Select it with `callout` in Jekyll defaults and opt out with `callout: false`.

Jackal does not load Bootstrap for you. Review custom markup and scripts
that relied on the old theme's dependencies. List dependencies before the
files that use them. Supply URL strings or records. Keep `href` for styles
and rename it to `src` for scripts. For both, rename `sri` to `integrity`
and preserve any `crossorigin` value. Put site-wide assets under
`jackal.styles` and `jackal.scripts`.

Use `layout: page` with `full_width: true` for a wide page with content hooks,
or `layout: catalog` for a data browser. Migrate existing markup to Jackal's
`jackal-grid`, `jackal-card`, `jackal-table-wrap`, `jackal-table`, `jackal-input`,
and `button` styles. The [release catalog example](../example/catalog/index.html)
shows a responsive table and filter built with Jackal styles and a small
plain JavaScript file. Use asset lists for page-specific CSS or behavior.

### 4. Test the staged site

Run these commands from the Jackal checkout at the revision you intend to
pin. This example assumes the site is in a sibling directory named `tool`.

```sh
BUNDLE_FROZEN=true bundle install
bundle exec jekyll serve --source ../tool --config ../tool/_config_jackal.yml --destination _site/tool-preview
```

Open `/tool/` on the local server. For the two-file configuration above, use
`--config ../tool/_org.yml,../tool/_config_jackal.yml`. Use a production build
to verify the public origin in canonical and feed URLs.

- Compare the old and new route lists. Try a deep link, the 404 page,
  one redirected URL and a downloaded file under the real project path.
- Inspect the RSS feed, sitemap and search index. Confirm that an article
  appears only once, search finds its text and the links include the base path.
- If using the search dialog, type a query, clear it, then submit another
  query. Check the results page URL and open it directly.
- Check a release with a heading first, a post without a cover, the last
  blog page and a tag with mixed capitalization. Inspect the generated
  metadata as well as the visible page.
- Try both color modes, a code block, keyboard navigation, mobile widths
  and reduced motion. Check that the site can load its own assets when
  the parent site is unavailable. Review [external link behavior](../README.md#external-links)
  if your site already adds arrows or opens links in new tabs.

### 5. Switch publishing

1. Follow [Build and preview](build-and-preview.md) to pin both reusable
   workflows to the same Jackal revision. Remove any old `ruby_version`
   input. Set `config_files` to the new config path relative to the caller
   checkout. Without it, the build reads `_config.yml` in the source directory.
2. Check the PR artifact, including any generated catalogs. The build runs
   in production mode even for PRs. To disable analytics in previews, set
   `analytics: false` under `jackal` in a config loaded last for PR builds only.
   Use the run summary until the preview-comment workflow is on the default
   branch.
3. Switch the Pages source to GitHub Actions at cutover. Verify the published
   site before retiring a shared workflow. Migrate every caller first.
   Keep the previous deployment revision and Pages source setting available
   in case you need to roll back.
