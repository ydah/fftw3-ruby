# frozen_string_literal: true

require "bigdecimal"

module FFTW3
  class AlignedMemory
    attr_reader :pointer, :size, :precision, :type

    REAL_SIZES = {
      double: 8, float: 4, long_double: 16, quad: 16
    }.freeze

    COMPLEX_SIZES = REAL_SIZES.transform_values { |v| v * 2 }.freeze

    def initialize(count, type: :complex, precision: :double)
      @precision = precision
      @type = type
      @count = count

      sizes = (type == :complex) ? COMPLEX_SIZES : REAL_SIZES
      @element_size = sizes.fetch(precision)
      @size = count * @element_size

      ffi = FFTW3::FFI.module_for(precision)
      pfx = FFTW3::FFI.prefix_for(precision)

      @pointer = case type
                 when :complex
                   ffi.send(:"#{pfx}alloc_complex", count)
                 when :real
                   ffi.send(:"#{pfx}alloc_real", count)
                 else
                   ffi.send(:"#{pfx}malloc", @size)
                 end

      raise FFTW3::Error::PlanError, "fftw_malloc returned NULL" if @pointer.null?

      @freed_flag = [false]
      @free_func = ffi.method(:"#{pfx}free")
      ObjectSpace.define_finalizer(self, self.class.release(@pointer, @free_func, @freed_flag))
    end

    def write(data)
      case @type
      when :real    then write_real(data)
      when :complex then write_complex(data)
      end
    end

    def read
      case @type
      when :real    then read_real
      when :complex then read_complex
      end
    end

    def free!
      return if @freed_flag[0]

      @free_func.call(@pointer)
      @freed_flag[0] = true
    end

    private

    def write_real(data)
      write_numeric_values(data)
    end

    def read_real
      read_numeric_values(@count)
    end

    def write_complex(data)
      flat = data.flat_map { |c|
        c.is_a?(Complex) ? [c.real, c.imaginary] : c
      }
      write_numeric_values(flat)
    end

    def read_complex
      flat = read_numeric_values(@count * 2)
      flat.each_slice(2).map { |re, im| Complex(re, im) }
    end

    def write_numeric_values(data)
      case @precision
      when :double
        @pointer.put_array_of_double(0, data)
      when :float
        @pointer.put_array_of_float(0, data)
      when :long_double
        write_generic_values(data, type: :long_double)
      else
        raise_unsupported_precision!(:write)
      end
    end

    def read_numeric_values(count)
      case @precision
      when :double
        @pointer.get_array_of_double(0, count)
      when :float
        @pointer.get_array_of_float(0, count)
      when :long_double
        read_generic_values(count, type: :long_double)
      else
        raise_unsupported_precision!(:read)
      end
    end

    def write_generic_values(data, type:)
      value_size = ::FFI.type_size(type)
      data.each_with_index do |value, index|
        @pointer.put(type, index * value_size, value)
      end
    rescue TypeError
      raise_unsupported_precision!(:write)
    end

    def read_generic_values(count, type:)
      value_size = ::FFI.type_size(type)
      Array.new(count) do |index|
        @pointer.get(type, index * value_size)
      end
    rescue LoadError, TypeError
      raise_unsupported_precision!(:read)
    end

    def raise_unsupported_precision!(action)
      raise FFTW3::Error::InvalidArgument,
            "FFI does not support #{action}ing #{@precision} buffers on this platform"
    end

    def self.release(ptr, free_func, freed_flag)
      proc {
        unless freed_flag[0] || ptr.null?
          free_func.call(ptr)
          freed_flag[0] = true
        end
      }
    end
  end
end
