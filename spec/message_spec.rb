require 'jugo'

RSpec.describe 'Packing a message' do
  it 'encodes a CQ as a binary FT4 or FT8 payload' do
    message = Jugo::Message.encode('CQ 2E0IHM IO90')

    expect(message.payload).to eq(['00000020e7009d0f8488'].pack('H*'))
  end
end
