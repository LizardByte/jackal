# frozen_string_literal: true

require "jekyll"
require "rubygems/package"
require "tmpdir"

CONTRAST_DARK = "contrast-dark"

catalog = "_data/jackal/code_themes.yml"
aliases = YAML.safe_load_file(catalog)
palettes = %w[ayu slate paper midnight contrast-light] + [CONTRAST_DARK]
abort "Unexpected compatibility palette" unless (aliases.values - palettes).empty?

package = Gem::Package.new(ARGV.fetch(0))
abort "Missing MIT license metadata" unless package.spec.licenses == ["MIT"] && package.contents.include?("LICENSE")
abort "Missing palette aliases in gem" unless package.contents.include?(catalog)
obsolete = %r{\A(?:_includes/jackal/code-themes/|assets/jackal/fonts/|assets/jackal/landing/AGPL)}
abort "Bundled a superseded stylesheet, font or notice" if package.contents.any? { |path| obsolete.match?(path) }

Dir.mktmpdir("jackal-code-themes") do |dir|
  pages = {
    "site" => [{}, "ayu", "midnight"],
    "override" => [{ "dark" => CONTRAST_DARK }, "ayu", CONTRAST_DARK],
    "unknown" => [{ "light" => "missing", "dark" => "slate" }, "default", "slate"],
  }
  aliases.each_with_index do |(name, palette), i|
    pages["style-#{i}"] = [{ "light" => name, "dark" => name }, palette, palette]
  end

  pages.each do |slug, (overrides, _light, _dark)|
    front = { "layout" => "page", "code" => overrides }.to_yaml
    File.write(File.join(dir, "#{slug}.md"), "#{front}---\n\n```cpp\nfloat rate = 0.25;\n```\n")
  end

  output = File.join(dir, "_site")
  config = Jekyll.configuration(
    "source" => dir, "destination" => output, "quiet" => true,
    "theme" => "jekyll-theme-jackal",
    "jackal" => { "code" => { "light" => "pygments-styles/ayu-light", "dark" => "pygments-styles/ayu-dark" } }
  )
  Jekyll::Site.new(config).process

  pages.each do |slug, (_overrides, light, dark)|
    html = File.read(File.join(output, "#{slug}.html"))
    abort "Wrong light palette for #{slug}" unless html.include?(%(data-code-light="#{light}"))
    abort "Wrong dark palette for #{slug}" unless html.include?(%(data-code-dark="#{dark}"))
    abort "Missing syntax markup for #{slug}" unless html.include?('class="highlight"')
  end
end
puts "Verified #{aliases.size} palette aliases, per-mode overrides, fallback, and MIT gem packaging."
