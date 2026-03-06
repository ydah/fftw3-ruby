# frozen_string_literal: true

module FFTW3
  module Threads
    @initialized = {}
    @thread_modules = {}

    def self.init(precision: :double)
      return if @initialized[precision]

      pfx = FFTW3::FFI.prefix_for(precision)
      threads_lib = FFTW3::FFI::LibraryLoader.find_threads(precision)

      thread_mod = Module.new do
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

        def self.planner_nthreads_supported?
          @planner_nthreads_supported
        end

        def self.make_planner_thread_safe_supported?
          @make_planner_thread_safe_supported
        end
      end

      @thread_modules[precision] = thread_mod

      result = thread_mod.send(:"#{pfx}init_threads")
      raise FFTW3::Error::PlanError, "Failed to init FFTW threads" if result == 0

      @initialized[precision] = true
    end

    def self.plan_with_nthreads(nthreads, precision: :double)
      init(precision: precision) unless @initialized[precision]
      pfx = FFTW3::FFI.prefix_for(precision)
      @thread_modules[precision].send(:"#{pfx}plan_with_nthreads", nthreads)
    end

    def self.cleanup(precision: :double)
      return unless @initialized[precision]

      pfx = FFTW3::FFI.prefix_for(precision)
      @thread_modules[precision].send(:"#{pfx}cleanup_threads")
      @initialized[precision] = false
    end

    def self.planner_nthreads(precision: :double)
      init(precision: precision) unless @initialized[precision]
      return nil unless @thread_modules[precision].planner_nthreads_supported?

      pfx = FFTW3::FFI.prefix_for(precision)
      @thread_modules[precision].send(:"#{pfx}planner_nthreads")
    end

    def self.make_planner_thread_safe(precision: :double)
      init(precision: precision) unless @initialized[precision]
      return nil unless @thread_modules[precision].make_planner_thread_safe_supported?

      pfx = FFTW3::FFI.prefix_for(precision)
      @thread_modules[precision].send(:"#{pfx}make_planner_thread_safe")
    end
  end
end
