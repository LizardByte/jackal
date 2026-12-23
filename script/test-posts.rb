# frozen_string_literal: true

require "jekyll"
require "json"
require "tmpdir"

ENV["TZ"] = "UTC"

Dir.mktmpdir("jackal-posts") do |dir|
  posts = File.join(dir, "_posts")
  dest = File.join(dir, "_site")
  Dir.mkdir(posts)
  File.write(File.join(dir, "tags.html"), "---\nlayout: tags\n---\n")
  File.write(File.join(dir, "search-index.json"), "---\nlayout: search-index\n---\n")
  {
    "first" => "tags: [2026, day]\nauthor: {name: Charles Jones, github: charles}",
    "second" => "tags: [DAY, day]\nauthor: Alex",
    "team" => "authors: [Alex, Morgan]",
    "anonymous" => ""
  }.each do |slug, metadata|
    File.write(File.join(posts, "2020-01-01-#{slug}.md"), <<~POST)
      ---
      layout: post
      permalink: /#{slug}/
      #{metadata}
      ---
      Fish & chips

      R&D uses `x < y` and `y > z`. The literal entity is `&lt;`.
    POST
  end
  config = Jekyll.configuration(
    "source" => dir, "destination" => dest, "quiet" => true,
    "theme" => "jekyll-theme-jackal", "baseurl" => "/project"
  )
  Jekyll::Site.new(config).process

  index = JSON.parse(File.read(File.join(dest, "search-index.json")))
  entry = index.find { |item| item.fetch("url") == "/project/first/" }
  abort "Expected plain text in the search snippet" unless entry&.fetch("description") == "Fish & chips"
  expected_text = "Fish & chips R&D uses x < y and y > z. The literal entity is &lt;."
  abort "Expected search text to be decoded once" unless entry.fetch("text") == expected_text

  tags = File.read(File.join(dest, "tags.html"))
  abort "Missing original tag bookmark" unless tags.scan('id="DAY"').size == 1
  abort "Duplicate numeric bookmark" unless tags.scan('id="2026"').size == 1
  abort "Expected two unique posts" unless tags.match?(%r{href="#day">day \(2\)</a>}i)
  abort "Missing date for each tag entry" unless tags.scan('datetime="2020-01-01').size == 3
  sections = tags.scan(%r{<section id="([^"]+)">(.*?)</section>}m)
  abort "Expected two tag groups" unless sections.map(&:first) == %w[2026 day]
  sections.each do |tag, html|
    expected = tag == "2026" ? %w[first] : %w[first second]
    links = html.scan(%r{href="/project/([^/]+)/"}).flatten.sort
    abort "Wrong posts for #{tag}: #{links.inspect}" unless links == expected
  end

  post = ->(slug) { File.read(File.join(dest, slug, "index.html")) }
  first = post.call("first")
  %w[description og:description twitter:description].each do |key|
    abort "Wrong escaping for #{key}" unless first.include?(%(="#{key}" content="Fish &amp; chips"))
  end
  byline = ->(html) { html[%r{<ul class="jackal-authors".*?</ul>}m] }
  profile = byline.call(first)
  abort "Expected a single author" unless profile && profile.scan("<li>").size == 1
  abort "Missing author link" unless profile.include?('href="https://github.com/charles">Charles Jones</a>')
  abort "Missing author avatar" unless profile.include?('src="https://github.com/charles.png?size=64"')
  abort "Missing plain author" unless byline.call(post.call("second"))&.include?("Alex")
  abort "Missing author list" unless byline.call(post.call("team"))&.match?(/Alex.*Morgan/m)
  abort "Unexpected byline" if byline.call(post.call("anonymous"))

  File.write(File.join(dir, "blog.html"), "---\nlayout: blog\n---\n")
  File.write(File.join(posts, "2020-01-02-offset.md"), <<~POST)
    ---
    layout: post
    permalink: /offset/
    last_updated: '2020-01-05T00:30:00+02:00'
    ---
    Updated across midnight
  POST
  File.write(File.join(posts, "2020-01-03-news.md"), <<~POST)
    ---
    layout: post
    permalink: /news/
    subtitle: Weekly roundup
    author: Alex
    last-updated: 2020-01-04
    tags: [news]
    thumbnail: /news.png
    ---
    Hidden summary
  POST
  config["jackal"] = {
    "tags" => "/tags/", "date_format" => "%Y/%m/%d",
    "blog" => { "show_authors" => true, "show_reading_time" => true, "show_read_more" => true,
                "show_subtitle" => true, "show_excerpt" => false, "show_tags" => false }
  }
  Jekyll::Site.new(config).process
  blog = File.read(File.join(dest, "blog.html"))
  [blog, post.call("offset")].each do |html|
    unless html.include?('Updated <time datetime="2020-01-04T22:30:00+00:00">2020/01/04</time>')
      abort "Updated date does not match the UTC timestamp"
    end
  end
  abort "Date-only update changed day" unless post.call("news").include?('>2020/01/04</time>')
  ['class="jackal-post-thumbnail" href="/project/news/"', "2020/01/03", "2020/01/04",
   "Weekly roundup", "Alex", "1 min read", "Read more"].each do |fragment|
    abort "Missing blog detail #{fragment}" unless blog.include?(fragment)
  end
  abort "Hidden blog details visible" if blog.include?("Hidden summary") || blog.include?('aria-label="Tags"')
end
