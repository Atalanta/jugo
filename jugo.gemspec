require_relative 'lib/jugo/version'

Gem::Specification.new do |spec|
  spec.name = 'jugo'
  spec.version = Jugo::VERSION
  spec.authors = ['Atalanta Systems Ltd']
  spec.summary = 'FT4 and FT8 for Ruby'
  spec.homepage = 'https://github.com/Atalanta/jugo'
  spec.license = 'BSD-2-Clause'
  spec.required_ruby_version = '>= 3.2'
  spec.files = Dir['lib/**/*.rb', 'ext/*.{c,h}', 'LICENSE', 'NOTICE']
  spec.add_dependency 'fiddle', '~> 1.1'
end
