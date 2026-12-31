require 'fiddle'

module Jugo
  class Ft8Library
    class PackError < StandardError; end
    class DecodeError < StandardError; end
    class SynthesisError < StandardError; end

    RC_OK = 0
    PAYLOAD_SIZE = 10
    TEXT_SIZE = 35
    DECODE_SIZE = 24
    FREQUENCY_OFFSET = 12
    MAX_DECODES = 50
    PROTOCOLS = { ft8: 0, ft4: 1 }.freeze
    POINTER = Fiddle::TYPE_VOIDP

    def initialize(path)
      handle = Fiddle.dlopen(path)
      @pack = bind(handle, 'jugo_pack', [POINTER, POINTER])
      @unpack = bind(handle, 'jugo_unpack', [POINTER, POINTER, Fiddle::TYPE_SIZE_T])
      @decode_wav = bind(handle, 'jugo_decode_wav', [POINTER, Fiddle::TYPE_INT, POINTER, Fiddle::TYPE_INT])
      @encode_wav = bind(handle, 'jugo_encode_wav', [POINTER, Fiddle::TYPE_INT, Fiddle::TYPE_FLOAT, POINTER])
    end

    def pack(text)
      payload = allocate(PAYLOAD_SIZE)
      code = @pack.call(text, payload)
      raise PackError, "cannot pack #{text.inspect} (code #{code})" unless code == RC_OK

      payload[0, PAYLOAD_SIZE]
    end

    def unpack(payload)
      text = allocate(TEXT_SIZE)
      code = @unpack.call(checked_payload(payload), text, TEXT_SIZE)
      raise DecodeError, "cannot unpack payload (code #{code})" unless code == RC_OK

      text.to_s
    end

    def decode_wav(path, protocol: :ft8)
      records = allocate(DECODE_SIZE * MAX_DECODES)
      count = @decode_wav.call(path, protocol_id(protocol), records, MAX_DECODES)
      raise DecodeError, "cannot decode #{path.inspect}" if count.negative?

      Array.new(count) { |index| read_decode(records[index * DECODE_SIZE, DECODE_SIZE]) }
    end

    def synthesize_wav(payload, frequency, path, protocol: :ft8)
      code = @encode_wav.call(checked_payload(payload), protocol_id(protocol), frequency, path)
      raise SynthesisError, "cannot write #{path.inspect}" unless code.zero?
    end

    private

    def checked_payload(payload)
      raise ArgumentError, "payload must contain #{PAYLOAD_SIZE} bytes" unless payload.bytesize == PAYLOAD_SIZE

      payload
    end

    def protocol_id(protocol)
      PROTOCOLS.fetch(protocol) { raise ArgumentError, "protocol must be one of #{PROTOCOLS.keys.join(', ')}, got #{protocol.inspect}" }
    end

    def read_decode(record)
      frequency, time_offset, snr = record[FREQUENCY_OFFSET, 12].unpack('fff')
      [record[0, PAYLOAD_SIZE], frequency, time_offset, snr]
    end

    def bind(handle, name, argument_types)
      Fiddle::Function.new(handle[name], argument_types, Fiddle::TYPE_INT)
    end

    def allocate(size)
      Fiddle::Pointer.malloc(size, Fiddle::RUBY_FREE)
    end
  end
end
