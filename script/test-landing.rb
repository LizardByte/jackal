# frozen_string_literal: true

require "jekyll"
require "tmpdir"

# Exercise the optional landing layouts without shipping copies of other sites.
Dir.mktmpdir("jackal-landing") do |dir|
  %w[centered illustrated devices].each do |layout|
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
        logo_only: true
        round_logo: true
        default_theme: dark
        action: {label: Install, url: '#install'}
        footer:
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
  markers = { "centered" => "wrap hero-content", "illustrated" => "hero-art", "devices" => "stream-scene" }
  markers.each do |layout, marker|
    html = File.read(File.join(dir, "_site", "#{layout}.html"))
    ["--jackal-paper: #fff;", "--jackal-accent: #fd6;", 'url("/parent/example/footer.png")',
     "data-round-logo", "data-wordmark", 'class="jackal-visually-hidden">Sample'].each do |fragment|
      abort "Missing branding #{fragment}" unless html.include?(fragment)
    end
    abort "Unexpected landing title" unless html.scan(%r{<title>(.*?)</title>}).flatten == ["Sample"]
    abort "Brand link overrides the wordmark" if html.match?(/<a class="brand"[^>]*aria-label=/)
    abort "Missing illustration alt" if layout == "illustrated" && !html.include?('alt="Sunrise &amp; mountains"')
    if layout == "devices" && html.scan('alt="Desktop &amp; handheld"').size != 1
      abort "Expected one accessible description of the device scene"
    end
    [marker, "hero--#{layout}", 'class="header-action"', 'href="#install"', 'href="/parent/support/"',
     'href="/parent/example/go/?to=https://example.org"', 'href="/parent/go/?to=https://example.org"',
     'href="/parent/example/go/#https://example.org"',
     'data-default-theme="dark"', 'class="steps"', "Films &amp; shows", 'data-external-links-new-tab="false"',
     "/parent/example/assets/jackal/palettes/coral.css", "/parent/example/assets/jackal/platforms.svg?v=",
     '#android"'].each do |fragment|
      abort "Missing #{fragment} on #{layout} landing page" unless html.include?(fragment)
    end
  end
end
