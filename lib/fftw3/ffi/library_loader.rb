# frozen_string_literal: true

module FFTW3
  module FFI
    module LibraryLoader
      LIBRARY_NAMES = {
        double: %w[libfftw3.so libfftw3.dylib fftw3.dll fftw3],
        float: %w[libfftw3f.so libfftw3f.dylib fftw3f.dll fftw3f],
        long_double: %w[libfftw3l.so libfftw3l.dylib fftw3l.dll fftw3l],
        quad: %w[libfftw3q.so libfftw3q.dylib fftw3q.dll fftw3q],
        threads_double: %w[libfftw3_threads.so libfftw3_threads.dylib fftw3_threads],
        threads_float: %w[libfftw3f_threads.so libfftw3f_threads.dylib fftw3f_threads],
        threads_long_double: %w[libfftw3l_threads.so libfftw3l_threads.dylib fftw3l_threads],
        threads_quad: %w[libfftw3q_threads.so libfftw3q_threads.dylib fftw3q_threads]
      }.freeze

      def self.find(precision)
        names = LIBRARY_NAMES.fetch(precision)
        lib_dir = ENV["FFTW3_LIB_DIR"]

        if lib_dir
          names.each do |name|
            path = File.join(lib_dir, name)
            return path if File.exist?(path)
          end
        end

        names
      end

      def self.find_threads(precision)
        key = :"threads_#{precision}"
        find(key)
      end

      def self.open(precision)
        @dynamic_libraries ||= {}
        return @dynamic_libraries[precision] if @dynamic_libraries.key?(precision)

        loaded_path = begin
          fftw_module = FFTW3::FFI.module_for(precision)
          fftw_module.ffi_libraries.first&.name if fftw_module.respond_to?(:ffi_libraries)
        rescue FFTW3::Error::InvalidArgument
          nil
        end

        library_names = [loaded_path, *Array(find(precision))].compact.uniq
        library = library_names.filter_map do |name|
          begin
            ::FFI::DynamicLibrary.open(name, ::FFI::DynamicLibrary::RTLD_LAZY)
          rescue LoadError, RuntimeError
            nil
          end
        end.first

        return @dynamic_libraries[precision] = library if library

        raise FFTW3::Error::LibraryNotFound, "Unable to load FFTW library for #{precision}"
      end
    end

    PRECISION_CONFIG = {
      double: { prefix: "fftw_", real_type: :double },
      float: { prefix: "fftwf_", real_type: :float },
      long_double: { prefix: "fftwl_", real_type: :long_double },
      quad: { prefix: "fftwq_", real_type: :float128 }
    }.freeze

    def self.module_for(precision)
      case precision
      when :double      then Double
      when :float       then Float
      when :long_double then LongDouble
      when :quad        then Quad
      else raise FFTW3::Error::InvalidArgument, "Unknown precision: #{precision}"
      end
    end

    def self.prefix_for(precision)
      PRECISION_CONFIG.fetch(precision)[:prefix]
    end

    def self.string_constant(precision, name)
      symbol = "#{prefix_for(precision)}#{name}"
      LibraryLoader.open(precision).find_variable(symbol).read_string
    rescue FFTW3::Error::LibraryNotFound, LoadError, RuntimeError
      nil
    end
  end
end
