# frozen_string_literal: true

module FFTW3
  module Wisdom
    def self.export_to_file(filename, precision: :double)
      ffi = FFTW3::FFI.module_for(precision)
      pfx = FFTW3::FFI.prefix_for(precision)
      ffi.send(:"#{pfx}export_wisdom_to_filename", filename) != 0
    end

    def self.export_to_string(precision: :double)
      ffi = FFTW3::FFI.module_for(precision)
      pfx = FFTW3::FFI.prefix_for(precision)
      ptr = ffi.send(:"#{pfx}export_wisdom_to_string")
      return nil if ptr.null?

      str = ptr.read_string
      ffi.send(:"#{pfx}free", ptr)
      str
    end

    def self.export_to_io(io, precision: :double)
      ffi = FFTW3::FFI.module_for(precision)
      pfx = FFTW3::FFI.prefix_for(precision)
      writer = proc do |char, _data|
        io.write(callback_char_to_string(char))
      end

      ffi.send(:"#{pfx}export_wisdom", writer, nil)
      io
    end

    def self.import_from_file(filename, precision: :double)
      ffi = FFTW3::FFI.module_for(precision)
      pfx = FFTW3::FFI.prefix_for(precision)
      ffi.send(:"#{pfx}import_wisdom_from_filename", filename) != 0
    end

    def self.import_from_string(str, precision: :double)
      ffi = FFTW3::FFI.module_for(precision)
      pfx = FFTW3::FFI.prefix_for(precision)
      ffi.send(:"#{pfx}import_wisdom_from_string", str) != 0
    end

    def self.import_from_io(io, precision: :double)
      ffi = FFTW3::FFI.module_for(precision)
      pfx = FFTW3::FFI.prefix_for(precision)
      reader = build_reader(io)
      ffi.send(:"#{pfx}import_wisdom", reader, nil) != 0
    end

    def self.import_system(precision: :double)
      ffi = FFTW3::FFI.module_for(precision)
      pfx = FFTW3::FFI.prefix_for(precision)
      ffi.send(:"#{pfx}import_system_wisdom") != 0
    end

    def self.forget!(precision: :double)
      ffi = FFTW3::FFI.module_for(precision)
      pfx = FFTW3::FFI.prefix_for(precision)
      ffi.send(:"#{pfx}forget_wisdom")
    end

    def self.callback_char_to_string(char)
      return char if char.is_a?(String)

      [char].pack("c")
    end
    private_class_method :callback_char_to_string

    def self.build_reader(io)
      if io.respond_to?(:getbyte)
        proc do |_data|
          byte = io.getbyte
          byte.nil? ? -1 : byte
        end
      else
        bytes = io.read.to_s.b.bytes
        index = 0
        proc do |_data|
          if index < bytes.length
            byte = bytes[index]
            index += 1
            byte
          else
            -1
          end
        end
      end
    end
    private_class_method :build_reader
  end
end
