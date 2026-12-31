require 'fiddle/import'

module Jugo
  module LibJugo
    extend Fiddle::Importer
    dlload ENV.fetch('JUGO_FT8_LIB', 'libjugo.so')
    extern 'int jugo_pack(const char *, void *)'
  end

  class Message < Data.define(:payload)
    def self.encode(text)
      Fiddle::Pointer.malloc(10, Fiddle::RUBY_FREE) do |buffer|
        status = LibJugo.jugo_pack(text, buffer)
        raise ArgumentError, "cannot pack #{text.inspect}" unless status.zero?

        new(buffer[0, 10])
      end
    end
  end
end
