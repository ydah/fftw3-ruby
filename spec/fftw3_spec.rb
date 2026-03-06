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

  describe ".version" do
    it "exposes the linked FFTW version string" do
      expect(FFTW3.version).to be_a(String)
      expect(FFTW3.version).to match(/\Afftw-/)
    end
  end

  describe ".compiler" do
    it "exposes the linked FFTW compiler string" do
      expect(FFTW3.compiler).to be_a(String)
      expect(FFTW3.compiler).not_to be_empty
    end
  end

  describe ".codelet_optimizations" do
    it "exposes the codelet optimization string" do
      expect(FFTW3.codelet_optimizations).to be_a(String)
    end
  end
end
