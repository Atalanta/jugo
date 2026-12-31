require 'jugo'

RSpec.describe 'Packing a message' do
  it 'returns a payload containing the known bytes of a CQ' do
    payload = Jugo.pack('CQ 2E0IHM IO90')

    expect(payload).to be_a(Jugo::Payload)
    expect(payload.bytes).to eq(['00000020e7009d0f8488'].pack('H*'))
  end
end

RSpec.describe Jugo::Payload do
  it 'counts the same 77 bits once regardless of the three padding bits' do
    payloads = (0..7).map do |padding|
      bytes = ['00000020e7009d0f84'].pack('H*') << (0x88 | padding)
      described_class.new(bytes: bytes)
    end

    expect(payloads.tally).to eq({ Jugo.pack('CQ 2E0IHM IO90') => 8 })
  end

  it 'requires exactly ten bytes of storage' do
    expect { described_class.new(bytes: "\0" * 9) }.to raise_error(ArgumentError, /10-byte/)
  end

  it 'owns immutable bytes even when the caller reuses the buffer' do
    buffer = ['00000020e7009d0f8488'].pack('H*')
    payload = described_class.new(bytes: buffer)
    buffer.clear

    expect(payload).to eq(Jugo.pack('CQ 2E0IHM IO90'))
    expect(payload.bytes).to be_frozen
  end
end
