# frozen_string_literal: true

module FFTW3
  module Utils
    def self.cleanup(precision: :double)
      ffi = FFTW3::FFI.module_for(precision)
      pfx = FFTW3::FFI.prefix_for(precision)
      ffi.send(:"#{pfx}cleanup")
    end

    def self.set_timelimit(seconds, precision: :double)
      ffi = FFTW3::FFI.module_for(precision)
      pfx = FFTW3::FFI.prefix_for(precision)
      ffi.send(:"#{pfx}set_timelimit", seconds.to_f)
    end

    def self.alignment_of(pointer, precision: :double)
      ffi = FFTW3::FFI.module_for(precision)
      pfx = FFTW3::FFI.prefix_for(precision)
      ffi.send(:"#{pfx}alignment_of", pointer)
    end
  end
end
