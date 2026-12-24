# frozen_string_literal: true

require "jekyll"
require "tmpdir"

CLIENT_SCRIPT = "/client.js"

Dir.mktmpdir("jackal-comments") do |dir|
  %w[true false giscus utterances].each do |mode|
    File.write(File.join(dir, "#{mode}.html"), "---\nlayout: page\ncomments: #{mode}\n---\n")
  end
  config = Jekyll.configuration(
    "source" => dir, "destination" => File.join(dir, "_site"), "quiet" => true,
    "theme" => "jekyll-theme-jackal", "url" => "https://example.org", "baseurl" => "/site",
    "jackal" => {
      "giscus" => {
        "repo" => "group/forum", "repo_id" => "abc", "category_id" => "def",
        "hostname" => "discuss.example.org", "theme" => "/themes/dark.css"
      },
      "utterances" => { "repo" => "group/issues", "issue_term" => "title", "label" => "feedback" }
    }
  )
  Jekyll::Site.new(config).process
  read = ->(mode) { File.read(File.join(dir, "_site", "#{mode}.html")) }
  abort "Comments should be off" if read.call(false).include?(CLIENT_SCRIPT)
  %w[true giscus].each do |mode|
    html = read.call(mode)
    abort "Expected one provider" unless html.scan(CLIENT_SCRIPT).size == 1
    abort "Missing custom host" unless html.include?("https://discuss.example.org/client.js")
    abort "Rewrote a Giscus-hosted theme" unless html.include?('data-theme="/themes/dark.css"')
  end
  issues = read.call("utterances")
  abort "Expected only Utterances" unless issues.scan(CLIENT_SCRIPT).size == 1
  ["https://utteranc.es/client.js", 'repo="group/issues"', 'issue-term="title"', 'label="feedback"'].each do |fragment|
    abort "Missing #{fragment}" unless issues.include?(fragment)
  end

  config["jackal"]["giscus"]["theme_path"] = "/colors.css"
  Jekyll::Site.new(config).process
  abort "Missing site URL or base path" unless read.call(true).include?('data-theme="https://example.org/site/colors.css"')

  config["url"] = ""
  Jekyll::Site.new(config).process
  abort "Site asset sent to Giscus without a site URL" unless read.call(true).include?('data-theme="/themes/dark.css"')
end
