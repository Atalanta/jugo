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

  it 'passes the chosen transmit audio frequency to libjugo in hertz' do
    library = class_double('Jugo::LibJugo')
    message = Jugo::Message.encode('CQ 2E0IHM IO90')
    audio_frequency_hz = 1275.5

    expect(library).to receive(:encode_wav).with(
      message.payload, mode: :ft8, audio_frequency: audio_frequency_hz, path: 'tx.wav'
    )

    Jugo::Encoder.new(library: library).encode(message, audio_frequency: audio_frequency_hz, path: 'tx.wav')
  end
end
