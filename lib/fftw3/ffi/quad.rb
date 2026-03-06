# frozen_string_literal: true

require_relative "binding_template"

module FFTW3
  module FFI
    module Quad; end

    BindingTemplate.define_bindings(
      Quad,
      "fftwq_",
      LibraryLoader.find(:quad)
    )
  end
end
