require 'jugo'

RSpec.describe Jugo::Decoder do
  subject(:decodes) { described_class.new.decode(ENV.fetch('JUGO_FT8_RECORDING')) }

  it 'returns a message for each decoded FT8 signal' do
    expect(decodes.map { |decode| decode.message.text }).to contain_exactly(
      'CQ TA6CQ KN70',
      'OH3NIV ZS6S -03',
      'CQ R7IW LN35',
      'CQ DX R6WA LN32'
    )
  end

  it 'reports the audio frequency of the lowest received tone in hertz' do
    cq = decodes.find { |decode| decode.message.text == 'CQ TA6CQ KN70' }

    expect(cq.audio_frequency).to be_within(3).of(683)
  end

  it 'returns the measured SNR of the received signal in decibels' do
    reply = decodes.find { |decode| decode.message.text == 'OH3NIV ZS6S -03' }

    expect(reply.snr).to be_within(0.01).of(-15.25)
  end
end
