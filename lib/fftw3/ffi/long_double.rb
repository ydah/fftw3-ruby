# frozen_string_literal: true

require_relative "binding_template"

module FFTW3
  module FFI
    module LongDouble; end

    BindingTemplate.define_bindings(
      LongDouble,
      "fftwl_",
      LibraryLoader.find(:long_double)
    )
  end
end
