# frozen_string_literal: true

require_relative "fftw3/version"
require_relative "fftw3/error"
require_relative "fftw3/constants"
require_relative "fftw3/ffi/types"
require_relative "fftw3/ffi/library_loader"
require_relative "fftw3/ffi/double"
require_relative "fftw3/ffi/float"
require_relative "fftw3/ffi/long_double"
require_relative "fftw3/ffi/quad"
require_relative "fftw3/aligned_memory"
require_relative "fftw3/iodim"
require_relative "fftw3/plan"
require_relative "fftw3/wisdom"
require_relative "fftw3/threads"
require_relative "fftw3/utils"

module FFTW3
  class << self
    def double_available?
      FFI::Double.available?
    end

    def float_available?
      FFI::Float.available?
    end

    def long_double_available?
      FFI::LongDouble.available?
    end

    def quad_available?
      FFI::Quad.available?
    end

    def available_precisions
      precisions = []
      precisions << :double if double_available?
      precisions << :float if float_available?
      precisions << :long_double if long_double_available?
      precisions << :quad if quad_available?
      precisions
    end

    def version(precision: :double)
      FFTW3::FFI.string_constant(precision, :version)
    end

    def compiler(precision: :double)
      FFTW3::FFI.string_constant(precision, :cc)
    end

    def codelet_optimizations(precision: :double)
      FFTW3::FFI.string_constant(precision, :codelet_optim)
    end
  end
end
