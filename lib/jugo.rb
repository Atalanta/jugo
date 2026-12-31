require_relative 'jugo/lib_jugo'

module Jugo
  class Message < Data.define(:payload)
    class EncodeError < StandardError; end
    class DecodeError < StandardError; end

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
      LibJugo.unpack(payload) || raise(DecodeError, "cannot unpack #{payload.unpack1('H*')}")
    end
  end

  Decode = Data.define(:message, :audio_frequency, :snr)

  class Encoder
    def initialize(mode: :ft8, library: LibJugo)
      @mode = mode
      @library = library
    end

    def encode(message, audio_frequency:, path:)
      @library.encode_wav(message.payload, mode: @mode, audio_frequency: audio_frequency, path: path)
    end
  end

  class Decoder
    def initialize(mode: :ft8, library: LibJugo)
      @mode = mode
      @library = library
    end

    def decode(path)
      @library.decode_wav(path, mode: @mode).map do |payload, audio_frequency, snr|
        Decode.new(message: Message.new(payload), audio_frequency: audio_frequency, snr: snr)
      end
    end
  end
end
