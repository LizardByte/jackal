# frozen_string_literal: true

require "jekyll"
require "tmpdir"

def check_navbar(html, pinned:, compact:)
  header = html[/<header\b[^>]*>/]
  abort "Missing navbar" unless header
  abort "Navbar marked ready before measurement" if header.include?("data-jackal-navbar-ready")
  abort "Expected pin_navbar=#{pinned}" unless header.include?("data-pin-navbar") == pinned
  abort "Expected compact_on_scroll=#{compact}" unless header.include?("data-compact-on-scroll") == compact
end

# Exercise the optional landing layouts without shipping copies of other sites.
Dir.mktmpdir("jackal-landing") do |dir|
  Dir.mkdir(File.join(dir, "_includes"))
  File.write(File.join(dir, "_includes/control.html"), "<button>Extra action</button>")
  File.write(File.join(dir, "minimal.html"), "---\nlayout: minimal\ntitle: Standalone\n---\nTool content")
  File.write(File.join(dir, "normal.html"), <<~HTML)
    ---
    layout: page
    title: Full
    navbar_extra: [control.html]
    ---
    <aside>{% include jackal/close-button.html id="close-panel" label="Close news & events" %}</aside>
  HTML

  %w[home product].each do |layout|
    File.write(File.join(dir, "#{layout}.md"), <<~MARKDOWN)
      ---
      layout: #{layout}
      title: Example
      sections:
        - type: callout
          title: Section callout
      ---
      A **Markdown** introduction.
    MARKDOWN
  end

  layouts = {
    "centered" => { marker: "wrap hero-content", logo_only: true, round_logo: false },
    "illustrated" => { marker: "hero-art", logo_only: false, round_logo: true },
    "devices" => { marker: "stream-scene", logo_only: true, round_logo: true },
  }
  layouts.each do |layout, options|
    File.write(File.join(dir, "#{layout}.html"), <<~HTML)
      ---
      layout: landing
      title: Sample
      umbrella:
        name: Parent
        url: /parent
      product:
        name: Sample Project
        wordmark: Sample
        wordmark_suffix: "."
        palette: coral
        logo: /logo.svg
        logo_size: 44
        logo_only: #{options[:logo_only]}
        round_logo: #{options[:round_logo]}
        default_theme: dark
        action: {label: Install, url: '#install'}
        footer:
          style: inline
          logo_size: 36
          links:
            - {label: Support, url: /support/, scope: umbrella}
            - {label: Project, url: '/go/?to=https://example.org'}
            - {label: Parent, url: '/go/?to=https://example.org', scope: umbrella}
            - {label: Section, url: '/go/#https://example.org'}
      hero:
        layout: #{layout}
        image: {src: /banner.jpg, alt: "Sunrise & mountains"}
        devices: {src: /screen.jpg, alt: "Desktop & handheld"}
      sections:
        - type: steps
          items:
            - {title: Install, description: Run the installer.}
        - type: media
          items:
            - {title: Films & shows}
      ---
      {% include jackal/platform-icon.html name="android" %}
    HTML
  end

  config = Jekyll.configuration(
    "source" => dir, "destination" => File.join(dir, "_site"), "quiet" => true,
    "theme" => "jekyll-theme-jackal", "baseurl" => "/parent/example",
    "jackal" => { "external_links_new_tab" => false,
                  "colors" => { "light" => { "background" => "#fff" }, "dark" => { "accent" => "#fd6" } },
                  "backgrounds" => { "footer" => "/footer.png" } }
  )
  Jekyll::Site.new(config).process

  %w[home product].each do |layout|
    html = File.read(File.join(dir, "_site/#{layout}.html"))
    abort "Missing #{layout} introduction" unless html.include?("<strong>Markdown</strong>")
    abort "Missing #{layout} section callout" unless html.include?("jackal-section--callout")
    abort "Named callout styles leaked onto #{layout}" if html.include?("jackal-section--named-callout")
  end

  minimal = File.read(File.join(dir, "_site/minimal.html"))
  abort "Minimal layout contains navigation" if minimal.include?('class="site-header"')
  abort "Missing minimal content" unless minimal.include?("Tool content") && minimal.include?('href="/parent/example/"')
  normal = File.read(File.join(dir, "_site/normal.html"))
  abort "Missing navbar hook" unless normal.include?("Extra action")
  panel = normal[/<aside>.*?<\/aside>/m].to_s
  abort "Standalone close button must not submit a form" if panel.include?("<form")
  ['type="button"', 'id="close-panel"', 'aria-label="Close news &amp; events"', '×</button>'].each do |fragment|
    abort "Missing #{fragment} on the panel close button" unless panel.include?(fragment)
  end
  check_navbar(normal, pinned: true, compact: true)
  abort "Expected the default theme button" unless normal.include?('class="theme-toggle"')
  abort "Unexpected theme dropdown" if normal.include?("data-jackal-theme-select")

  layouts.each do |layout, options|
    html = File.read(File.join(dir, "_site", "#{layout}.html"))
    ["--jackal-paper: #fff;", "--jackal-accent: #fd6;", 'url("/parent/example/footer.png")'].each do |fragment|
      abort "Missing branding #{fragment}" unless html.include?(fragment)
    end
    if options[:round_logo]
      abort "Missing circular logos" unless html.scan("data-round-logo").size == 2
      abort "Wordmark sizing overrides circular crop" if html.include?("data-wordmark")
    else
      heights = html.scan(/--jackal-wordmark-height: (\d+)px/).flatten
      abort "Unexpected header and footer wordmark heights" unless heights == %w[44 36]
      abort "Missing wordmarks" unless html.scan("data-wordmark").size == 2
    end
    hidden_names = html.scan('class="jackal-visually-hidden">Sample').size
    abort "Unexpected brand label visibility" unless hidden_names == (options[:logo_only] ? 2 : 0)
    abort "Unexpected landing title" unless html.scan(%r{<title>(.*?)</title>}).flatten == ["Sample"]
    abort "Brand link overrides the wordmark" if html.match?(/<a class="brand"[^>]*aria-label=/)
    abort "Missing illustration alt" if layout == "illustrated" && !html.include?('alt="Sunrise &amp; mountains"')
    if layout == "devices" && html.scan('alt="Desktop &amp; handheld"').size != 1
      abort "Expected one accessible description of the device scene"
    end
    [options[:marker], "hero--#{layout}", 'class="header-action"', 'href="#install"', 'href="/parent/support/"',
     'href="/parent/example/go/?to=https://example.org"', 'href="/parent/go/?to=https://example.org"',
     'href="/parent/example/go/#https://example.org"',
     'data-default-theme="dark"', 'class="steps"', "Films &amp; shows", 'data-external-links-new-tab="false"',
     "/parent/example/assets/jackal/palettes/coral.css", "/parent/example/assets/jackal/platforms.svg?v=",
     '#android"'].each do |fragment|
      abort "Missing #{fragment} on #{layout} landing page" unless html.include?(fragment)
    end
  end

  config["title"] = "Demo"
  config["jackal"].merge!("theme_switcher" => { "style" => "dropdown" }, "title_separator" => " / ")
  [[true, false], [false, true], [false, false]].each do |pinned, compact|
    config["jackal"].merge!("pin_navbar" => pinned, "compact_on_scroll" => compact)
    Jekyll::Site.new(config).process
    normal = File.read(File.join(dir, "_site/normal.html"))
    check_navbar(normal, pinned: pinned, compact: compact)
    abort "Unexpected theme button" if normal.include?('class="theme-toggle"')
    ['data-jackal-theme-select', '<title>Full / Demo</title>'].each do |fragment|
      abort "Missing navigation option #{fragment}" unless normal.include?(fragment)
    end
  end
end
