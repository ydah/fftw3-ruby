# frozen_string_literal: true

require_relative "binding_template"

module FFTW3
  module FFI
    module Float; end

    BindingTemplate.define_bindings(
      Float,
      "fftwf_",
      LibraryLoader.find(:float)
    )
  end
end
