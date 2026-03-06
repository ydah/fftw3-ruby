# frozen_string_literal: true

module FFTW3
  module Threads
    @initialized = {}

    def self.init(precision: :double)
      return if @initialized[precision]

      ffi = FFTW3::FFI.module_for(precision)
      pfx = FFTW3::FFI.prefix_for(precision)

      threads_lib = FFTW3::FFI::LibraryLoader.find_threads(precision)
      ffi.ffi_lib threads_lib

      ffi.attach_function :"#{pfx}init_threads", [], :int
      ffi.attach_function :"#{pfx}plan_with_nthreads", [:int], :void
      ffi.attach_function :"#{pfx}cleanup_threads", [], :void
      ffi.attach_function :"#{pfx}make_planner_thread_safe", [], :void

      result = ffi.send(:"#{pfx}init_threads")
      raise FFTW3::Error::PlanError, "Failed to init FFTW threads" if result == 0

      @initialized[precision] = true
    end

    def self.plan_with_nthreads(nthreads, precision: :double)
      init(precision: precision) unless @initialized[precision]
      ffi = FFTW3::FFI.module_for(precision)
      pfx = FFTW3::FFI.prefix_for(precision)
      ffi.send(:"#{pfx}plan_with_nthreads", nthreads)
    end

    def self.cleanup(precision: :double)
      return unless @initialized[precision]

      ffi = FFTW3::FFI.module_for(precision)
      pfx = FFTW3::FFI.prefix_for(precision)
      ffi.send(:"#{pfx}cleanup_threads")
      @initialized[precision] = false
    end

    def self.make_planner_thread_safe(precision: :double)
      init(precision: precision) unless @initialized[precision]
      ffi = FFTW3::FFI.module_for(precision)
      pfx = FFTW3::FFI.prefix_for(precision)
      ffi.send(:"#{pfx}make_planner_thread_safe")
    end
  end
end
