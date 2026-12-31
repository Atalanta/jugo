require 'jugo'
require 'tmpdir'

RSpec.describe 'Encoding an FT8 recording' do
  it 'writes a WAV file that decodes to the original message' do
    message = Jugo::Message.encode('CQ 2E0IHM IO90')

    Dir.mktmpdir do |directory|
      path = File.join(directory, 'tx.wav')
      Jugo::Encoder.new.encode(message, audio_frequency: 1500, path: path)

      expect(Jugo::Decoder.new.decode(path).map(&:message)).to eq([message])
    end
  end
end
