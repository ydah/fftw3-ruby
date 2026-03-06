# frozen_string_literal: true

RSpec.describe "Double precision" do
  it "performs DFT roundtrip with double precision" do
    n = 16
    input = FFTW3::AlignedMemory.new(n, type: :complex, precision: :double)
    freq_domain = FFTW3::AlignedMemory.new(n, type: :complex, precision: :double)
    output = FFTW3::AlignedMemory.new(n, type: :complex, precision: :double)

    original = n.times.map { |i| Complex(Math.sin(2 * Math::PI * i / n), 0.0) }
    input.write(original)

    forward = FFTW3::Plan.dft_1d(n, input, freq_domain, direction: :forward, precision: :double)
    forward.execute
    forward.destroy!

    backward = FFTW3::Plan.dft_1d(n, freq_domain, output, direction: :backward, precision: :double)
    backward.execute
    backward.destroy!

    result = output.read
    result.each_with_index do |c, i|
      expect(c.real / n).to be_within(1e-10).of(original[i].real)
      expect(c.imaginary / n).to be_within(1e-10).of(original[i].imaginary)
    end
  end
end
