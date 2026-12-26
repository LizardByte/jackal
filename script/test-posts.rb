# frozen_string_literal: true

require "jekyll"
require "json"
require "tmpdir"

ENV["TZ"] = "UTC"

def share_platforms(html)
  share = html[%r{<nav class="jackal-share".*?</nav>}m].to_s
  share.scan(%r{social\.svg#([a-z]+)"}).flatten
end

Dir.mktmpdir("jackal-posts") do |dir|
  posts = File.join(dir, "_posts")
  dest = File.join(dir, "_site")
  Dir.mkdir(posts)
  Dir.mkdir(File.join(dir, "_layouts"))
  File.write(File.join(dir, "_layouts/release.html"), "---\nlayout: post\n---\n{{ content }}")
  File.write(File.join(dir, "feed.xml"), "---\nlayout: feed\n---\n")
  File.write(File.join(dir, "guide.md"), <<~PAGE)
    ---
    layout: page
    title: Guide
    permalink: /guide/
    excerpt: Guide page preview from front matter.
    ---
    Guide contents
  PAGE
  File.write(File.join(posts, "2020-01-01-quotes.md"), <<~POST)
    ---
    layout: post
    permalink: /quotes/
    share: true
    ---
    Use `printf "hello" 'world'` to print a message. Keep `&quot;` literal.
  POST
  File.write(File.join(posts, "2020-01-02-release.md"), <<~POST)
    ---
    layout: release
    permalink: /release/
    share: false
    thumbnail: /release.png
    author: {name: Taylor, twitter: "@taylor"}
    ---
    ## Attention

    This release fixes login.
  POST
  File.write(File.join(dir, "tags.html"), "---\nlayout: tags\n---\n")
  File.write(File.join(dir, "search-index.json"), "---\nlayout: search-index\n---\n")
  {
    "first" => "tags: [2026, day]\nauthor: {name: Charles Jones, github: charles}",
    "second" => "tags: [DAY, day]\nauthor: Alex",
    "team" => "authors: [Alex, Morgan]\nshare_image: /team.jpg\ndescription: Release notes&nbsp;and fixes",
    "anonymous" => <<~YAML
      cover-img:
        - /legacy-cover.jpg: Legacy caption
      thumbnail-img: /legacy-thumb.jpg
      share-img: /legacy-share.jpg
      share-title: Legacy title
      share-description: Legacy description
      gh-repo: legacy-org/repo
      gh-badge: [star]
      full-width: true
      readtime: true
      last-updated: 2020-01-02
      css: [/legacy-style.css]
      js: [/legacy-script.js]
      ext-js: [/legacy-dependency.js]
      after-content: legacy-hook.html
    YAML
  }.each do |slug, metadata|
    File.write(File.join(posts, "2020-01-01-#{slug}.md"), <<~POST)
      ---
      layout: post
      permalink: /#{slug}/
      #{metadata}
      ---
      Fish & chips for the whole team today.

      R&D uses `x < y` and `y > z`. The literal entity is `&lt;`.
    POST
  end
  config = Jekyll.configuration(
    "source" => dir, "destination" => dest, "quiet" => true,
    "theme" => "jekyll-theme-jackal", "baseurl" => "/project", "url" => "https://example.org"
  )
  Jekyll::Site.new(config).process

  index = JSON.parse(File.read(File.join(dest, "search-index.json")))
  entry = index.find { |item| item.fetch("url") == "/project/first/" }
  abort "Expected plain text in the search snippet" unless entry&.fetch("description") == "Fish & chips for the whole team today."
  expected_text = "Fish & chips for the whole team today. R&D uses x < y and y > z. The literal entity is &lt;."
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
  release = post.call("release")
  abort "Sharing enabled without opting in" if first.include?('class="jackal-share"')
  unless share_platforms(post.call("quotes")) == %w[bluesky facebook linkedin reddit x email]
    abort "Expected all sharing platforms by default"
  end
  summary = "This release fixes login."
  ['property="og:type" content="article"', 'property="article:published_time" content="2020-01-02',
   'name="author" content="Taylor"', 'name="twitter:creator" content="@taylor"',
   'property="og:image" content="https://example.org/project/release.png"',
   %(property="og:description" content="#{summary}")].each do |fragment|
    abort "Missing release metadata #{fragment}" unless release.include?(fragment)
  end
  feed = File.read(File.join(dest, "feed.xml"))
  abort "Missing release summary in feed" unless feed.include?(summary)
  abort "Unescaped HTML entity in RSS" unless feed.include?("Release notes&amp;nbsp;and fixes")
  guide = post.call("guide")
  excerpt = "Guide page preview from front matter."
  descriptions = index.to_h { |item| [item.fetch("url"), item.fetch("description")] }
  abort "Missing release summary in search" unless descriptions["/project/release/"] == summary
  abort "Missing page excerpt in search" unless descriptions["/project/guide/"] == excerpt
  expected_quotes = %q(Use printf "hello" 'world' to print a message. Keep &quot; literal.)
  abort "Expected quotes decoded once in search" unless descriptions["/project/quotes/"] == expected_quotes
  %w[description og:description twitter:description].each do |key|
    abort "Missing page excerpt for #{key}" unless guide.include?(%(="#{key}" content="#{excerpt}"))
    abort "Wrong escaping for #{key}" unless first.include?(%(="#{key}" content="Fish &amp; chips for the whole team today."))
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
    cover: /offset.jpg
    cover_caption: Dawn & dusk
    ---
    Updated across midnight
  POST
  File.write(File.join(posts, "2020-01-03-news.md"), <<~POST)
    ---
    layout: post
    permalink: /news/
    subtitle: Weekly roundup
    share_platforms:
      - x
      - email
    author: Alex
    last_updated: 2020-01-04
    tags: [news]
    cover:
      - src: /banner.jpg
        caption: Weekly news
    thumbnail: /news.png
    share_image: [/share.jpg, /other.jpg]
    full_width: true
    reading_time: true
    github_repository: example/news
    github_badges: [stars]
    styles: [/news.css]
    scripts:
      - src: /dependency.js
        integrity: test-integrity
      - /news.js
    ---
    Hidden summary
  POST
  config["jackal"] = {
    "tags" => "/tags/", "date_format" => "%Y/%m/%d",
    "share" => true, "share_platforms" => %w[reddit bluesky],
    "share_image" => [{ "src" => "/site.jpg" }, { "src" => "/alternate.jpg" }],
    "blog" => { "show_authors" => true, "show_reading_time" => true, "show_read_more" => true,
                "show_subtitle" => true, "show_excerpt" => false, "show_tags" => false }
  }
  Jekyll::Site.new(config).process
  blog = File.read(File.join(dest, "blog.html"))
  anonymous = post.call("anonymous")
  if anonymous.match?(/data-jackal-cover|legacy-|Legacy |jackal-full-width|min read|Updated <time/)
    abort "Unexpected Beautiful Jekyll Next front matter"
  end
  abort "Legacy front matter produced a thumbnail" if blog.include?("legacy-")
  news = post.call("news")
  abort "Site sharing list ignored" unless share_platforms(post.call("first")) == %w[reddit bluesky]
  abort "Post sharing list ignored" unless share_platforms(news) == %w[x email]
  abort "Post sharing opt-out ignored" if post.call("release").include?('class="jackal-share"')
  ["jackal-full-width", "1 min read", "github/stars/example/news", "/project/news.css?",
   'integrity="test-integrity" crossorigin="anonymous"'].each do |fragment|
    abort "Missing post detail #{fragment}" unless news.include?(fragment)
  end
  abort "Script order changed" unless news.match?(%r{/project/dependency\.js\?.*?/project/news\.js\?}m)
  abort "Missing single cover caption" unless post.call("offset").include?("<figcaption>Dawn &amp; dusk</figcaption>")
  { "offset" => "offset.jpg", "news" => "news.png" }.each do |slug, thumbnail|
    abort "Wrong thumbnail for #{slug}" unless blog.include?(%(src="/project/#{thumbnail}"))
  end
  social_images = { "offset" => "offset.jpg", "news" => "share.jpg", "team" => "team.jpg", "anonymous" => "site.jpg" }
  social_images.each do |slug, share|
    %w[og:image twitter:image].each do |key|
      expected = %(="#{key}" content="https://example.org/project/#{share}")
      abort "Wrong #{key} for #{slug}" unless post.call(slug).include?(expected)
    end
  end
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
