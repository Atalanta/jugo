require 'fiddle/import'

module Jugo
  module LibJugo
    extend Fiddle::Importer
    PAYLOAD_SIZE = 10
    TEXT_SIZE = 35
    FT8 = 0
    MAX_DECODES = 140
    Record = struct([
      "unsigned char payload[#{PAYLOAD_SIZE}]",
      'float frequency_hz',
      'float time_offset_s',
      'float snr_db'
    ])

    dlload ENV.fetch('JUGO_FT8_LIB', 'libjugo.so')
    extern 'int jugo_pack(const char *, void *)'
    extern 'int jugo_unpack(const void *, char *, size_t)'
    extern 'int jugo_decode_wav(const char *, int, void *, int)'

    def self.pack(text)
      Fiddle::Pointer.malloc(PAYLOAD_SIZE, Fiddle::RUBY_FREE) do |buffer|
        buffer[0, PAYLOAD_SIZE] if jugo_pack(text, buffer).zero?
      end
    end

    def self.validate_payload(payload)
      raise ArgumentError, 'expected a String payload' unless payload.is_a?(String)
      raise ArgumentError, "expected a #{PAYLOAD_SIZE}-byte payload" unless payload.bytesize == PAYLOAD_SIZE
    end

    def self.unpack(payload)
      validate_payload(payload)
      Fiddle::Pointer.malloc(TEXT_SIZE, Fiddle::RUBY_FREE) do |buffer|
        buffer.to_s if jugo_unpack(payload, buffer, TEXT_SIZE).zero?
      end
    end

    def self.decode_wav(path)
      Fiddle::Pointer.malloc(MAX_DECODES * Record.size, Fiddle::RUBY_FREE) do |records|
        count = jugo_decode_wav(path, FT8, records, MAX_DECODES)
        raise IOError, "cannot decode #{path.inspect}" if count.negative?

        Array.new(count) do |index|
          record = Record.new(records + index * Record.size)
          record.payload.pack('C*')
        end
      end
    end
  end
  private_constant :LibJugo

  class Message < Data.define(:payload)
    class EncodeError < StandardError; end

    def self.encode(text)
      payload = LibJugo.pack(text)
      raise EncodeError, "cannot pack #{text.inspect}" unless payload

      new(payload)
    end

    def initialize(payload:)
      LibJugo.validate_payload(payload)
      super(payload: payload.b.freeze)
    end

    def text
      LibJugo.unpack(payload)
    end
  end

  Decode = Data.define(:message)

  class Decoder
    def decode(path)
      LibJugo.decode_wav(path).map { |payload| Decode.new(Message.new(payload)) }
    end
  end
end
