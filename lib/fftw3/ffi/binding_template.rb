# frozen_string_literal: true

module FFTW3
  module FFI
    module BindingTemplate
      def self.define_bindings(mod, prefix, lib_names) # rubocop:disable Metrics/AbcSize,Metrics/MethodLength
        mod.instance_variable_set(:@available, false)

        mod.define_singleton_method(:available?) { @available }

        begin
          mod.module_eval do
            extend ::FFI::Library
            ffi_lib lib_names

            callback :"#{prefix}write_char_func", [:char, :pointer], :void
            callback :"#{prefix}read_char_func", [:pointer], :int

            # --- Plan Execution / Destruction ---
            attach_function :"#{prefix}execute", [:pointer], :void
            attach_function :"#{prefix}destroy_plan", [:pointer], :void

            # --- Basic: Complex DFT ---
            attach_function :"#{prefix}plan_dft",
                            [:int, :pointer, :pointer, :pointer, :int, :uint], :pointer
            attach_function :"#{prefix}plan_dft_1d",
                            [:int, :pointer, :pointer, :int, :uint], :pointer
            attach_function :"#{prefix}plan_dft_2d",
                            [:int, :int, :pointer, :pointer, :int, :uint], :pointer
            attach_function :"#{prefix}plan_dft_3d",
                            [:int, :int, :int, :pointer, :pointer, :int, :uint], :pointer

            # --- Basic: R2C ---
            attach_function :"#{prefix}plan_dft_r2c",
                            [:int, :pointer, :pointer, :pointer, :uint], :pointer
            attach_function :"#{prefix}plan_dft_r2c_1d",
                            [:int, :pointer, :pointer, :uint], :pointer
            attach_function :"#{prefix}plan_dft_r2c_2d",
                            [:int, :int, :pointer, :pointer, :uint], :pointer
            attach_function :"#{prefix}plan_dft_r2c_3d",
                            [:int, :int, :int, :pointer, :pointer, :uint], :pointer

            # --- Basic: C2R ---
            attach_function :"#{prefix}plan_dft_c2r",
                            [:int, :pointer, :pointer, :pointer, :uint], :pointer
            attach_function :"#{prefix}plan_dft_c2r_1d",
                            [:int, :pointer, :pointer, :uint], :pointer
            attach_function :"#{prefix}plan_dft_c2r_2d",
                            [:int, :int, :pointer, :pointer, :uint], :pointer
            attach_function :"#{prefix}plan_dft_c2r_3d",
                            [:int, :int, :int, :pointer, :pointer, :uint], :pointer

            # --- Basic: R2R ---
            attach_function :"#{prefix}plan_r2r",
                            [:int, :pointer, :pointer, :pointer, :pointer, :uint], :pointer
            attach_function :"#{prefix}plan_r2r_1d",
                            [:int, :pointer, :pointer, :int, :uint], :pointer
            attach_function :"#{prefix}plan_r2r_2d",
                            [:int, :int, :pointer, :pointer, :int, :int, :uint], :pointer
            attach_function :"#{prefix}plan_r2r_3d",
                            [:int, :int, :int, :pointer, :pointer, :int, :int, :int, :uint], :pointer

            # --- Advanced (many) ---
            attach_function :"#{prefix}plan_many_dft",
                            [:int, :pointer, :int,
                             :pointer, :pointer, :int, :int,
                             :pointer, :pointer, :int, :int,
                             :int, :uint], :pointer
            attach_function :"#{prefix}plan_many_dft_r2c",
                            [:int, :pointer, :int,
                             :pointer, :pointer, :int, :int,
                             :pointer, :pointer, :int, :int,
                             :uint], :pointer
            attach_function :"#{prefix}plan_many_dft_c2r",
                            [:int, :pointer, :int,
                             :pointer, :pointer, :int, :int,
                             :pointer, :pointer, :int, :int,
                             :uint], :pointer
            attach_function :"#{prefix}plan_many_r2r",
                            [:int, :pointer, :int,
                             :pointer, :pointer, :int, :int,
                             :pointer, :pointer, :int, :int,
                             :pointer, :uint], :pointer

            # --- Guru ---
            attach_function :"#{prefix}plan_guru_dft",
                            [:int, :pointer, :int, :pointer, :pointer, :pointer, :int, :uint], :pointer
            attach_function :"#{prefix}plan_guru_split_dft",
                            [:int, :pointer, :int, :pointer, :pointer, :pointer, :pointer, :pointer, :uint], :pointer
            attach_function :"#{prefix}plan_guru_dft_r2c",
                            [:int, :pointer, :int, :pointer, :pointer, :pointer, :uint], :pointer
            attach_function :"#{prefix}plan_guru_split_dft_r2c",
                            [:int, :pointer, :int, :pointer, :pointer, :pointer, :pointer, :uint], :pointer
            attach_function :"#{prefix}plan_guru_dft_c2r",
                            [:int, :pointer, :int, :pointer, :pointer, :pointer, :uint], :pointer
            attach_function :"#{prefix}plan_guru_split_dft_c2r",
                            [:int, :pointer, :int, :pointer, :pointer, :pointer, :pointer, :uint], :pointer
            attach_function :"#{prefix}plan_guru_r2r",
                            [:int, :pointer, :int, :pointer, :pointer, :pointer, :pointer, :uint], :pointer

            # --- Guru64 ---
            attach_function :"#{prefix}plan_guru64_dft",
                            [:int, :pointer, :int, :pointer, :pointer, :pointer, :int, :uint], :pointer
            attach_function :"#{prefix}plan_guru64_split_dft",
                            [:int, :pointer, :int, :pointer, :pointer, :pointer, :pointer, :pointer, :uint], :pointer
            attach_function :"#{prefix}plan_guru64_dft_r2c",
                            [:int, :pointer, :int, :pointer, :pointer, :pointer, :uint], :pointer
            attach_function :"#{prefix}plan_guru64_split_dft_r2c",
                            [:int, :pointer, :int, :pointer, :pointer, :pointer, :pointer, :uint], :pointer
            attach_function :"#{prefix}plan_guru64_dft_c2r",
                            [:int, :pointer, :int, :pointer, :pointer, :pointer, :uint], :pointer
            attach_function :"#{prefix}plan_guru64_split_dft_c2r",
                            [:int, :pointer, :int, :pointer, :pointer, :pointer, :pointer, :uint], :pointer
            attach_function :"#{prefix}plan_guru64_r2r",
                            [:int, :pointer, :int, :pointer, :pointer, :pointer, :pointer, :uint], :pointer

            # --- New-array Execute ---
            attach_function :"#{prefix}execute_dft", [:pointer, :pointer, :pointer], :void
            attach_function :"#{prefix}execute_split_dft", [:pointer, :pointer, :pointer, :pointer, :pointer], :void
            attach_function :"#{prefix}execute_dft_r2c", [:pointer, :pointer, :pointer], :void
            attach_function :"#{prefix}execute_split_dft_r2c", [:pointer, :pointer, :pointer, :pointer], :void
            attach_function :"#{prefix}execute_dft_c2r", [:pointer, :pointer, :pointer], :void
            attach_function :"#{prefix}execute_split_dft_c2r", [:pointer, :pointer, :pointer, :pointer], :void
            attach_function :"#{prefix}execute_r2r", [:pointer, :pointer, :pointer], :void

            # --- Memory ---
            attach_function :"#{prefix}malloc", [:size_t], :pointer
            attach_function :"#{prefix}alloc_real", [:size_t], :pointer
            attach_function :"#{prefix}alloc_complex", [:size_t], :pointer
            attach_function :"#{prefix}free", [:pointer], :void

            # --- Wisdom ---
            attach_function :"#{prefix}export_wisdom_to_filename", [:string], :int
            attach_function :"#{prefix}export_wisdom_to_file", [:pointer], :void
            attach_function :"#{prefix}export_wisdom_to_string", [], :pointer
            attach_function :"#{prefix}export_wisdom", [:"#{prefix}write_char_func", :pointer], :void
            attach_function :"#{prefix}import_system_wisdom", [], :int
            attach_function :"#{prefix}import_wisdom_from_filename", [:string], :int
            attach_function :"#{prefix}import_wisdom_from_file", [:pointer], :int
            attach_function :"#{prefix}import_wisdom_from_string", [:string], :int
            attach_function :"#{prefix}import_wisdom", [:"#{prefix}read_char_func", :pointer], :int
            attach_function :"#{prefix}forget_wisdom", [], :void

            # --- Utility ---
            attach_function :"#{prefix}cleanup", [], :void
            attach_function :"#{prefix}set_timelimit", [:double], :void
            attach_function :"#{prefix}flops", [:pointer, :pointer, :pointer, :pointer], :void
            attach_function :"#{prefix}estimate_cost", [:pointer], :double
            attach_function :"#{prefix}cost", [:pointer], :double
            attach_function :"#{prefix}alignment_of", [:pointer], :int
            attach_function :"#{prefix}fprint_plan", [:pointer, :pointer], :void
            attach_function :"#{prefix}print_plan", [:pointer], :void
            attach_function :"#{prefix}sprint_plan", [:pointer], :pointer
          end

          mod.instance_variable_set(:@available, true)
        rescue LoadError
          # Library not available — module remains unavailable
        end
      end
    end
  end
end
