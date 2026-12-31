require 'open3'
require 'tmpdir'

RSpec.describe 'The Jugo gem' do
  it 'loads from an installation outside the checkout' do
    Dir.mktmpdir do |directory|
      package = File.join(directory, 'jugo.gem')
      build, status = Open3.capture2e('gem', 'build', 'jugo.gemspec', '--output', package)
      expect(status).to be_success, build

      install, status = Open3.capture2e('gem', 'install', '--local', '--no-document',
                                       '--install-dir', directory, package)
      expect(status).to be_success, install

      output, status = Open3.capture2e(
        { 'GEM_HOME' => directory, 'RUBYLIB' => nil },
        RbConfig.ruby, '-rjugo', '-e', 'puts Gem.loaded_specs.fetch("jugo").version == Jugo::VERSION',
        chdir: directory
      )
      expect(status).to be_success, output
      expect(output.strip).to eq('true')
    end
  end
end
