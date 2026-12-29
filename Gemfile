source "https://rubygems.org"

# The gemspec pins Jekyll for both site builds and consumers of the theme.
gemspec

# Track the build tool with Renovate alongside its license entry.
gem "bundler", "4.1.4"

# Pin upstream until a release supports Ruby 4.1 without the removed untyped data API.
# https://github.com/eventmachine/eventmachine/issues/1032
# TODO: Remove this pin once we upgrade to a Jekyll release that no longer depends on EventMachine.
# https://github.com/jekyll/jekyll/pull/10108
gem "eventmachine", "1.3.0.dev.1", git: "https://github.com/eventmachine/eventmachine.git",
    ref: "e4f55083c576148e97c50cfdb6714b32eff224f6"

gem "jekyll-paginate", "1.1.0"
gem "jekyll-redirect-from", "0.17.0"
gem "jekyll-sitemap", "1.4.0"
# These libraries moved out of the default gem set in Ruby 3.4.
gem "base64", "0.3.0"
gem "bigdecimal", "4.1.4"
gem "kramdown-parser-gfm", "1.1.0"
gem "webrick", "1.9.2"
gem "tzinfo", "2.0.6", platforms: [:windows]
gem "tzinfo-data", "1.2026.6", platforms: [:windows]
