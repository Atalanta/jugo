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

  Decode = Data.define(:message, :frequency)

  class Decoder
    def decode(path)
      LibJugo.decode_wav(path).map do |payload, frequency|
        Decode.new(message: Message.new(payload), frequency: frequency)
      end
    end
  end
end
