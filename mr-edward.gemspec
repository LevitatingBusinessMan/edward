require_relative "src/version"

Gem::Specification.new do |s|
  s.name        = "mr-edward"
  s.version     = Edward::VERSION
  s.summary     = "Static site generator"
  s.authors     = ["Rein Fernhout"]
  s.homepage    = "https://github.com/LevitatingBusinessMan/edward"
  s.license     = "MIT"
  s.files       = Dir["src/*", "README.adoc", "LICENSE"]
  s.executables << "edward"
  s.required_ruby_version = ">= 4.0"
  s.add_dependency("tilt", ["~> 2.7.0"])
  s.add_dependency("webrick", ["~> 1.9"])
  s.add_dependency("listen", ["~> 3.10"])
  s.add_dependency("deep_merge", ["~> 1.2"])
end
