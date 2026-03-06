# frozen_string_literal: true

RSpec.describe "Float precision", skip: !FFTW3.float_available? do
  it "performs DFT roundtrip with float precision" do
    n = 16
    input = FFTW3::AlignedMemory.new(n, type: :complex, precision: :float)
    freq_domain = FFTW3::AlignedMemory.new(n, type: :complex, precision: :float)
    output = FFTW3::AlignedMemory.new(n, type: :complex, precision: :float)

    original = n.times.map { |i| Complex(Math.sin(2 * Math::PI * i / n), 0.0) }
    input.write(original)

    forward = FFTW3::Plan.dft_1d(n, input, freq_domain, direction: :forward, precision: :float)
    forward.execute
    forward.destroy!

    backward = FFTW3::Plan.dft_1d(n, freq_domain, output, direction: :backward, precision: :float)
    backward.execute
    backward.destroy!

    result = output.read
    result.each_with_index do |c, i|
      expect(c.real / n).to be_within(1e-5).of(original[i].real)
      expect(c.imaginary / n).to be_within(1e-5).of(original[i].imaginary)
    end
  end
end
