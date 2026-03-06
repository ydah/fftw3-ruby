# frozen_string_literal: true

require "bigdecimal"

RSpec.describe "Long double precision", skip: !FFTW3.long_double_available? do
  it "performs DFT roundtrip with long double precision" do
    n = 16
    input = FFTW3::AlignedMemory.new(n, type: :complex, precision: :long_double)
    freq_domain = FFTW3::AlignedMemory.new(n, type: :complex, precision: :long_double)
    output = FFTW3::AlignedMemory.new(n, type: :complex, precision: :long_double)

    original = n.times.map do |i|
      real = BigDecimal(Math.sin(2 * Math::PI * i / n).to_s)
      Complex(real, BigDecimal("0"))
    end
    input.write(original)

    forward = FFTW3::Plan.dft_1d(n, input, freq_domain, direction: :forward, precision: :long_double)
    forward.execute
    forward.destroy!

    backward = FFTW3::Plan.dft_1d(n, freq_domain, output, direction: :backward, precision: :long_double)
    backward.execute
    backward.destroy!

    result = output.read
    result.each_with_index do |value, index|
      expect((value.real / n).to_f).to be_within(1e-12).of(original[index].real.to_f)
      expect((value.imaginary / n).to_f).to be_within(1e-12).of(original[index].imaginary.to_f)
    end
  end
end
