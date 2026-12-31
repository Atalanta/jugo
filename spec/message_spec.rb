require 'jugo'

RSpec.describe Jugo::Message do
  let(:cq) { 'CQ 2E0IHM IO90' }
  let(:payload) { ['00000020e7009d0f8488'].pack('H*') }

  it 'encodes a CQ as a binary FT4 or FT8 payload' do
    expect(described_class.encode(cq).payload).to eq(payload)
  end

  it 'rejects an integer in place of message text' do
    expect { described_class.encode(0) }.to raise_error(TypeError, /String/)
  end

  it 'rejects a null byte instead of packing only the text before it' do
    expect { described_class.encode("#{cq}\0junk") }.to raise_error(ArgumentError, /null byte/)
  end

  it 'raises an encoding error that identifies the rejected message' do
    text = 'THIS TEXT IS FAR TOO LONG FOR FT8'

    expect { described_class.encode(text) }
      .to raise_error(Jugo::Message::EncodeError, /#{Regexp.escape(text)}/)
  end

  it 'raises a decoding error when the payload has no text representation' do
    message = described_class.new(payload: "\xff".b * 10)

    expect { message.text }.to raise_error(Jugo::Message::DecodeError)
  end

  it 'recovers the CQ from a known binary payload' do
    expect(described_class.new(payload: payload).text).to eq(cq)
  end

  [9, 11].each do |size|
    it "rejects payloads of #{size} bytes at construction" do
      expect { described_class.new(payload: "\0" * size) }
        .to raise_error(ArgumentError, /10-byte/)
    end
  end

  it 'rejects an array of bytes at construction' do
    expect { described_class.new(payload: payload.bytes) }
      .to raise_error(ArgumentError, /String/)
  end

  it 'keeps the message when the caller reuses the input buffer' do
    message = described_class.new(payload: payload)
    payload.clear

    expect(message.text).to eq(cq)
  end

  it 'prevents callers from changing the payload through the message' do
    message = described_class.encode(cq)

    expect { message.payload.clear }.to raise_error(FrozenError)
  end

  it 'compares messages by their bytes regardless of the input string encoding' do
    received = described_class.new(payload: payload.force_encoding('UTF-8'))

    expect(received).to eq(described_class.encode(cq))
  end

  it 'distinguishes messages with different payloads' do
    expect(described_class.encode(cq)).not_to eq(described_class.encode('CQ 2E0IHM IO91'))
  end

  it 'counts repeated messages under the same hash key' do
    sent = described_class.encode(cq)
    received = described_class.new(payload: payload)

    expect([sent, received].tally).to eq({ sent => 2 })
  end
end
