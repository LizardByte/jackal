# frozen_string_literal: true

require "jekyll"

template = Liquid::Template.parse(File.read(File.expand_path("../_includes/jackal/post-summary.html", __dir__)))
def check_summary(template, expected, excerpt, content: excerpt, description: nil, limit: 32)
  post = { "excerpt" => excerpt, "content" => content, "description" => description }
  variables = { "include" => { "post" => post, "limit" => limit } }
  actual = template.render!(variables, filters: [Jekyll::Filters]).strip
  abort "Unexpected summary: #{actual.inspect}" unless actual == "<p>#{expected}</p>"
end

notice = "This is the final release of this plugin."
check_summary(template, notice, "<h2>Attention</h2>", content: "<p>[!WARNING]\n#{notice}</p>")
changes = "<h2>Changes</h2><ul><li>First <b>fix</b></li><li>Second fix</li><li>Third fix</li></ul>"
check_summary(template, "First fix · Second fix", changes)
check_summary(template, "Custom preview", changes, description: "Custom preview")
check_summary(template, "Two words…", "<p>Two words and more</p>", limit: 2)
check_summary(template, "x" * 219 + "…", "x" * 300)
