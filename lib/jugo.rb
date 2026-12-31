require_relative 'jugo/lib_jugo'

module Jugo
  class Payload < Data.define(:bytes)
    def initialize(bytes:)
      LibJugo.validate_payload(bytes)
      super(bytes: bytes.b.freeze)
    end
  end

  def self.pack(text)
    Payload.new(Message.pack(text).payload)
  end

  class Message < Data.define(:payload)
    class EncodeError < StandardError; end
    class DecodeError < StandardError; end

    def self.pack(text)
      payload = LibJugo.pack(text)
      raise EncodeError, "cannot pack #{text.inspect}" unless payload

      new(payload)
    end

    def initialize(payload:)
      LibJugo.validate_payload(payload)
      super(payload: payload.b.freeze)
    end

    def text
      LibJugo.unpack(payload) || raise(DecodeError, "cannot unpack #{payload.unpack1('H*')}")
    end
  end

  Decode = Data.define(:message, :audio_frequency, :snr)

  class Encoder
    def initialize(mode: :ft8)
      @mode = mode
    end

    def encode(message, audio_frequency:, path:)
      LibJugo.encode_wav(message.payload, mode: @mode, audio_frequency: audio_frequency, path: path)
    end
  end

  class Decoder
    def initialize(mode: :ft8)
      @mode = mode
    end

    def decode(path)
      LibJugo.decode_wav(path, mode: @mode).map do |payload, audio_frequency, snr|
        Decode.new(message: Message.new(payload), audio_frequency: audio_frequency, snr: snr)
      end
    end
  end
end
