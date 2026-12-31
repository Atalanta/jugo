require 'open3'
require 'tmpdir'

RSpec.describe 'The Jugo gem' do
  def run(*args, **options)
    output, status = Open3.capture2e(*args, **options)
    expect(status).to be_success, output
    output
  end

  it 'loads in a Ruby application outside the checkout' do
    Dir.mktmpdir do |directory|
      package = File.join(directory, 'jugo.gem')
      run('gem', 'build', 'jugo.gemspec', '--output', package)
      run('gem', 'install', '--local', '--no-document', '--install-dir', directory, package)

      env = { 'GEM_HOME' => directory, 'GEM_PATH' => directory, 'RUBYLIB' => nil }
      output = run(env, RbConfig.ruby, '-rjugo', '-e', 'puts Jugo.name', chdir: directory)
      expect(output.strip).to eq('Jugo')
    end
  end
end
