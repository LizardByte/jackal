# frozen_string_literal: true

require "jekyll"
require "tmpdir"

# Exercise the optional landing layouts without shipping copies of other sites.
Dir.mktmpdir("jackal-landing") do |dir|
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
end
