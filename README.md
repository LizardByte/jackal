<div align="center">
  <img
    src="example/assets/example/jackal.svg"
    alt="Jackal icon"
    width="256"
  />
  <h1 align="center">Jackal</h1>
  <h4 align="center">A Jekyll theme for project sites, communities, blogs, and catalogs.</h4>
</div>

Jackal provides product landing pages, a project hub, articles, a blog index, and wide catalog pages.
Sites choose their own branding, navigation, content, and deployment paths. The theme provides
the shared page structure, responsive components, and system, light, and dark color modes.

## Preview

Visit the [Jackal example site](https://app.lizardbyte.dev/jackal/). Theme CI publishes
the example to GitHub Pages on pushes to `master` and manual runs on that branch.
PR previews still run at the server root.

From the theme checkout, install Ruby and Bundler, then run:

```sh
bundle install
bundle exec jekyll serve --source example --config example/_config.yml
```

Open the address printed by Jekyll and visit the [examples gallery](example/examples/index.md).
It includes a [community homepage](example/examples/community.md),
a [product page](example/examples/product.md),
a [Markdown showcase](example/_posts/2026-01-02-markdown-showcase.md),
and a filterable release catalog. The gallery links to the project sites directly.
Example content and assets are separate from the theme package.
The example footer uses the [LizardByte logo](https://github.com/LizardByte/.github/tree/master/branding/logos)
by [BenDev9](https://github.com/BenDev9).

For a PR, copy the preview command from the CI run summary or preview comment.
It serves the files GitHub already built. See [Build and preview a Jackal site](docs/build-and-preview.md)
for the reusable workflow, GitHub Pages publishing, and generated catalogs.

See [Publishing and migration](docs/publishing.md) for feeds, search, pagination,
post metadata, opt-in integrations, and hooks for existing project pages.
If you're switching themes, follow the
[Beautiful Jekyll Next migration checklist](docs/publishing.md#moving-a-beautiful-jekyll-next-site)
to map settings and test the site before switching publishing workflows.

## Use Jackal

Set `theme: jekyll-theme-jackal` in the site's Jekyll configuration and use the
[Jackal build workflow](docs/build-and-preview.md). The workflow installs the
Jekyll 4 bundle from the Jackal revision you pin. For GitHub Pages, select
**GitHub Actions** as the publishing source.

For a custom build, add the theme to your site's `Gemfile`. Jackal requires
the exact Jekyll version in its [gemspec](jekyll-theme-jackal.gemspec).
If your site pins Jekyll separately, remove that pin or match Jackal's version.

```ruby
gem "jekyll-theme-jackal", git: "https://github.com/LizardByte/jackal.git", ref: "YOUR_THEME_REF"
```

Set `theme: jekyll-theme-jackal` in `_config.yml` and run `bundle install`.
During development, use `path: "../jackal"` in place of `git:` and `ref:`.

## Configure a site

```yaml
theme: jekyll-theme-jackal
title: ThemerrDB
description: Browse themes for your media library.
url: https://themerr.lizardbyte.dev
baseurl: /ThemerrDB

jackal:
  logo: /assets/project-logo.svg
  icon: /assets/favicon.svg
  styles:
    - /assets/project.css
  nav:
    - label: Browse
      url: /
    - label: Resources
      items:
        - label: Themerr
          url: https://themerr.lizardbyte.dev/
        - label: LizardByte blog
          url: /blog/
          scope: umbrella
  umbrella:
    name: LizardByte
    url: https://app.lizardbyte.dev/
    logo: /assets/lizardbyte-wordmark.svg
  footer:
    - label: Explore projects
      url: /
      scope: umbrella
    - label: Get support
      url: /support/
      scope: umbrella
  copyright: LizardByte
```

- Use an empty `baseurl` for a domain root. Set a subpath such as `/ThemerrDB` for a
  project site. Local links and assets automatically use the consumer's `baseurl`.
- Set `jackal.umbrella.url` to a full origin when the parent site is on another domain.
  Use `/` for the root of the same origin, or a path such as `/preview` when a
  preview hosts the umbrella site there. Links marked `scope: umbrella` use that
  URL, independently of the project's own `baseurl`.
- A page can set `umbrella` in front matter when its parent differs from the rest of the site.
- `jackal.umbrella.logo` is a project asset unless it is an absolute URL or
  `jackal.umbrella.logo_scope: umbrella` is set. If `jackal.umbrella` is omitted,
  the footer displays the site's own name.
- Set `jackal.name` to override the displayed site name. Set `jackal.styles` and
  `jackal.scripts` for site-wide assets. Pages can also specify their own
  `styles` and `scripts` lists in front matter.
- Adjust the theme tokens in your stylesheet. Set `--jackal-accent`,
  `--jackal-on-accent`, and `--jackal-accent-soft` together so buttons and links
  remain readable in both modes.

For a cards section, supply an inline `items` list or set `data: features` to
read the same list from `_data/features.yml`.

Set `hide_title: true` on a page that supplies its own heading.

### Shared components and branding

Use the same layouts and navigation across sites. Each site chooses its own
logo, links, and color variables. If you omit the icon, the logo becomes
the favicon. A project under a subpath can use its own logo and link back
to a parent through the optional umbrella configuration.

For application pages, load the optional grid, card, button, form, and
pagination styles before your local overrides. These rules are scoped to
page content and use the site's color variables.

```yaml
jackal:
  styles:
    - /assets/jackal/components.css
    - /assets/css/site.css
```

### Branding overrides

Override individual palette colors in the site or organization config.
Unspecified colors continue to use the selected palette.

```yaml
jackal:
  colors:
    light:
      background: "#f5f5f5"
      accent: "#00628a"
    dark:
      background: "#303436"
      accent: "#66b3ff"
  product:
    logo: /assets/wordmark.svg
    logo_only: true
    round_logo: false
  backgrounds:
    footer: /assets/texture.jpg
```

Other color keys are `text`, `muted`, `accent-soft`, `surface`, `muted-surface`,
`raised-surface`, `border`, `button`, `on-button` and `button-hover`. Check
contrast in both modes. `logo_only` keeps the brand name for assistive
technology and preserves the wordmark's proportions. Set `product.logo_size`
and `product.footer.logo_size` to limit its height in pixels. With `round_logo`
enabled, Jackal crops the image to a circle even when `logo_only` is set.
Use `hide_logo: true` on a page for text alone.

The `backgrounds` keys are `page`, `navbar` and
`footer`. Page front matter can override individual entries or use
`false` to remove an inherited image.

### Shared settings across pages and sites

Put the logo, brand stylesheet, navigation, actions and footer under `jackal.product`
in `_config.yml` so error pages inherit them. Page-level `product` fields can override
individual settings. Use `/#download` for links back to the homepage from other pages.
Select `palette: forest` or `palette: coral` under `jackal.product` for an optional
color scheme. The site stylesheet loads afterward and can override either palette.

The reusable workflow can load an optional YAML profile from the pinned Jackal
checkout. For example, `config_files: profile:lizardbyte-community,_config_jackal.yml`
loads [community links](profiles/lizardbyte-community.yml) before the local settings.
The equivalent local build uses
`--config ../jackal/profiles/lizardbyte-community.yml,_config_jackal.yml`.
Jekyll merges mappings in order and replaces lists such as `jackal.footer` in full.
For your own shared settings, supply comma-separated files from your site checkout.
No profile is applied by default.

### Shared calls to action

Define a named callout once in a site config or shared organization profile.
Use Jekyll defaults to select the pages that show it. This example adds
a sponsorship link after the body of each post.

```yaml
jackal:
  callouts:
    sponsor:
      title: Support the project
      description: Help fund the next release.
      actions:
        - label: Become a sponsor
          url: /support/
          primary: true
defaults:
  - scope:
      path: ""
      type: posts
    values:
      callout: sponsor
```

A page, catalog or post can set `callout: sponsor`, select another name
or use `callout: false` to opt out. Custom layouts can use
`{% include jackal/callout.html name="sponsor" %}`. Actions use the same
site-relative and umbrella links as other sections. The [About page](example/about.md)
shows a [setup guide callout](docs/named-callout.png) that fills the article column.
Callouts in `home` and `product` sections keep their usual width and side gutters.

## Layouts

- `home` displays the shared landing hero, project sections, and recent posts. The hero
  is centered by default. Set
  `show_posts: false` to hide the post list, or use `posts_title` and
  `posts_limit` to customize it.
- `product` displays a branded hero, page content, and reusable sections. It uses
  [Manrope](assets/jackal/fonts/OFL-Manrope.txt) for product pages.
- `landing` provides a shared header, footer, theme switcher, and reusable styles
  for product landing pages.
- `page` and `post` provide a reading layout. Use `blog` for a post index.
- `licenses` lists Jackal's dependencies and optional libraries alongside
  [your site's own credits](docs/publishing.md#licenses-and-attributions).
- `minimal` keeps the page content and a home link without the main navigation.
- `catalog` provides a full-width layout for a data browser. Catalogs can use the
  theme's grid, table, and toolbar styles with their own data and JavaScript.
- `jackal` provides the shared navigation, footer, typography, and theme controls
  for all layouts and custom pages.

Home, product and landing pages render `sections` after the page body.
Provide an inline `items` list or set `data: setup_steps` to read the list from
`_data/setup_steps.yml`. A custom template receives the resolved list in
`include.items`. The section types are as follows.

- `cards` for features, linked projects, or platform downloads.
- `gallery` for screenshots, with optional alternate images for dark mode.
  Give an image a `url` to link its preview and caption to another page.
  Set `lightbox: true` on the page to open the thumbnails in a keyboard-accessible viewer instead.
  See [covers and screenshot galleries](docs/publishing.md#covers-and-screenshot-galleries)
  for full-width cover images, carousels and galleries loaded by JavaScript.
- `carousel` for a browsable row of screenshots using the same image fields as `gallery`.
- `steps` for a numbered sequence with a `title` and Markdown `description` per step.
- `media` for illustrated cards with an optional `icon`, `label` and `detail`.
- `faq` for expandable `question` and `answer` pairs. Use `variant: split` to put
  the introduction and an optional `action` beside the questions.
- `callout` for a highlighted action such as sponsorship or installation help.
- `custom` for a site-owned template in `_includes`. Set `template` to its
  filename and read any section fields with `include.section`.

For custom page bodies, call the same includes in place. For example,
pass the steps from `_data/setup_steps.yml` to
`{% include jackal/steps.html items=site.data.setup_steps %}`.

Use [the catalog example](example/catalog/index.html) as a starting point for a
project with its own generated data.

### Product pages

Set `product` in a page's front matter, or `jackal.product` in `_config.yml`
to configure the site's product branding. `name`, `logo`, `icon`, `url`, and
`nav` control the header. Set `action` with a `label` and `url` to add a call to
action. `default_theme` accepts `system`, `light`, or `dark`. A visitor's saved
choice takes precedence. Set `brand_styles` to the path of a site-owned stylesheet
that overrides the theme's color tokens in light and dark mode.

The hero accepts an `eyebrow`, an accent-colored ending in `accent`, a
`note`, and a list of `highlights`. Use `alignment: center` for a
centered hero. Use `image` for a screenshot or illustration, with optional
`dark_src`, `width`, `height`, and `caption`. Set `presentation: bare`
on the image to omit its frame. Use `devices` with `src`, `alt`, and
an optional `label` to show one image on a monitor and handheld.

### External links

Jackal opens external HTTP and HTTPS links in a new tab by default, including
ordinary links in Markdown. It preserves explicit targets and download links.
Use `target="_self"` for an individual link, or disable automatic new tabs
across the site in `_config.yml` while keeping the arrows.

```yaml
jackal:
  external_links_new_tab: false
```

Jackal automatically adds an accent-colored ↗ to external HTTP and HTTPS links in
the main navigation, header and footer actions, text links and buttons. This works
on every layout, including links inserted or updated by JavaScript. Both behaviors
depend on the hostname changing. Same-page jumps, sibling paths, port changes
and HTTP-to-HTTPS links on the same host stay in the same tab. During previews, both
the preview hostname and the site's canonical hostname count as local.

Use `class="jackal-action"` on a custom link to opt into the same detection.
The built-in `button`, `btn`, `text-link` classes and `role="button"` already
opt in. Ordinary prose links and icon-only controls get no arrow.
Use `data-jackal-arrow="false"` to hide the arrow without affecting the target.

### Landing pages

Use `layout: landing` for a product homepage. Set `hero.layout` to `devices`,
`centered`, or `illustrated` in the page's front matter. Each hero works with
any site's colors, navigation, and footer. Supply `title`, `accent`,
`description`, `eyebrow`, and `actions` as needed. The illustrated hero uses
`hero.image`, the device scene uses `hero.devices`, and the centered hero
can show a list of `highlights`. Build the rest of the page with the shared
section styles shown in the examples below.

- `product.container` selects `narrow`, `standard`, or `wide` page gutters.
- `product.density: compact` uses tighter body and footer styles.
- `product.typography: editorial` uses editorial headings.
- Navigation automatically collapses behind a menu button on smaller screens.
- `product.wordmark`, `wordmark_suffix`, and `logo_size` customize the brand lockup.
  Set `product.icons` to a site-owned SVG sprite include or `icon_style: glyph` for text icons.
- `product.footer` supplies `tagline`, `action`, and `links`. It accepts
  `style: inline` and an optional `logo_size`.

Use `{% include jackal/platform-icon.html name="freebsd" %}` beside a platform
label. The shared sprite includes `windows`, `linux`, `apple`, `freebsd`, and `android`.
Each icon inherits the surrounding text color and accepts an optional `class`.

Links with `scope: umbrella` resolve against the umbrella site, including under
a nested preview URL.

To switch a `picture` source with the selected theme, add `data-jackal-dark-image`
to its dark-mode `source` and supply the default image in the `img` element.

- [Sunshine](https://sunshine.lizardbyte.dev/) includes the device scene, setup illustration, clients, and download grid.
- [Themerr](https://themerr.lizardbyte.dev/) includes the centered coral hero, server features, and setup panels.
- [Koko](https://koko.lizardbyte.dev/) includes the collection artwork, media categories, and development panel.
- [LizardByte](https://app.lizardbyte.dev/) combines a project directory with a release blog.
- [GameDB](https://app.lizardbyte.dev/GameDB/) uses rotating covers and screenshot galleries.
- [Dashboard](https://app.lizardbyte.dev/dashboard/) displays charts and tables in a wide layout.
- [libvirtualhid](https://app.lizardbyte.dev/libvirtualhid/) pairs a library overview with a Windows driver page.

Each project supplies its own logos, icons, colors, and content. The landing CSS
and layout ship in the theme package. Shared styles and example files adapted
from the original sites retain their source attribution in [the landing notices](docs/landing-notices.md).

When migrating a site, keep its existing `url`, `baseurl`, permalinks, feeds, and redirects.
Keep generated data, release assets, and downloads at their existing public paths.
Build and compare the new output before changing a site's publishing workflow.

## License

Jackal's original code and documentation are available under the
[MIT License](LICENSE), except where a file or its attribution specifies another
license. The [landing notices](docs/landing-notices.md) identify the adapted
styles and icons. The bundled [Manrope font](assets/jackal/fonts/OFL-Manrope.txt)
and [code themes](_includes/jackal/code-themes/LICENSE) include their own notices.
The [example licenses page](https://app.lizardbyte.dev/jackal/licenses/) lists
the theme's dependencies and attributions.
