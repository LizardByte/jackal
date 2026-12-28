# frozen_string_literal: true

require "jekyll"
require "rubygems/package"
require "tmpdir"

catalog = "_data/jackal/code_themes.yml"
styles = YAML.safe_load_file(catalog)
abort "Unexpected Pygments catalog" unless styles.uniq.size == 79 &&
  styles.grep(%r{\Apygments/}).size == 48 && styles.grep(%r{\Apygments-styles/}).size == 31

package = Gem::Package.new(ARGV.fetch(0))
files = package.contents
abort "Missing MIT license" unless package.spec.licenses.include?("MIT") && files.include?("LICENSE")
abort "Missing syntax stylesheet license notices" unless files.include?("_includes/jackal/code-themes/LICENSE")
abort "Missing style catalog in gem" unless files.include?(catalog)
directory = "_includes/jackal/code-themes"
expected = styles.map { |name| "#{directory}/#{name}.css" }
bundled = files.grep(%r{\A#{directory}/.*\.css\z})
abort "Bundled styles differ from the catalog" unless bundled.sort == expected.sort

def check_page(dir, slug, light, dark, selected)
  html = File.read(File.join(dir, "_site", "#{slug}.html"))
  abort "Wrong light style for #{slug}" unless html.include?(%(data-code-light="#{light}"))
  abort "Wrong dark style for #{slug}" unless html.include?(%(data-code-dark="#{dark}"))
  names = html.scan(/<style data-code-theme="([^"]+)">/).flatten
  abort "Wrong styles for #{slug}: #{names.inspect}" unless names == selected
  html
end

Dir.mktmpdir("jackal-code-themes") do |dir|
  light = "pygments-styles/ayu-light"
  dark = "pygments-styles/ayu-dark"
  monochrome = "pygments/bw"
  pages = {
    "site" => {},
    "override" => { "dark" => monochrome },
    "unknown" => { "light" => "missing", "dark" => "slate" },
    "plain" => {},
  }
  styles.each_with_index { |name, i| pages["style-#{i}"] = { "light" => name, "dark" => name } }
  pages.each do |slug, overrides|
    front = { "layout" => "page", "code" => overrides }.to_yaml
    body = slug == "plain" ? "Only `inline code` here." : "```cpp\nfloat rate = 0.25; /* note */\n```"
    File.write(File.join(dir, "#{slug}.md"), "#{front}---\n\n#{body}\n")
  end
  config = Jekyll.configuration(
    "source" => dir, "destination" => File.join(dir, "_site"), "quiet" => true,
    "theme" => "jekyll-theme-jackal", "jackal" => { "code" => { "light" => light, "dark" => dark } }
  )
  Jekyll::Site.new(config).process
  check_page(dir, "site", light, dark, [light, dark])
  check_page(dir, "plain", light, dark, [])
  check_page(dir, "unknown", "default", "slate", [])
  override = check_page(dir, "override", light, monochrome, [light, monochrome])
  abort "Unused Ayu Dark CSS" if override.include?("#D2A6FF")
  abort "Missing Ayu Light CSS" unless override.include?("#A37ACC")
  abort "Missing dark scope" unless override.include?(':root[data-theme="dark"] .jackal-prose')
  abort "Missing readable foreground" unless override.include?("color: #24292f")

  styles.each_with_index do |name, i|
    html = check_page(dir, "style-#{i}", name, name, [name])
    css = File.read("#{directory}/#{name}.css")
    abort "Missing code background for #{name}" unless css.match?(/^\.highlight \{ background: #/)
    abort "Missing CSS for #{name}" unless html.include?(css.gsub(".highlight", "&"))
  end
end
puts "Verified all #{styles.size} packaged styles, per-mode overrides and fallback."
