# frozen_string_literal: true

require "jekyll"
require "tmpdir"
require "uri"

LICENSES_PAGE = "licenses.html"

def cdn_paths(html)
  html.scan(/<(?:script|link)\b[^>]*?\s(?:src|href)="([^"]+)"/i).flatten.filter_map do |source|
    url = URI.parse(source)
    url.path if url.host&.casecmp?("cdnjs.cloudflare.com")
  end
end

def license_rows(html)
  lists = html.scan(%r{<ul class="jackal-licenses" translate="no">(.*?)</ul>}m)
  abort "Expected one dependencies list" unless lists.one?

  rows = lists.first.first.scan(%r{<li>.*?</li>}m)
  names = rows.map { |row| row[%r{<a [^>]*>([^<]+)</a>}, 1] }
  abort "Dependencies are out of order" unless names.all? && names == names.sort_by(&:downcase)
  rows
end

Dir.mktmpdir("jackal-licenses") do |dir|
  output = File.join(dir, "_site")
  config = Jekyll.configuration(
    "source" => dir, "destination" => output, "quiet" => true,
    "theme" => "jekyll-theme-jackal", "baseurl" => "/project"
  )
  File.write(File.join(dir, LICENSES_PAGE), "---\nlayout: licenses\ntitle: Credits\n---\n")
  File.write(File.join(dir, "assets.html"), <<~HTML)
    ---
    layout: page
    mathjax: true
    ---
    {% include jackal/icon.html name="search" %}
    {% include jackal/icon.html library="fontawesome" name="tag" %}
  HTML
  build = lambda do
    Jekyll::Site.new(config).process
    File.read(File.join(output, LICENSES_PAGE))
  end

  html = build.call
  abort "Missing default introduction" unless html.include?("This site uses the")
  abort "Unconfigured comment provider" if html.match?(/Giscus|Utterances/)
  abort "Licenses loaded an optional library" unless cdn_paths(html).empty?
  abort "Wrong Jekyll version" unless html.include?("<small>#{Jekyll::VERSION}</small>")
  paths = cdn_paths(File.read(File.join(output, "assets.html")))
  rows = license_rows(html)
  libraries = { "lucide" => "Lucide", "font-awesome" => "Font Awesome", "mathjax" => "MathJax" }
  libraries.each do |id, name|
    pattern = %r{\A/ajax/libs/#{id}/([^/]+)/}
    version = paths.filter_map { |path| path[pattern, 1] }.first
    abort "Missing #{name} asset" unless version
    matches = rows.select { |item| item.include?(">#{name}</a>") }
    abort "Expected one #{name} attribution" unless matches.one?
    abort "Wrong #{name} attribution" unless matches.first.include?("<small>#{version}</small>")
  end

  Dir.mkdir(File.join(dir, "_data"))
  File.write(File.join(dir, LICENSES_PAGE), "<p>Our credits</p>", mode: "a")
  File.write(File.join(dir, "_data/licenses.yml"), <<~YAML)
    lucide:
      name: Stale version
      version: '0.0.1'
    widget:
      name: Archive Widgets & more
      url: /widget/
      version: '1.0'
      license: MIT
      license_url: /widget/LICENSE
  YAML
  config["jackal"] = { "giscus" => { "repo" => "group/forum", "repo_id" => "abc", "category_id" => "def" } }
  html = build.call
  abort "Site shadowed a theme entry" if html.include?("Stale version") || html.scan(">Lucide</a>").size != 1
  abort "Default introduction was not replaced" if html.include?("This site uses the")
  abort "Missing custom introduction" unless html.include?("<p>Our credits</p>")
  list = license_rows(html).join
  [">Bundler</a>", ">Giscus</a>", ">Lucide</a>", 'href="/project/widget/">Archive Widgets &amp; more</a>',
   "<small>1.0</small>", 'href="/project/widget/LICENSE">MIT</a>'].each do |fragment|
    abort "Missing #{fragment} in the dependencies list" unless list.include?(fragment)
  end
end
