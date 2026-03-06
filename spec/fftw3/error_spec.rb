# frozen_string_literal: true

RSpec.describe FFTW3::Error do
  describe FFTW3::Error::PlanError do
    it "is a StandardError" do
      expect(FFTW3::Error::PlanError.new).to be_a(StandardError)
    end
  end

  describe FFTW3::Error::LibraryNotFound do
    it "is a StandardError" do
      expect(FFTW3::Error::LibraryNotFound.new).to be_a(StandardError)
    end
  end

  describe FFTW3::Error::InvalidArgument do
    it "is a StandardError" do
      expect(FFTW3::Error::InvalidArgument.new).to be_a(StandardError)
    end
  end

  describe "invalid direction" do
    it "raises InvalidArgument for bad direction" do
      n = 8
      input = FFTW3::AlignedMemory.new(n, type: :complex)
      output = FFTW3::AlignedMemory.new(n, type: :complex)
      input.write(n.times.map { Complex(0, 0) })

      expect {
        FFTW3::Plan.dft_1d(n, input, output, direction: :invalid)
      }.to raise_error(FFTW3::Error::InvalidArgument)
    end
  end
end
