# frozen_string_literal: true

require_relative "lib/fftw3/version"

Gem::Specification.new do |spec|
  spec.name = "fftw3-ruby"
  spec.version = FFTW3::VERSION
  spec.authors = ["Yudai Takada"]
  spec.email = ["t.yudai92@gmail.com"]

  spec.summary = "Comprehensive Ruby FFI bindings for FFTW3"
  spec.description = "Comprehensive Ruby bindings for libfftw3 via FFI. " \
                     "Supports double/float/long_double/quad precision, " \
                     "Basic/Advanced/Guru/Guru64 interfaces, Wisdom, and threading."
  spec.homepage = "https://github.com/ydah/fftw3"
  spec.license = "MIT"
  spec.required_ruby_version = ">= 3.1.0"

  spec.metadata["homepage_uri"] = spec.homepage
  spec.metadata["source_code_uri"] = spec.homepage
  spec.metadata["changelog_uri"] = "#{spec.homepage}/blob/main/CHANGELOG.md"

  gemspec = File.basename(__FILE__)
  spec.files = IO.popen(%w[git ls-files -z], chdir: __dir__, err: IO::NULL) do |ls|
    ls.readlines("\x0", chomp: true).reject do |f|
      (f == gemspec) ||
        f.start_with?(*%w[bin/ Gemfile .gitignore .rspec spec/ .github/ .idea/])
    end
  end
  spec.bindir = "exe"
  spec.executables = spec.files.grep(%r{\Aexe/}) { |f| File.basename(f) }
  spec.require_paths = ["lib"]

  spec.add_dependency "bigdecimal"
  spec.add_dependency "ffi", "~> 1.15"
end
