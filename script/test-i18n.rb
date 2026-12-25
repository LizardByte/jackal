# frozen_string_literal: true

require "jekyll"
require "json"
require "tmpdir"

LANGUAGE_PICKER = "data-jackal-language"

def check_page(destination, name, enabled)
  html = File.read(File.join(destination, "#{name}.html"))
  abort "Missing escaped English fallback on #{name}" unless html.include?("Hikes &amp; trails")
  abort "Missing fallback label" unless html.include?("Unknown label")
  abort "Broken English data attribute" if html.include?("</script><bad>")
  markers = [LANGUAGE_PICKER, 'data-i18n="guide.title"', 'data-i18n="jackal.skip"',
             'i18next.min.js', '/project/assets/jackal/i18n.js?v=', 'data-origins=']
  markers.each do |marker|
    abort "#{name}: expected #{marker} enabled=#{enabled}" unless html.include?(marker) == enabled
  end
  return unless enabled

  abort "Localization must initialize before site scripts" unless html.index("/i18n.js?") < html.index("/site.js?")
  abort "Duplicate picker" unless html.scan(LANGUAGE_PICKER).size == 1
  abort "Missing translatable language label" unless html.include?('data-i18n="jackal.language">Language</span>')
  ['data-site="/project/assets/locales/pt-BR.json?v=', 'data-theme="/project/assets/jackal/locales/fr.json?v=',
   'data-site="/project/assets/locales/fr.json?v=', 'value="pt-BR"', 'lang="fr"',
   'data-i18n="links.guide"', 'data-i18n="jackal.theme.system"'].each do |marker|
    abort "Missing #{marker} on #{name}" unless html.include?(marker)
  end
  abort "Unrelated JSON offered as a locale" if html.include?('value="other"')
end

Dir.mktmpdir("jackal-i18n") do |dir|
  destination = File.join(dir, "_site")
  FileUtils.mkdir_p(File.join(dir, "_data/locales"))
  FileUtils.mkdir_p(File.join(dir, "assets/locales"))
  File.write(File.join(dir, "_data/locales/en.json"), JSON.generate(
    guide: { title: "Hikes & trails", special: "</script><bad>" }, links: { guide: "Walks" }
  ))
  %w[fr pt-BR].each { |id| File.write(File.join(dir, "assets/locales/#{id}.json"), "{}") }
  File.write(File.join(dir, "assets/other.json"), "{}")
  pages = { "inherit" => nil, "enabled" => true, "disabled" => false }
  pages.each do |name, setting|
    front = { "layout" => "landing", "hero" => { "title_i18n" => "guide.title" } }
    front["i18n"] = setting unless setting.nil?
    File.write(File.join(dir, "#{name}.html"), <<~HTML)
      #{front.to_yaml}---
      {% include jackal/text.html key="missing" text="Unknown label" %}
    HTML
  end
  File.write(File.join(dir, "minimal.html"), "---\nlayout: minimal\ni18n: true\n---\nStandalone")
  config = Jekyll.configuration(
    "source" => dir, "destination" => destination, "quiet" => true,
    "theme" => "jekyll-theme-jackal", "baseurl" => "/project",
    "jackal" => { "theme_switcher" => { "style" => "dropdown" }, "scripts" => ["/site.js"],
                  "product" => { "nav" => [{ "i18n" => "links.guide", "url" => "/guide/" }] } }
  )
  [nil, false, true].each do |site_setting|
    config["jackal"]["i18n"] = { "enabled" => site_setting } unless site_setting.nil?
    Jekyll::Site.new(config).process
    pages.each do |name, setting|
      check_page(destination, name, setting.nil? ? site_setting != false : setting)
    end
    minimal = File.read(File.join(destination, "minimal.html"))
    abort "Missing minimal picker" unless minimal.scan(LANGUAGE_PICKER).size == 1
  end
end
