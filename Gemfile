require "yaml"

source "https://rubygems.org"

gemspec

# Use the same version as the pinned workflow, even outside GitHub Actions.
workflow = YAML.safe_load(File.read(File.join(__dir__, ".github/workflows/jekyll-build.yml")))
gem "jekyll", workflow.fetch("env").fetch("JEKYLL_VERSION")
gem "jekyll-paginate", "~> 1.1"
gem "jekyll-redirect-from", "~> 0.16"
gem "jekyll-sitemap", "~> 1.4"
# These libraries moved out of the default gem set in Ruby 3.4.
gem "base64", "~> 0.3"
gem "bigdecimal", ">= 3.0", "< 5"
gem "kramdown-parser-gfm", "~> 1.1"
gem "webrick", "~> 1.9"
gem "tzinfo", "~> 2.0", platforms: [:windows]
gem "tzinfo-data", "~> 1.2026", platforms: [:windows]
