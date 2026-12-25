# frozen_string_literal: true

require "digest"
require "open3"

SCRIPTS_TEMPLATE = "scripts.html"

# Renovate's HTML manager pairs a cdnjs URL with the integrity attribute in the same tag.
assets = {
  "font-awesome" => "head.html",
  "i18next" => SCRIPTS_TEMPLATE,
  "lucide" => SCRIPTS_TEMPLATE,
  "mathjax" => SCRIPTS_TEMPLATE,
}

assets.each do |library, file|
  template = File.read(File.join(__dir__, "../_includes/jackal", file))
  prefix = "https://cdnjs.cloudflare.com/ajax/libs/#{library}/"
  tag = template.scan(/<(?:link|script)\s[^>]*>/).find { |item| item.include?(prefix) }
  url = tag&.[](/(?:href|src)="(#{Regexp.escape(prefix)}[^"]+)"/, 1)
  abort "Missing cdnjs URL for #{library} in #{file}" unless url

  bytes, status = Open3.capture2("curl", "--fail", "--silent", "--show-error",
                                "--retry", "2", "--max-time", "30", url, binmode: true)
  abort "Could not download #{url}" unless status.success?

  expected = "sha512-#{Digest::SHA512.base64digest(bytes)}"
  abort "Missing or stale integrity for #{url}" unless tag.include?(%(integrity="#{expected}"))
end
