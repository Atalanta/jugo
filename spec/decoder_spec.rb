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

    expect(decodes.map { |decode| decode.message.text }).to contain_exactly(
      'CQ TA6CQ KN70',
      'OH3NIV ZS6S -03',
      'CQ R7IW LN35',
      'CQ DX R6WA LN32'
    )
  end

  it 'decodes an FT4 reply when the caller selects FT4' do
    decoder = described_class.new(mode: :ft4)
    decodes = decoder.decode(ENV.fetch('JUGO_FT4_RECORDING'))

    expect(decodes.map { |decode| decode.message.text }).to eq(['G4ABC 2E0IHM -12'])
  end

  context 'with the WSJT-X FT4 recording reply_800hz_snr-14.wav' do
    subject(:signal) { described_class.new(mode: :ft4).decode(ENV.fetch('JUGO_FT4_RECORDING')).fetch(0) }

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

  context 'when libjugo returns a signal' do
    let(:library) { class_double('Jugo::LibJugo') }
    let(:cq_payload) { ['00000020e7009d0f8488'].pack('H*') }
    let(:audio_frequency_hz) { 1500.5 }
    let(:snr_db) { -8.25 }

    before do
      allow(library).to receive(:decode_wav).with('rx.wav', mode: :ft8)
        .and_return([[cq_payload, audio_frequency_hz, snr_db]])
    end

    subject(:signal) { described_class.new(library: library).decode('rx.wav').first }

    it 'preserves the audio frequency in hertz' do
      expect(signal.audio_frequency).to eq(audio_frequency_hz)
    end

    it 'preserves the received SNR in decibels' do
      expect(signal.snr).to eq(snr_db)
    end
  end
end
