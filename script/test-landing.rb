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
        palette: coral
        default_theme: dark
        action: {label: Install, url: '#install'}
        footer:
          links:
            - {label: Support, url: /support/, scope: umbrella}
      hero:
        layout: #{layout}
        image: {src: /banner.jpg}
        devices: {src: /screen.jpg}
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
    "jackal" => { "external_links_new_tab" => false }
  )
  Jekyll::Site.new(config).process
  markers = { "centered" => "wrap hero-content", "illustrated" => "hero-art", "devices" => "stream-scene" }
  markers.each do |layout, marker|
    html = File.read(File.join(dir, "_site", "#{layout}.html"))
    [marker, "hero--#{layout}", 'class="header-action"', 'href="#install"', 'href="/parent/support/"',
     'data-default-theme="dark"', 'class="steps"', "Films &amp; shows", 'data-external-links-new-tab="false"',
     "/parent/example/assets/jackal/palettes/coral.css", "/parent/example/assets/jackal/platforms.svg?v=",
     '#android"'].each do |fragment|
      abort "Missing #{fragment} on #{layout} landing page" unless html.include?(fragment)
    end
  end
end
