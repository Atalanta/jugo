require 'jugo'

RSpec.describe 'Decoding an FT8 recording' do
  it 'returns a message for each decoded signal' do
    decodes = Jugo::Decoder.new.decode(ENV.fetch('JUGO_FT8_RECORDING'))

    expect(decodes.map { |decode| decode.message.text }).to contain_exactly(
      'CQ TA6CQ KN70',
      'OH3NIV ZS6S -03',
      'CQ R7IW LN35',
      'CQ DX R6WA LN32'
    )
  end

  it 'reports the audio frequency of the decoded CQ in hertz' do
    decodes = Jugo::Decoder.new.decode(ENV.fetch('JUGO_FT8_RECORDING'))
    cq = decodes.find { |decode| decode.message.text == 'CQ TA6CQ KN70' }

    expect(cq.frequency).to be_within(3).of(683)
  end
end
