require 'open3'
require 'tmpdir'

RSpec.describe 'The Jugo gem' do
  it 'round trips FT4 and FT8 recordings outside the checkout' do
    Dir.mktmpdir do |directory|
      package = File.join(directory, 'jugo.gem')
      build, status = Open3.capture2e('gem', 'build', 'jugo.gemspec', '--output', package)
      expect(status).to be_success, build

      environment = { 'GEM_HOME' => directory, 'RUBYLIB' => nil }
      install, status = Open3.capture2e(environment, 'gem', 'install', '--local', '--no-document', package)
      expect(status).to be_success, install

      consumer = <<~RUBY
        require 'jugo'
        puts Gem.loaded_specs.fetch('jugo').version == Jugo::VERSION
        message = Jugo::Message.encode('CQ 2E0IHM IO90')
        [:ft4, :ft8].each do |mode|
          Jugo::Encoder.new(mode: mode).encode(message, frequency: 1500, path: 'cq.wav')
          puts Jugo::Decoder.new(mode: mode).decode('cq.wav').first.message.text
        end
      RUBY
      output, status = Open3.capture2e(environment, RbConfig.ruby, '-e', consumer, chdir: directory)
      expect(status).to be_success, output
      expect(output.lines(chomp: true)).to eq(['true', 'CQ 2E0IHM IO90', 'CQ 2E0IHM IO90'])
    end
  end
end
