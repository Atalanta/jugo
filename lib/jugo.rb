require 'jugo/version'
require 'jugo/message'
require 'jugo/decoder'
require 'jugo/encoder'

module Jugo
  def self.library
    @library ||= Ft8Library.new(ENV.fetch('JUGO_FT8_LIB'))
  end
end
