require 'fiddle/import'

module Jugo
  module LibJugo
    extend Fiddle::Importer
    PAYLOAD_SIZE = 10
    TEXT_SIZE = 35
    JUGO_INVALID = -1
    JUGO_AUDIO_ERROR = -4
    MODES = { ft8: 0, ft4: 1 }.freeze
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
    extern 'int jugo_encode_wav(const void *, int, float, const char *)'

    def self.pack(text)
      raise TypeError, 'expected a String message' unless text.is_a?(String)
      raise ArgumentError, 'message contains a null byte' if text.b.include?("\0")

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

    def self.encode_wav(payload, mode:, audio_frequency:, path:)
      validate_payload(payload)
      path = File.path(path)
      status = jugo_encode_wav(payload, MODES.fetch(mode), audio_frequency, path)
      check_wav_status(status, :encode, path, audio_frequency)
    end

    def self.decode_wav(path, mode:)
      path = File.path(path)
      mode_id = MODES.fetch(mode)
      Fiddle::Pointer.malloc(MAX_DECODES * Record.size, Fiddle::RUBY_FREE) do |records|
        count = jugo_decode_wav(path, mode_id, records, MAX_DECODES)
        check_wav_status(count, :decode, path)

        Array.new(count) do |index|
          record = Record.new(records + index * Record.size)
          [record.payload.pack('C*'), record.frequency_hz, record.snr_db]
        end
      end
    end

    def self.check_wav_status(status, operation, path, audio_frequency = nil)
      return unless status.negative?

      case status
      when JUGO_INVALID
        reason = audio_frequency ? "invalid audio frequency: #{audio_frequency} Hz" : 'invalid arguments'
        raise ArgumentError, "#{reason}: JUGO_INVALID (#{status})"
      when JUGO_AUDIO_ERROR
        raise IOError, "cannot #{operation} #{path.inspect}: JUGO_AUDIO_ERROR (#{status})"
      else
        raise "cannot #{operation} #{path.inspect}: libjugo status #{status}"
      end
    end
    private_class_method :check_wav_status
  end
  private_constant :LibJugo
end
