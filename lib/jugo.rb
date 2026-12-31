require_relative 'jugo/lib_jugo'

module Jugo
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
