require_relative "src/edward"

Gem::Specification.new do |s|
  s.name        = "mr-edward"
  s.version     = Edward::VERSION
  s.summary     = "Static site generator"
  s.authors     = ["Rein Fernhout"]
  s.homepage    = "https://github.com/LevitatingBusinessMan/edward"
  s.license     = "MIT"
  s.files       = Dir["src/*"]
  s.executables << "edward"
  s.required_ruby_version = ">= 4.0"
  s.add_runtime_dependency("tilt", ["~> 2.7.0"])
  s.add_runtime_dependency("webrick", ["~> 1.9"])
  s.add_runtime_dependency("listen", ["~> 3.10"])
  s.add_runtime_dependency("deep_merge", ["~> 1.2"])
end
