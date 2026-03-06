# frozen_string_literal: true

require "ffi"

module FFTW3
  module FFI
    module Types
      class IODimStruct < ::FFI::Struct
        layout :n, :int,
               :is, :int,
               :os, :int
      end

      class IODim64Struct < ::FFI::Struct
        layout :n, :int64,
               :is, :int64,
               :os, :int64
      end
    end
  end
end
