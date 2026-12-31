require 'jugo'

RSpec.describe 'Packing a message' do
  it 'encodes a CQ as a binary FT4 or FT8 payload' do
    message = Jugo::Message.encode('CQ 2E0IHM IO90')

    expect(message.payload).to eq(['00000020e7009d0f8488'].pack('H*'))
  end

  it 'raises an encoding error that identifies the rejected message' do
    text = 'THIS TEXT IS FAR TOO LONG FOR FT8'

    expect { Jugo::Message.encode(text) }
      .to raise_error(Jugo::Message::EncodeError, /#{Regexp.escape(text)}/)
  end
end

RSpec.describe 'Unpacking a message' do
  it 'recovers the CQ from a known binary payload' do
    payload = ['00000020e7009d0f8488'].pack('H*')

    expect(Jugo::Message.new(payload: payload).text).to eq('CQ 2E0IHM IO90')
  end
end
