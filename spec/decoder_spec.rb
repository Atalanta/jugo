require 'jugo'

RSpec.describe Jugo::Decoder do
  subject(:decodes) { described_class.new.decode(ENV.fetch('JUGO_FT8_RECORDING')) }

  def signal_for(text)
    decodes.find { |decode| decode.message.text == text }
  end

  it 'returns a message for each decoded FT8 signal' do
    expect(decodes.map { |decode| decode.message.text }).to contain_exactly(
      'CQ TA6CQ KN70',
      'OH3NIV ZS6S -03',
      'CQ R7IW LN35',
      'CQ DX R6WA LN32'
    )
  end

  it 'reports the audio frequency of the lowest received tone in hertz' do
    expect(signal_for('CQ TA6CQ KN70').audio_frequency).to be_within(3).of(683)
  end

  it 'returns the SNR of ZS6S in the recording when the report for OH3NIV is -3 dB' do
    report_from_zs6s_to_oh3niv = 'OH3NIV ZS6S -03'
    received_signal = signal_for(report_from_zs6s_to_oh3niv)
    libjugo_estimate_for_zs6s_db = -15.25

    expect(received_signal.snr).to be_within(0.01).of(libjugo_estimate_for_zs6s_db)
  end
end
