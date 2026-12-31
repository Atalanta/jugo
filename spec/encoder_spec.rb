require 'jugo'
require 'tmpdir'

RSpec.describe Jugo::Encoder do
  let(:cq) { 'CQ 2E0IHM IO90' }
  let(:message) { Jugo::Message.pack(cq) }

  def recorded_messages(input, encoder, decoder)
    Dir.mktmpdir do |directory|
      path = File.join(directory, 'tx.wav')
      encoder.encode(input, audio_frequency: 1500, path: path)
      decoder.decode(path).map(&:message)
    end
  end

  it 'rejects an integer as an output path' do
    expect { described_class.new.encode(message, audio_frequency: 1500, path: 0) }
      .to raise_error(TypeError)
  end

  it 'identifies an audio frequency above the 6 kHz Nyquist limit' do
    Dir.mktmpdir do |directory|
      path = File.join(directory, 'tx.wav')
      expect { described_class.new.encode(message, audio_frequency: 7000, path: path) }
        .to raise_error(ArgumentError, /7000 Hz/)
    end
  end

  it 'identifies the output path and libjugo error when writing fails' do
    Dir.mktmpdir do |directory|
      path = File.join(directory, 'missing', 'tx.wav')
      expect { described_class.new.encode(message, audio_frequency: 1500, path: path) }
        .to raise_error(IOError, /tx\.wav.*JUGO_AUDIO_ERROR/)
    end
  end

  it 'writes a WAV file directly from a packed payload' do
    encoder = described_class.new
    decoder = Jugo::Decoder.new

    expect(recorded_messages(Jugo.pack(cq), encoder, decoder).map(&:text)).to eq([cq])
  end

  it 'writes an FT8 WAV file by default' do
    decoder = Jugo::Decoder.new(mode: :ft8)

    expect(recorded_messages(message, described_class.new, decoder)).to eq([message])
  end

  it 'writes an FT4 WAV file when the caller selects FT4' do
    encoder = described_class.new(mode: :ft4)
    decoder = Jugo::Decoder.new(mode: :ft4)

    expect(recorded_messages(message, encoder, decoder)).to eq([message])
  end

  it 'places the lowest FT8 tone at the chosen audio frequency' do
    transmit_audio_frequency_hz = 1275.5
    ft8_frequency_bin_hz = 3.125

    Dir.mktmpdir do |directory|
      path = File.join(directory, 'tx.wav')
      described_class.new.encode(message, audio_frequency: transmit_audio_frequency_hz, path: path)
      signal = Jugo::Decoder.new.decode(path).fetch(0)

      expect(signal.audio_frequency).to be_within(ft8_frequency_bin_hz).of(transmit_audio_frequency_hz)
    end
  end
end
