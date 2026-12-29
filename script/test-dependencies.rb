# frozen_string_literal: true

require "bundler"
require "yaml"

theme = Gem.loaded_specs.fetch("jekyll-theme-jackal")
jekyll = theme.runtime_dependencies.find { |dependency| dependency.name == "jekyll" }
version = Gem.loaded_specs.fetch("jekyll").version
abort "Jackal must require exactly Jekyll #{version}" unless jekyll&.requirement == Gem::Requirement.new(version)

# Check the declared requirements, including Windows-only gems, even on Linux.
direct = Bundler.load.dependencies.reject { |dependency| dependency.name == theme.name }
(direct + theme.runtime_dependencies).each do |dependency|
  abort "Pin #{dependency.name} to an exact version" unless dependency.requirement.exact?
end

licenses = YAML.safe_load_file("_data/jackal/licenses.yml")
bundler_version = Bundler.locked_gems.bundler_version.to_s
unless licenses.dig("theme", "bundler", "version") == bundler_version
  abort "Bundler attribution must match Gemfile.lock (#{bundler_version})"
end
