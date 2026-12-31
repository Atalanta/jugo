require 'jugo'
require 'tmpdir'

RSpec.describe Jugo::Decoder do
  it 'rejects an integer as a recording path' do
    expect { described_class.new.decode(0) }.to raise_error(TypeError)
  end

  it 'identifies the missing recording and the libjugo error' do
    Dir.mktmpdir do |directory|
      path = File.join(directory, 'missing.wav')
      expect { described_class.new.decode(path) }
        .to raise_error(IOError, /missing\.wav.*JUGO_AUDIO_ERROR/)
    end
  end

  it 'returns a message for each decoded FT8 signal' do
    decodes = described_class.new.decode(ENV.fetch('JUGO_FT8_RECORDING'))

    expect(decodes.map { |decode| Jugo.unpack(decode.payload) }).to contain_exactly(
      'CQ TA6CQ KN70',
      'OH3NIV ZS6S -03',
      'CQ R7IW LN35',
      'CQ DX R6WA LN32'
    )
  end

  it 'decodes an FT4 reply when the caller selects FT4' do
    decoder = described_class.new(mode: :ft4)
    decodes = decoder.decode(ENV.fetch('JUGO_FT4_RECORDING'))

    expect(decodes.map { |decode| Jugo.unpack(decode.payload) }).to eq(['G4ABC 2E0IHM -12'])
  end

  context 'with the WSJT-X FT4 recording reply_800hz_snr-14.wav' do
    subject(:signal) { described_class.new(mode: :ft4).decode(ENV.fetch('JUGO_FT4_RECORDING')).fetch(0) }

    it 'exposes the received payload for unpacking' do
      payload = signal.payload

      expect(payload).to be_a(Jugo::Payload)
      expect(Jugo.unpack(payload)).to eq('G4ABC 2E0IHM -12')
    end

    it 'includes the payload when matching a decode by its fields' do
      signal => { payload: }

      expect(payload).to eq(Jugo.pack('G4ABC 2E0IHM -12'))
    end

    it 'reports the audio frequency used to generate the signal' do
      simulated_audio_frequency_hz = 800
      libjugo_frequency_tolerance_hz = 3
      expect(signal.audio_frequency).to be_within(libjugo_frequency_tolerance_hz).of(simulated_audio_frequency_hz)
    end

    it 'estimates the SNR of the simulated signal' do
      simulated_snr_db = -14
      libjugo_snr_tolerance_db = 3
      expect(signal.snr).to be_within(libjugo_snr_tolerance_db).of(simulated_snr_db)
    end
  end
end
