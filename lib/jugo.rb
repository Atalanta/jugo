require 'fiddle/import'

module Jugo
  module LibJugo
    extend Fiddle::Importer
    PAYLOAD_SIZE = 10
    TEXT_SIZE = 35

    dlload ENV.fetch('JUGO_FT8_LIB', 'libjugo.so')
    extern 'int jugo_pack(const char *, void *)'
    extern 'int jugo_unpack(const void *, char *, size_t)'

    def self.pack(text)
      Fiddle::Pointer.malloc(PAYLOAD_SIZE, Fiddle::RUBY_FREE) do |buffer|
        buffer[0, PAYLOAD_SIZE] if jugo_pack(text, buffer).zero?
      end
    end

    def self.unpack(payload)
      raise ArgumentError, 'expected a 10-byte payload' unless payload.is_a?(String) && payload.bytesize == PAYLOAD_SIZE

      Fiddle::Pointer.malloc(TEXT_SIZE, Fiddle::RUBY_FREE) do |buffer|
        buffer.to_s if jugo_unpack(payload, buffer, TEXT_SIZE).zero?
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
      raise ArgumentError, 'expected a String payload' unless payload.is_a?(String)
      raise ArgumentError, 'expected a 10-byte payload' unless payload.bytesize == LibJugo::PAYLOAD_SIZE

      super(payload: payload.dup.freeze)
    end

    def text
      LibJugo.unpack(payload)
    end
  end
end
