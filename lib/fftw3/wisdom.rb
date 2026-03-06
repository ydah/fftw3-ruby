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

    def self.forget!(precision: :double)
      ffi = FFTW3::FFI.module_for(precision)
      pfx = FFTW3::FFI.prefix_for(precision)
      ffi.send(:"#{pfx}forget_wisdom")
    end
  end
end
