require 'fiddle/import'

module Jugo
  module LibJugo
    extend Fiddle::Importer
    PAYLOAD_SIZE = 10

    dlload ENV.fetch('JUGO_FT8_LIB', 'libjugo.so')
    extern 'int jugo_pack(const char *, void *)'

    def self.pack(text)
      Fiddle::Pointer.malloc(PAYLOAD_SIZE, Fiddle::RUBY_FREE) do |buffer|
        buffer[0, PAYLOAD_SIZE] if jugo_pack(text, buffer).zero?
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
  end
end
