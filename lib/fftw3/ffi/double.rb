# frozen_string_literal: true

require_relative "binding_template"

module FFTW3
  module FFI
    module Double; end

    BindingTemplate.define_bindings(
      Double,
      "fftw_",
      LibraryLoader.find(:double)
    )
  end
end
