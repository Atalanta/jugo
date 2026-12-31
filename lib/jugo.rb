require_relative 'jugo/lib_jugo'

module Jugo
  class PackError < StandardError; end
  class UnpackError < StandardError; end

  class Payload < Data.define(:bytes)
    LAST_BYTE_MASK = 0b11111000

    def initialize(bytes:)
      LibJugo.validate_payload(bytes)
      binary = bytes.b
      binary.setbyte(-1, binary.getbyte(-1) & LAST_BYTE_MASK)
      super(bytes: binary.freeze)
    end
  end

  def self.pack(text)
    bytes = LibJugo.pack(text)
    raise PackError, "cannot pack #{text.inspect}" unless bytes

    Payload.new(bytes)
  end

  def self.unpack(payload)
    bytes = payload.bytes
    LibJugo.unpack(bytes) || raise(UnpackError, "cannot unpack #{bytes.unpack1('H*')}")
  end

  class Message < Data.define(:payload)
    EncodeError = PackError
    DecodeError = UnpackError

    def self.pack(text)
      new(Jugo.pack(text).bytes)
    end

    def initialize(payload:)
      LibJugo.validate_payload(payload)
      super(payload: payload.b.freeze)
    end

    def text
      Jugo.unpack(Payload.new(payload))
    end
  end

  Decode = Data.define(:message, :audio_frequency, :snr) do
    def payload
      Payload.new(message.payload)
    end
  end

  class Encoder
    def initialize(mode: :ft8)
      @mode = mode
    end

    def encode(payload, audio_frequency:, path:)
      bytes = payload.is_a?(Message) ? payload.payload : payload.bytes
      LibJugo.encode_wav(bytes, mode: @mode, audio_frequency: audio_frequency, path: path)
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
