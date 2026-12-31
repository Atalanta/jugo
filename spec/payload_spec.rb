require 'jugo'

RSpec.describe Jugo::Payload do
  let(:cq) { 'CQ 2E0IHM IO90' }
  let(:cq_bytes) { ['00000020e7009d0f8488'].pack('H*') }

  it 'returns a payload containing the known bytes of a CQ' do
    payload = Jugo.pack(cq)

    expect(payload).to be_a(described_class)
    expect(payload.bytes).to eq(cq_bytes)
  end

  it 'unpacks the known payload into CQ text' do
    payload = described_class.new(bytes: cq_bytes)

    expect(Jugo.unpack(payload)).to eq(cq)
  end

  it 'groups all eight padding combinations under one hash key' do
    payloads = (0..7).map do |padding|
      bytes = cq_bytes.dup
      bytes.setbyte(-1, bytes.getbyte(-1) | padding)
      described_class.new(bytes: bytes)
    end

    expect(payloads.tally).to eq({ Jugo.pack(cq) => 8 })
  end

  it 'requires exactly ten bytes of storage' do
    expect { described_class.new(bytes: "\0" * 9) }.to raise_error(ArgumentError, /10-byte/)
  end

  it 'owns immutable bytes even when the caller reuses the buffer' do
    buffer = cq_bytes.dup
    payload = described_class.new(bytes: buffer)
    buffer.clear

    expect(payload).to eq(Jugo.pack(cq))
    expect(payload.bytes).to be_frozen
  end
end
