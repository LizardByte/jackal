# Build and preview a Jackal site

Call Jackal's [Jekyll build workflow](../.github/workflows/jekyll-build.yml) from the site repository.
Pin `REF` to a Jackal release or commit. The workflow sets the Ruby version and
installs that revision's frozen bundle. Callers supply their content and
configuration. Remove the former `ruby_version` input when updating an existing
caller.

The [theme gemspec](../jekyll-theme-jackal.gemspec) pins Jekyll for both
custom sites and Jackal's builds. The [Gemfile](../Gemfile) imports that
requirement and pins the other direct dependencies. When updating a gem,
set its exact latest stable version in the corresponding file, run
`bundle lock --update GEM_NAME --conservative`, and commit the updated
requirement and `Gemfile.lock` together.

## Build and publish

This example builds a site on pushes to its default branch, on PRs, and when dispatched
manually. The repository must have **Settings → Pages → Source** set to **GitHub Actions**
to publish. Set `url` to the site's domain and `baseurl` to the public path in the
site's Jekyll config. For example, ThemerrDB uses `url: https://themerr.lizardbyte.dev`
and `baseurl: /ThemerrDB`. Leave `baseurl` empty for a domain root.

```yaml
name: Website
permissions: {}

on:
  pull_request:
  push:
    branches: [master]
  workflow_dispatch:

jobs:
  site:
    uses: LizardByte/jackal/.github/workflows/jekyll-build.yml@REF
    permissions:
      contents: read
    with:
      upload_pages: true

  deploy:
    if: needs.site.outputs.pages_artifact != ''
    needs: site
    runs-on: ubuntu-latest
    permissions:
      actions: read
      pages: write
      id-token: write
    environment:
      name: github-pages
      url: ${{ steps.deployment.outputs.page_url }}
    steps:
      - name: Deploy the built files
        id: deployment
        uses: actions/deploy-pages@368f82528645a54fb793d4d04e342629a3f51346  # v5.0.1
        with:
          artifact_name: ${{ needs.site.outputs.pages_artifact }}
```

The workflow produces a Pages artifact only for pushes, scheduled runs, or manual
runs on the default branch, with `upload_pages: true`. Add a `schedule` trigger if the
site has a scheduled data update.

Set `source_dir` for a site located below the checkout root. Optional `config_files`
paths are relative to the caller's checkout and apply from left to right. By default,
Jekyll reads `_config.yml` from the source directory.

To build locally, check out the same Jackal revision and run these commands from
the Jackal checkout.

```sh
bundle install
bundle exec jekyll serve --source /path/to/site
```

Use an absolute path with `--config` if the site uses a config outside its source directory.

### Generated sites and catalogs

Have an earlier job build the project data and upload an Actions artifact. Set
`needs` to that job and pass its artifact name to `site_artifact`. The workflow
overlays the contents onto `source_dir` before Jekyll builds. For an artifact that
contains a single archive, set `extract_archive` to its filename. Supported
formats are ZIP, TAR, and compressed TAR (`.tar.gz` or `.tgz`). If the generator
checks out the repository on a PR, use `${{ github.event.pull_request.head.sha || github.sha }}`
as its checkout ref so its data comes from the same commit as the site.

Set `archive_preview: true` for large sites with many generated files. The
workflow uploads one archive, and the preview command extracts it before
starting Docker.

## Preview a pull request

Open the CI run summary and copy the PowerShell or Bash/Zsh command. GitHub CLI
downloads the files built from the exact PR head commit and run attempt. Docker
serves those files through Nginx at `http://127.0.0.1:8080`. For projects with a
`baseurl`, the local root redirects to the same subpath used on Pages. Visiting
a missing path shows the site's `404.html` with HTTP status 404. Stop the
container with Ctrl+C. The downloaded files remain in the temporary directory
named by the command's `preview` variable. Artifacts are available for up to
14 days.

### Put the command on the PR

Save this second workflow as `.github/workflows/preview-comment.yml`. Set
`workflows` to the build workflow's exact `name` and pin both calls to the
same Jackal revision. Only a successful pull request build can update the
comment, including a build from a fork. Pushes, schedules and manual runs skip it.

GitHub reads [workflow_run listeners](https://docs.github.com/en/actions/reference/workflows-and-actions/events-that-trigger-workflows#workflow_run)
from the default branch. Until the listener is merged, use the command in the
build summary. Keep comment permissions out of the build workflow.

```yaml
name: Website preview comment
permissions: {}

on:
  workflow_run:
    workflows: [Website]
    types: [completed]

jobs:
  comment:
    if: github.event.workflow_run.event == 'pull_request' && github.event.workflow_run.conclusion == 'success'
    uses: LizardByte/jackal/.github/workflows/jekyll-preview-comment.yml@REF
    permissions:
      actions: read
      contents: read
      pull-requests: write
```

The build runs with read access. The comment job reads Actions metadata and
never downloads or executes the files being reviewed.
