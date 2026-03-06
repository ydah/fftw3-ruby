# frozen_string_literal: true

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
      case @precision
      when :double then @pointer.put_array_of_double(0, data)
      when :float  then @pointer.put_array_of_float(0, data)
      end
    end

    def read_real
      case @precision
      when :double then @pointer.get_array_of_double(0, @count)
      when :float  then @pointer.get_array_of_float(0, @count)
      end
    end

    def write_complex(data)
      flat = data.flat_map { |c|
        c.is_a?(Complex) ? [c.real, c.imaginary] : c
      }
      case @precision
      when :double then @pointer.put_array_of_double(0, flat)
      when :float  then @pointer.put_array_of_float(0, flat)
      end
    end

    def read_complex
      flat = case @precision
             when :double then @pointer.get_array_of_double(0, @count * 2)
             when :float  then @pointer.get_array_of_float(0, @count * 2)
             end
      flat.each_slice(2).map { |re, im| Complex(re, im) }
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
