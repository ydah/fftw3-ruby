# frozen_string_literal: true

RSpec.describe FFTW3 do
  it "has a version number" do
    expect(FFTW3::VERSION).not_to be_nil
  end

  describe ".available_precisions" do
    it "includes :double" do
      expect(FFTW3.available_precisions).to include(:double)
    end
  end

  describe ".double_available?" do
    it "returns true when libfftw3 is installed" do
      expect(FFTW3.double_available?).to be true
    end
  end
end
