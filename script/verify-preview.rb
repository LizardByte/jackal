# frozen_string_literal: true

require "json"

INDEX_FILE = "index.html"

site_dir, baseurl, origin = ARGV
abort "Usage: ruby script/verify-preview.rb SITE_DIR BASEURL ORIGIN [--paginated]" unless origin
paginated = ARGV.include?("--paginated")

def require_fragment(html, fragment)
  abort "Missing rendered fragment: #{fragment}" unless html.include?(fragment)
end

def read_page(site_dir, path)
  html = File.read(File.join(site_dir, path), encoding: "UTF-8")
  abort "Unexpected source markup in #{path}" if html.include?("Liquid Exception:") || html.include?("{% include")
  html
end

post_path = "2026-01-01-a-home-for-each-project/"
showcase_path = "blog/markdown-showcase/"
pages = [INDEX_FILE] + %w[catalog/index.html
           blog/index.html about/index.html getting-started/index.html examples/index.html
           examples/community/index.html examples/product/index.html
           search/index.html tags/index.html 404.html] + ["#{post_path}index.html", "#{showcase_path}index.html"]

pages << "blog/page2/index.html" if paginated

home = read_page(site_dir, INDEX_FILE)
version = home[%r{/assets/jackal/landing\.css\?v=(\d+)"}, 1]
abort "Missing version on local styles" unless version

# Live sites can be link destinations, but the example must supply its own assets.
Dir.glob(File.join(site_dir, "**", "*.{html,js,css}")).each do |file|
  source = File.read(file, encoding: "UTF-8")
  source = source.gsub("#{origin}#{baseurl}/", "/")
  source = source.gsub(/<a\s[^>]*>/i, "") if file.end_with?(".html")
  if source.match?(%r{https?://[a-z0-9.-]+\.lizardbyte\.dev/}i)
    abort "Example depends on a live site asset in #{file}"
  end
end

catalogs = Dir.glob(File.join(site_dir, "assets/jackal/locales/*.json")).map { |file| File.basename(file, ".json") }
abort "Missing shared language catalogs" if catalogs.empty?
pages.each do |path|
  html = read_page(site_dir, path)
  abort "Expected one page title on #{path}" unless html.scan(%r{<title>[^<]+</title>}).size == 1
  require_fragment(html, %(href="#{baseurl}/assets/jackal/landing.css?v=#{version}"))
  require_fragment(html, %(src="#{baseurl}/assets/jackal/landing/theme.js"))
  require_fragment(html, %(src="#{baseurl}/assets/jackal/links.js"))
  require_fragment(html, 'class="wrap header-inner"')
  abort "Expected a single theme button in #{path}" unless html.scan('class="theme-toggle"').size == 1
  require_fragment(html, %(href="#{baseurl}/assets/jackal/jackal.css?v=#{version}"))
  require_fragment(html, 'class="umbrella"')
  require_fragment(html, %(src="#{baseurl}/assets/example/lizardbyte.svg"))
  require_fragment(html, 'href="https://app.lizardbyte.dev/support/"')
  social = html[%r{</div>\s*(<nav class="jackal-social".*?</nav>)\s*</footer>}m, 1]
  abort "Expected a separate social row in the footer on #{path}" unless social
  %w[rss discord facebook github patreon reddit x youtube].each do |icon|
    require_fragment(social, %(href="#{baseurl}/assets/jackal/social.svg##{icon}"))
  end
  require_fragment(social, 'href="https://github.com/LizardByte"')
  require_fragment(html, %(src="#{baseurl}/assets/jackal/i18n.js?v=#{version}"))
  require_fragment(html, "i18next.min.js")
  abort "Expected one language menu on #{path}" unless html.scan("data-jackal-language").size == 1
  picker = html[%r{<select data-jackal-language>.*?</select>}m].to_s
  languages = picker.scan(/<option value="([^"]+)"/).flatten.sort
  abort "Incomplete language menu on #{path}" unless languages == (catalogs + ["en"]).sort
  catalogs.each { |id| require_fragment(picker, %(data-theme="#{baseurl}/assets/jackal/locales/#{id}.json?v=#{version}")) }
  require_fragment(html, 'data-i18n="jackal.edit"')
  public_path = path.delete_suffix(INDEX_FILE)
  require_fragment(html, %(rel="canonical" href="#{origin}#{baseurl}/#{public_path}"))
  require_fragment(html, %(href="#{baseurl}/feed.xml"))
end

jackal_icon = "#{baseurl}/assets/example/jackal.svg"
require_fragment(home, %(<link rel="icon" href="#{jackal_icon}">))
require_fragment(home, %(src="#{jackal_icon}"))
require_fragment(home, 'class="hero hero--centered"')
require_fragment(home, 'class="client-grid jackal-section-cards"')
require_fragment(home, %(href="#{baseurl}/#{post_path}"))
require_fragment(home, %(href="#{baseurl}/examples/"))
require_fragment(home, %(href="#{baseurl}/getting-started/"))
abort "The homepage should use the theme styles" if home.match?(%r{href="[^"]*/assets/example/[^"]+\.css})
%w[community product].each do |demo|
  require_fragment(home, %(class="jackal-gallery-link" href="#{baseurl}/examples/#{demo}/"))
end

about = read_page(site_dir, "about/index.html")
require_fragment(about, "jackal-section--callout")
require_fragment(about, "jackal-section--named-callout")
require_fragment(about, "Try Jackal on your site")
require_fragment(about, %(href="#{baseurl}/getting-started/">Read the setup guide))
guide = read_page(site_dir, "getting-started/index.html")
abort "Callout leaked onto an unrelated page" if guide.include?("Try Jackal on your site")
require_fragment(guide, 'data-jackal-gallery="Example layouts"')
require_fragment(guide, 'alt="Maple Makers community homepage"')
require_fragment(guide, %(href="#{baseurl}/assets/example/trail-ledger-preview.jpg"))
require_fragment(guide, %(src="#{baseurl}/assets/jackal/lightbox.js"))
viewer = guide[/<dialog class="jackal-lightbox".*?<figure>(.*?)<\/figure>/m, 1].to_s
abort "Expected navigation beside the screenshot" unless viewer.match?(/data-previous.*?<img .*?data-next/m)
abort "Lightbox loaded on a page without a gallery" if home.include?('lightbox.js')

gallery = read_page(site_dir, "examples/index.html")
%w[sunshine themerr koko].each do |project|
  require_fragment(gallery, %(href="https://#{project}.lizardbyte.dev/"))
  abort "Unexpected duplicate example for #{project}" if File.exist?(File.join(site_dir, project, INDEX_FILE))
end
%w[/ /GameDB/ /dashboard/ /libvirtualhid/].each do |path|
  require_fragment(gallery, %(href="https://app.lizardbyte.dev#{path}"))
end
%W[examples/community/ examples/product/ #{showcase_path} catalog/].each do |path|
  require_fragment(gallery, %(href="#{baseurl}/#{path}"))
end
require_fragment(gallery, 'data-jackal-carousel')
require_fragment(gallery, 'data-carousel-interval="7"')
require_fragment(gallery, %(src="#{baseurl}/assets/jackal/carousel.js"))
require_fragment(gallery, %(src="#{baseurl}/assets/example/maple-makers-preview.jpg"))
require_fragment(gallery, %(src="#{baseurl}/assets/example/trail-ledger-preview.jpg"))
abort "Carousel script loaded outside the gallery" if home.include?("carousel.js")

community = read_page(site_dir, "examples/community/index.html")
require_fragment(community, %(href="#{baseurl}/assets/example/maple-makers.css?v=#{version}"))
require_fragment(community, 'id="workshops"')
require_fragment(community, 'id="visit"')
require_fragment(community, %(src="#{baseurl}/assets/example/workshop.svg"))
require_fragment(community, 'id="membership"')

product = read_page(site_dir, "examples/product/index.html")
require_fragment(product, %(href="#{baseurl}/assets/example/trail-ledger.css?v=#{version}"))
require_fragment(product, 'class="jackal-faq"')
require_fragment(product, %(src="#{baseurl}/assets/example/ridge.svg"))
require_fragment(product, %(href="#{baseurl}/assets/example/field-note.md" download))
require_fragment(product, %(href="#{baseurl}/#{showcase_path}"))

multi_cover = read_page(site_dir, "#{post_path}index.html")
require_fragment(multi_cover, 'data-jackal-cover')
require_fragment(multi_cover, '<title>A home for each project · Jackal</title>')
require_fragment(multi_cover, '<figure data-carousel-track>')
require_fragment(multi_cover, 'data-carousel-controls')
require_fragment(multi_cover, 'data-carousel-interval="5"')
require_fragment(multi_cover, 'aria-label="Pause slideshow"')
require_fragment(multi_cover, %(src="#{baseurl}/assets/jackal/carousel.js"))
require_fragment(multi_cover, %(<img src="#{baseurl}/assets/example/maple-makers-preview.jpg"))
require_fragment(multi_cover, %(property="og:image" content="#{origin}#{baseurl}/assets/example/maple-makers-preview.jpg"))
require_fragment(multi_cover, %(name="twitter:image" content="#{origin}#{baseurl}/assets/example/maple-makers-preview.jpg"))
require_fragment(multi_cover, 'alt="The Trail Ledger site"')
require_fragment(multi_cover, "<figcaption>Maple Makers shares workshop dates and membership details.</figcaption>")
require_fragment(multi_cover, "<figcaption>Trail Ledger keeps route notes and field guides together.</figcaption>")

showcase = read_page(site_dir, "#{showcase_path}index.html")
%w[<blockquote> <table> <pre <sup].each { |fragment| require_fragment(showcase, fragment) }
require_fragment(showcase, %(src="#{jackal_icon}"))
require_fragment(showcase, %(property="og:image" content="#{origin}#{baseurl}/assets/example/trail-ledger-preview.jpg"))
require_fragment(showcase, 'name="twitter:card" content="summary_large_image"')
require_fragment(showcase, 'data-jackal-cover')
require_fragment(showcase, %(src="#{baseurl}/assets/example/ridge.svg"))
require_fragment(showcase, 'role="tablist" aria-label="Route table"')
require_fragment(showcase, %(href="#{baseurl}/assets/example/field-note.md"))
abort "Single cover has navigation" if showcase.include?("data-carousel-controls")
abort "Unexpected cover caption" if showcase.include?("jackal-cover-slide")
require_fragment(showcase, "Jackal maintainers")
require_fragment(showcase, "Trail Ledger")
require_fragment(showcase, " min read")
require_fragment(showcase, %(href="#{baseurl}/tags/#markdown"))
require_fragment(showcase, %(rel="prev" href="#{baseurl}/#{post_path}"))
[showcase, multi_cover].each do |article|
  share = article[%r{<nav class="jackal-share".*?</nav>}m].to_s
  %w[bluesky facebook linkedin reddit x email].each do |icon|
    require_fragment(share, %(href="#{baseurl}/assets/jackal/social.svg##{icon}"))
  end
end
require_fragment(showcase, 'data-code-dark="slate"')

blog = read_page(site_dir, "blog/index.html")
showcase_row = blog[%r{<article class="jackal-post-card">.*?</article>}m].to_s
["Markdown showcase", "A morning hike along the creek", "Jackal maintainers", "Trail Ledger",
 " min read", "Read more", "January 2, 2026", "January 5, 2026"].each do |detail|
  require_fragment(showcase_row, detail)
end
require_fragment(showcase, "January 5, 2026")
require_fragment(blog, 'class="jackal-post-thumbnail"')
require_fragment(blog, 'class="jackal-post-list"')
if paginated
  require_fragment(blog, %(rel="next" href="#{baseurl}/blog/page2/"))
  require_fragment(blog, "Page 1 of 2")
  older_posts = read_page(site_dir, "blog/page2/index.html")
  require_fragment(older_posts, %(rel="prev" href="#{baseurl}/blog/"))
  require_fragment(older_posts, "Page 2 of 2")
  older_cards = older_posts.scan(%r{<article class="jackal-post-card">.*?</article>}m)
  abort "Expected one older post" unless older_cards.size == 1
  require_fragment(older_cards.first, %(href="#{baseurl}/#{post_path}"))
  abort "Pagination repeated a newer post" if older_cards.first.include?(%(href="#{baseurl}/#{showcase_path}"))
else
  abort "Expected both posts on the first page" unless blog.scan('class="jackal-post-card"').size == 2
end

first_cover = paginated ? older_posts : blog
require_fragment(first_cover, %(src="#{baseurl}/assets/example/maple-makers-preview.jpg"))
require_fragment(first_cover, "<p>See how a neighborhood workshop and a trail journal use different layouts, palettes and navigation in a single Jekyll build.</p>")

archive = read_page(site_dir, "tags/index.html")
require_fragment(archive, 'id="markdown"')
abort "Expected one examples tag" unless archive.scan(/<section id="examples">/i).size == 1
examples = archive[/<section id="examples">.*?<\/section>/m].to_s
require_fragment(examples, %(href="#{baseurl}/#{post_path}"))
require_fragment(examples, %(href="#{baseurl}/#{showcase_path}"))
require_fragment(read_page(site_dir, "#{post_path}index.html"), %(href="#{baseurl}/tags/#examples"))
require_fragment(archive, %(href="#{baseurl}/#{showcase_path}"))
not_found = read_page(site_dir, "404.html")
require_fragment(not_found, 'name="robots" content="noindex"')
require_fragment(not_found, '<h1>Page not found</h1>')
require_fragment(not_found, 'class="jackal-error-copy"')
require_fragment(not_found, %(class="jackal-error-image" src="#{baseurl}/assets/example/404.gif"))
require_fragment(not_found, %(href="#{baseurl}/">Return home</a>))
require_fragment(not_found, %(href="#{baseurl}/search/"))
search = read_page(site_dir, "search/index.html")
require_fragment(home, 'class="jackal-search-dialog" aria-label="Site search" closedby="any"')
require_fragment(home, 'aria-label="Close search"')
require_fragment(home, 'title="Close search">×</button>')
require_fragment(guide, 'aria-label="Close gallery"')
abort "Unexpected dialog close button on search page" if search.include?('aria-label="Close search"')
require_fragment(home, %(method="get" role="search" action="#{baseurl}/search/"))
dialog = home[/<dialog class="jackal-search-dialog".*?<\/dialog>/m].to_s
require_fragment(dialog, 'type="submit">Search</button>')
abort "Duplicate search action" if dialog.match?(/<a\b/)
require_fragment(home, 'data-overlay="true"')
abort "Duplicate search forms" unless [home, search].all? { |html| html.scan('id="jackal-query"').size == 1 }
abort "Overlay rendered on search page" if search.include?("jackal-search-dialog")
require_fragment(guide, 'role="tablist"')
require_fragment(guide, 'class="jackal-notice admonition tip')
require_fragment(guide, %(src="#{baseurl}/assets/jackal/tabs.js"))
abort "Unexpected tabs on search page" if search.include?("/assets/jackal/tabs.js")
require_fragment(search, %(src="#{baseurl}/assets/jackal/search.js?v=#{version}"))
require_fragment(search, %(src="#{baseurl}/assets/jackal/clear-search.js?v=#{version}"))
require_fragment(search, %(href="#{baseurl}/assets/jackal/clear-search.css?v=#{version}"))
require_fragment(search, %(data-search-index="#{baseurl}/search-index.json"))
%w[system light dark].each do |mode|
  require_fragment(search, %(data-theme-icon="#{mode}"))
end
require_fragment(search, '<output id="jackal-search-status" for="jackal-query">')

search_entries = JSON.parse(File.read(File.join(site_dir, "search-index.json"), encoding: "UTF-8"))
abort "Search index includes excluded pages" if search_entries.any? { |entry| entry.fetch("url").end_with?("/404.html") }
search_paths = search_entries.map { |entry| entry.fetch("url") }
abort "Search index contains duplicate URLs" unless search_paths.uniq == search_paths
search_post = search_entries.find { |entry| entry.fetch("url") == "#{baseurl}/#{showcase_path}" }
abort "Search index is missing post content" unless search_post&.fetch("text")&.include?("Morning loop")
community_entry = search_entries.find { |entry| entry.fetch("url") == "#{baseurl}/examples/community/" }
abort "Missing card text" unless community_entry&.fetch("text")&.include?("Woodworking")
["/search/", "/blog/page2/"].each do |path|
  abort "Unexpected search result #{path}" if search_paths.include?("#{baseurl}#{path}")
end
catalog_entry = search_entries.find { |entry| entry.fetch("url") == "#{baseurl}/catalog/" }
abort "Missing data in search" unless catalog_entry&.fetch("text")&.include?("Sunshine")
abort "Liquid in search" if catalog_entry.fetch("text").include?("site.data.catalog")
abort "Missing catalog introduction" unless catalog_entry.fetch("text").include?("release links")
abort "Markup in catalog search text" if catalog_entry.fetch("text").include?("href")
abort "Search index is missing pages" unless search_paths.include?("#{baseurl}/about/")

feed = read_page(site_dir, "feed.xml")
require_fragment(feed, '<rss version="2.0"')
require_fragment(feed, "<link>#{origin}#{baseurl}/#{showcase_path}</link>")
require_fragment(feed, %(<guid isPermaLink="true">#{origin}#{baseurl}/#{showcase_path}</guid>))
require_fragment(feed, %(<atom:link href="#{origin}#{baseurl}/feed.xml"))
abort "Feed must include RFC 822 publication dates" unless feed.match?(%r{<pubDate>\w{3}, \d{1,2} \w{3} \d{4} \d{2}:\d{2}:\d{2} [+-]\d{4}</pubDate>})
sitemap = read_page(site_dir, "sitemap.xml")
require_fragment(sitemap, "<loc>#{origin}#{baseurl}/#{showcase_path}</loc>")
abort "Sitemap includes the 404 page" if sitemap.include?("/404.html")

require_fragment(guide, "language-yaml")
require_fragment(guide, "bundle exec jekyll serve")

platforms = read_page(site_dir, "assets/jackal/platforms.svg")
%w[windows linux apple freebsd android].each do |platform|
  require_fragment(platforms, %(<symbol id="#{platform}"))
end

catalog = read_page(site_dir, "catalog/index.html")
require_fragment(catalog, %(src="#{baseurl}/assets/example/catalog.js?v=#{version}"))
require_fragment(catalog, %(src="#{baseurl}/assets/jackal/clear-search.js?v=#{version}"))
require_fragment(catalog, %(href="#{baseurl}/catalog/index.json"))
require_fragment(catalog, 'class="jackal-wrap jackal-catalog jackal-full-width"')
require_fragment(catalog, 'class="jackal-prose"')
require_fragment(catalog, 'data-catalog-toolbar')
require_fragment(catalog, "Download catalog JSON")
require_fragment(catalog, 'data-lucide="search"')
require_fragment(catalog, 'class="jackal-icon fa-solid fa-tag"')
require_fragment(catalog, %(src="#{baseurl}/assets/jackal/lucide-init.js?v=#{version}"))
%w[lucide font-awesome].each do |name|
  library = "https://cdnjs.cloudflare.com/ajax/libs/#{name}/"
  require_fragment(catalog, library)
  abort "Unnecessary icon library on home page" if home.include?(library)
end

orgs = JSON.parse(File.read(File.join(site_dir, "catalog/index.json"))).map { |entry| entry.fetch("organization") }
abort "Catalog JSON contains unexpected organizations" unless orgs.sort == %w[KokoStreamTV SunshineStream Themerr]

%w[assets/jackal/jackal.css assets/jackal/components.css assets/jackal/landing/theme.js assets/jackal/landing.css
   assets/jackal/landing/chrome.css assets/jackal/landing/sections.css assets/jackal/fonts/manrope.woff2
   assets/example/404.gif assets/example/sunshine.svg assets/example/koko.svg assets/example/themerr-icon.png
   assets/example/jackal.svg assets/example/catalog.js assets/example/maple-makers.css
   assets/example/trail-ledger.css assets/example/jackal-theme.jpg assets/jackal/search.js
   assets/example/maple.svg assets/example/trail.svg assets/example/lizardbyte.svg
   assets/example/workshop.svg assets/example/ridge.svg assets/example/field-note.md
   assets/jackal/clear-search.js assets/jackal/clear-search.css assets/jackal/lucide-init.js
   assets/example/maple-makers-preview.jpg assets/example/trail-ledger-preview.jpg assets/jackal/social.svg
   assets/jackal/carousel.js assets/jackal/lightbox.js assets/jackal/lightbox.css assets/jackal/cover.css
   assets/jackal/links.js].each do |path|
  abort "Missing static asset #{path}" unless File.file?(File.join(site_dir, path))
end

puts "Verified #{pages.size} pages, their URLs and assets, and the feed, sitemap, search index, and catalog."
