# frozen_string_literal: true

module FFTW3
  class IODim
    def self.to_ffi(dims)
      ptr = ::FFI::MemoryPointer.new(FFTW3::FFI::Types::IODimStruct, dims.length)
      dims.each_with_index do |d, i|
        struct = FFTW3::FFI::Types::IODimStruct.new(ptr + i * FFTW3::FFI::Types::IODimStruct.size)
        struct[:n] = d[:n]
        struct[:is] = d[:is]
        struct[:os] = d[:os]
      end
      ptr
    end
  end

  class IODim64
    def self.to_ffi(dims)
      ptr = ::FFI::MemoryPointer.new(FFTW3::FFI::Types::IODim64Struct, dims.length)
      dims.each_with_index do |d, i|
        struct = FFTW3::FFI::Types::IODim64Struct.new(ptr + i * FFTW3::FFI::Types::IODim64Struct.size)
        struct[:n] = d[:n]
        struct[:is] = d[:is]
        struct[:os] = d[:os]
      end
      ptr
    end
  end
end
