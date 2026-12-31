require 'jugo'
require 'tmpdir'

RSpec.describe Jugo::Encoder do
  let(:message) { Jugo::Message.encode('CQ 2E0IHM IO90') }

  it 'writes an FT8 WAV file that decodes to the original message' do
    Dir.mktmpdir do |directory|
      path = File.join(directory, 'tx.wav')
      described_class.new.encode(message, audio_frequency: 1500, path: path)

      expect(Jugo::Decoder.new.decode(path).map(&:message)).to eq([message])
    end
  end

  it 'writes an FT4 WAV file when the caller selects FT4' do
    Dir.mktmpdir do |directory|
      path = File.join(directory, 'tx.wav')
      described_class.new(mode: :ft4).encode(message, audio_frequency: 1500, path: path)

      expect(Jugo::Decoder.new(mode: :ft4).decode(path).map(&:message)).to eq([message])
    end
  end

  it 'passes the chosen transmit audio frequency to libjugo in hertz' do
    library = class_double('Jugo::LibJugo')
    encoder = described_class.new(library: library)
    audio_frequency_hz = 1275.5

    expect(library).to receive(:encode_wav).with(
      message.payload, mode: :ft8, audio_frequency: audio_frequency_hz, path: 'tx.wav'
    )

    encoder.encode(message, audio_frequency: audio_frequency_hz, path: 'tx.wav')
  end
end
