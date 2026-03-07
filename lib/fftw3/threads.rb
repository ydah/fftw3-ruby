# frozen_string_literal: true

module FFTW3
  module Threads
    @initialized = {}
    @thread_modules = {}
    @callback_state = {}

    def self.init(precision: :double)
      return if @initialized[precision]

      pfx = FFTW3::FFI.prefix_for(precision)
      result = thread_module_for(precision).send(:"#{pfx}init_threads")
      raise FFTW3::Error::PlanError, "Failed to init FFTW threads" if result == 0

      @initialized[precision] = true
    end

    def self.plan_with_nthreads(nthreads, precision: :double)
      init(precision: precision) unless @initialized[precision]
      pfx = FFTW3::FFI.prefix_for(precision)
      thread_module_for(precision).send(:"#{pfx}plan_with_nthreads", nthreads)
    end

    def self.cleanup(precision: :double)
      return unless @initialized[precision]

      pfx = FFTW3::FFI.prefix_for(precision)
      thread_module_for(precision).send(:"#{pfx}cleanup_threads")
      @initialized[precision] = false
    end

    def self.planner_nthreads(precision: :double)
      init(precision: precision) unless @initialized[precision]
      return nil unless thread_module_for(precision).planner_nthreads_supported?

      pfx = FFTW3::FFI.prefix_for(precision)
      thread_module_for(precision).send(:"#{pfx}planner_nthreads")
    end

    def self.make_planner_thread_safe(precision: :double)
      init(precision: precision) unless @initialized[precision]
      return nil unless thread_module_for(precision).make_planner_thread_safe_supported?

      pfx = FFTW3::FFI.prefix_for(precision)
      thread_module_for(precision).send(:"#{pfx}make_planner_thread_safe")
    end

    def self.set_callback_supported?(precision: :double)
      thread_module_for(precision).threads_set_callback_supported?
    end

    def self.set_callback(callback = nil, data: nil, precision: :double, &block)
      callback ||= block
      validate_callback!(callback)

      thread_mod = thread_module_for(precision)
      return nil unless thread_mod.threads_set_callback_supported?

      pfx = FFTW3::FFI.prefix_for(precision)
      function = build_parallel_loop_function(callback)
      data_ptr = normalize_data_pointer(data)

      thread_mod.send(:"#{pfx}threads_set_callback", function, data_ptr)
      @callback_state[precision] = { callback: callback, function: function, data: data }
      true
    end

    class << self
      private

      def thread_module_for(precision)
        @thread_modules[precision] ||= build_thread_module(precision)
      end

      def build_thread_module(precision)
        pfx = FFTW3::FFI.prefix_for(precision)
        threads_lib = FFTW3::FFI::LibraryLoader.find_threads(precision)

        Module.new do
          extend ::FFI::Library
          ffi_lib threads_lib

          attach_function :"#{pfx}init_threads", [], :int
          attach_function :"#{pfx}plan_with_nthreads", [:int], :void
          attach_function :"#{pfx}cleanup_threads", [], :void

          begin
            attach_function :"#{pfx}planner_nthreads", [], :int
            @planner_nthreads_supported = true
          rescue ::FFI::NotFoundError
            @planner_nthreads_supported = false
          end

          begin
            attach_function :"#{pfx}make_planner_thread_safe", [], :void
            @make_planner_thread_safe_supported = true
          rescue ::FFI::NotFoundError
            @make_planner_thread_safe_supported = false
          end

          begin
            attach_function :"#{pfx}threads_set_callback", [:pointer, :pointer], :void
            @threads_set_callback_supported = true
          rescue ::FFI::NotFoundError
            @threads_set_callback_supported = false
          end

          def self.planner_nthreads_supported?
            @planner_nthreads_supported
          end

          def self.make_planner_thread_safe_supported?
            @make_planner_thread_safe_supported
          end

          def self.threads_set_callback_supported?
            @threads_set_callback_supported
          end
        end
      end

      def validate_callback!(callback)
        return if callback.nil? || callback.respond_to?(:call)

        raise FFTW3::Error::InvalidArgument, "callback must respond to #call"
      end

      def build_parallel_loop_function(callback)
        return nil if callback.nil?

        ::FFI::Function.new(:void, %i[pointer pointer size_t int pointer]) do |work_ptr, jobdata, elsize, njobs, data_ptr|
          work = ::FFI::Function.new(:pointer, [:pointer], work_ptr)
          callback.call(work, jobdata, elsize, njobs, data_ptr)
          nil
        end
      end

      def normalize_data_pointer(data)
        case data
        when nil
          nil
        when ::FFI::Pointer
          data
        else
          return data.to_ptr if data.respond_to?(:to_ptr)

          raise FFTW3::Error::InvalidArgument,
                "data must be an FFI::Pointer or respond to #to_ptr"
        end
      end
    end
  end
end
