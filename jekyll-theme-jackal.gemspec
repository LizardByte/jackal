# frozen_string_literal: true

Gem::Specification.new do |spec|
  spec.name = "jekyll-theme-jackal"
  spec.version = "0.1.0"
  spec.authors = ["LizardByte"]
  spec.summary = "A shared Jekyll theme for organizations and their project sites."
  spec.homepage = "https://github.com/LizardByte/jackal"
  spec.licenses = %w[MIT BSD-2-Clause BSD-3-Clause CC-BY-4.0 OFL-1.1]
  spec.files = Dir.chdir(__dir__) do
    Dir.glob("{_data,_layouts,_includes,assets}/**/*").select { |path| File.file?(path) } +
      %w[README.md LICENSE docs/landing-notices.md docs/publishing.md]
  end
  spec.required_ruby_version = ">= 2.7"
  spec.add_runtime_dependency "jekyll", "4.4.1"
end
