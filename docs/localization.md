# Localize a Jackal site

The language picker uses `?lng=fr` or `?lng=pt-BR`. English has no language
parameter. Jekyll builds a single English page that stays readable without
JavaScript. The browser fetches only the requested language and uses English
for missing messages. Selecting a language reloads the same page, keeping
its other query parameters and fragment.

## Choose where to show the language picker

Localization is on by default. With no site catalogs, the picker lists the
theme's languages and translates shared controls such as the menu and the
edit link. Page content stays in its original language. To disable the
picker site-wide, add this to `_config.yml`.

```yaml
jackal:
  i18n:
    enabled: false
```

In page front matter, set `i18n: true` to enable just that page, or
`i18n: false` to disable it even when enabled site-wide. Omit the field to
inherit the site setting. Disabled pages render no picker and load neither
i18next nor the localization script.

To share the language choice with other sites, list their exact origins
without a trailing slash. Only include sites that accept the same language codes.

```yaml
jackal:
  i18n:
    origins:
      - https://other.example.org
```

Links to pages on the current site or listed origins inherit the selected
language, including links inserted later. Explicit `lng` values, fragment-only
links, downloads and non-HTML files are left alone. Use `data-no-i18n` on a
link to opt out. Sites using the shared-web Website Translator widget should
use only one picker on each page. Remove the widget and its initializer from
pages that use Jackal's JSON translations.

## Add messages

Put the English source in `_data/locales/en.json`. Jekyll reads it at build
time. For example, a small site could start with this file.

```json
{
  "hero": {
    "title": "One trail.",
    "accent": "Two languages."
  },
  "actions": {
    "download": "Download"
  },
  "release": {
    "stable": "Latest stable version {{version}}"
  }
}
```

Put translations in `assets/locales/<id>.json` using the same keys. Keep these
files free of Jekyll front matter so the browser can fetch them directly.
For French, `assets/locales/fr.json` might contain the following.

```json
{
  "hero": {
    "title": "Un sentier.",
    "accent": "Deux langues."
  },
  "actions": {
    "download": "Télécharger"
  },
  "release": {
    "stable": "Dernière version stable {{version}}"
  }
}
```

The picker lists published site languages. If the site has no translated files,
it lists the available theme languages. Translating only the theme leaves
the page's language and text direction unchanged.

Jackal supplies shared controls under the reserved `jackal` key from
`_data/jackal/locales/en.json` and
`assets/jackal/locales/<id>.json`. Site and theme catalogs fall back to
English independently when keys are missing. If a requested site file fails
to load, the page stays in English.

## Use the keys

A landing page can reference English keys directly in front matter.

```yaml
---
layout: landing
hero:
  layout: centered
  title_i18n: hero.title
  accent_i18n: hero.accent
  actions:
    - i18n: actions.download
      url: "#download"
      primary: true
---
```

- Use `i18n` for navigation, footer links and actions. Use `tagline_i18n`
  for the product footer.
- Hero text accepts `eyebrow_i18n`, `title_i18n`, `accent_i18n`,
  `description_i18n` and `note_i18n`.
- For the browser title and description, set `title_i18n` and
  `description_i18n` at the page level. Supply the complete translated
  title. Keep the ordinary English `title` and `description` for crawlers.

For custom HTML, the text include looks up the English message and escapes
it. It only adds a translation marker on enabled pages.

```html
<button>{% include jackal/text.html key="actions.download" %}</button>
```

You can also mark an existing text node with `data-i18n`. Use a separate
span for text alongside icons. Jackal replaces the marked element's text
and does not interpret translations as HTML. For attributes, use
`data-i18n-aria-label`, `data-i18n-alt`, `data-i18n-placeholder`,
`data-i18n-title` or `data-i18n-content`.

```html
<button data-i18n="actions.download">Download</button>
```

## Render dynamic text

Use a deferred script or module in `scripts`. Wait for the selected catalog,
then pass values such as a version number to `jackal.t`. Leave the English
markup in place if localization is off or i18next could not load.

```js
async function showRelease(version) {
  await globalThis.jackal?.ready;
  if (!globalThis.jackal?.t) return;
  document.querySelector('#release').textContent = globalThis.jackal.t('release.stable', { version });
}
```

The helper returns plain text. To pluralize, pass a numeric `count` and use
[i18next plural keys](https://www.i18next.com/translation-function/plurals)
such as `notes.total_one` and `notes.total_other`. Translate external content
at its source. Jackal does not scan newly inserted text for English phrases.

## Connect Crowdin

In the same file-based Crowdin project, add the theme and each site as
[separate GitHub repositories](https://support.crowdin.com/github-integration/#working-with-multiple-repositories-within-one-project).
Crowdin groups files by repository and branch. Jackal's `crowdin.yml`
places `jackal.json` at the root of its branch in Crowdin. Copy
`crowdin.yml` to each site repository and adjust three fields.

- Set `source` to `/_data/locales/en.json`.
- Set `dest` to a filename at the branch root, such as `/sunshine.json`.
- Set `translation` to `/assets/locales/%two_letters_code%.%file_extension%`.

Keep `type: i18next_json` so [Crowdin recognizes plural forms](https://store.crowdin.com/i18next-json).
For example, Russian uses `notes.total_few` for a count of 2 even though
the English source only has `notes.total_one` and `notes.total_other`.

Keep the `crowdin` and `l10n` labels for translation pull requests.
Use the same `languages_mapping` in Jackal and each site so filenames
match the language in the URL. For example, `?lng=pt-BR` selects
`pt-BR.json`. Add a mapping for each new regional ID before enabling it.
Jackal discovers new JSON files when the site builds. Publish the site
again after merging translations. Shared translations ship with the theme
version the site uses.

Build the example site and compare `/` with `/?lng=de`. The footer's
**Edit page** link changes to **Seite bearbeiten**. Follow a link to another
page and check that the language choice travels with you.
