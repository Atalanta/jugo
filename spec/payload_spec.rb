require 'jugo'

RSpec.describe Jugo::Payload do
  let(:cq) { 'CQ 2E0IHM IO90' }
  let(:cq_bytes) { ['00000020e7009d0f8488'].pack('H*') }

  it 'returns a payload containing the known bytes of a CQ' do
    payload = Jugo.pack(cq)

    expect(payload).to be_a(described_class)
    expect(payload.bytes).to eq(cq_bytes)
  end

  it 'identifies rejected text in a packing error' do
    text = 'THIS TEXT IS FAR TOO LONG FOR FT8'

    expect { Jugo.pack(text) }.to raise_error(Jugo::PackError, /#{Regexp.escape(text)}/)
  end

  it 'unpacks the known payload into CQ text' do
    payload = described_class.new(bytes: cq_bytes)

    expect(Jugo.unpack(payload)).to eq(cq)
  end

  it 'raises an unpacking error for an unsupported payload' do
    payload = described_class.new(bytes: "\xff".b * 10)

    expect { Jugo.unpack(payload) }.to raise_error(Jugo::UnpackError)
  end

  it 'groups all eight padding combinations under one hash key' do
    payloads = (0..7).map do |padding|
      bytes = cq_bytes.dup
      bytes.setbyte(-1, bytes.getbyte(-1) | padding)
      described_class.new(bytes: bytes)
    end

    expect(payloads.tally).to eq({ Jugo.pack(cq) => 8 })
  end

  it 'rejects an integer in place of message text' do
    expect { Jugo.pack(0) }.to raise_error(TypeError, /String/)
  end

  it 'rejects a null byte instead of packing only the text before it' do
    expect { Jugo.pack("#{cq}\0junk") }.to raise_error(ArgumentError, /null byte/)
  end

  [9, 11].each do |size|
    it "rejects payloads of #{size} bytes at construction" do
      expect { described_class.new(bytes: "\0" * size) }.to raise_error(ArgumentError, /10-byte/)
    end
  end

  it 'rejects an array of bytes at construction' do
    expect { described_class.new(bytes: cq_bytes.bytes) }.to raise_error(ArgumentError, /String/)
  end

  it 'compares payloads by their bytes regardless of the input string encoding' do
    received = described_class.new(bytes: cq_bytes.force_encoding('UTF-8'))

    expect(received).to eq(Jugo.pack(cq))
  end

  it 'distinguishes CQs with different locators' do
    expect(Jugo.pack(cq)).not_to eq(Jugo.pack('CQ 2E0IHM IO91'))
  end

  it 'prevents callers from changing the packed bytes' do
    expect { Jugo.pack(cq).bytes.clear }.to raise_error(FrozenError)
  end

  it 'owns immutable bytes even when the caller reuses the buffer' do
    buffer = cq_bytes.dup
    payload = described_class.new(bytes: buffer)
    buffer.clear

    expect(payload).to eq(Jugo.pack(cq))
    expect(payload.bytes).to be_frozen
  end
end
