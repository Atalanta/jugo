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

  it 'returns the measured SNR of the received signal in decibels' do
    expect(signal_for('OH3NIV ZS6S -03').snr).to be_within(0.01).of(-15.25)
  end
end
