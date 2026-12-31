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
      env = { 'GEM_HOME' => directory, 'GEM_PATH' => directory, 'RUBYLIB' => nil }
      run(env, 'gem', 'install', '--local', '--no-document', package)

      output = run(env, RbConfig.ruby, '-rjugo', '-e', 'puts Jugo.name', chdir: directory)
      expect(output.strip).to eq('Jugo')
    end
  end
end
