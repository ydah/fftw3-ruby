# frozen_string_literal: true

module FFTW3
  module Error
    class PlanError < StandardError; end
    class LibraryNotFound < StandardError; end
    class InvalidArgument < StandardError; end
  end
end
