require 'open3'
require 'tmpdir'

RSpec.describe 'The Jugo gem' do
  it 'loads in a Ruby application outside the checkout' do
    Dir.mktmpdir do |directory|
      package = File.join(directory, 'jugo.gem')
      output, status = Open3.capture2e('gem', 'build', 'jugo.gemspec', '--output', package)
      expect(status).to be_success, output

      output, status = Open3.capture2e('gem', 'install', '--local', '--no-document',
                                      '--install-dir', directory, package)
      expect(status).to be_success, output

      output, status = Open3.capture2e(
        { 'GEM_HOME' => directory, 'GEM_PATH' => directory, 'RUBYLIB' => nil },
        RbConfig.ruby, '-rjugo', '-e', 'puts Jugo.name', chdir: directory
      )
      expect(status).to be_success, output
      expect(output.strip).to eq('Jugo')
    end
  end
end
