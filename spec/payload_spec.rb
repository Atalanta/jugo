require 'jugo'

RSpec.describe 'Packing a message' do
  it 'returns a payload containing the known bytes of a CQ' do
    payload = Jugo.pack('CQ 2E0IHM IO90')

    expect(payload).to be_a(Jugo::Payload)
    expect(payload.bytes).to eq(['00000020e7009d0f8488'].pack('H*'))
  end
end
