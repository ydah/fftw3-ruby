# frozen_string_literal: true

RSpec.describe "DFT Roundtrip" do
  describe "complex DFT roundtrip (double)" do
    it "recovers original data after forward + backward DFT" do
      n = 32
      input = FFTW3::AlignedMemory.new(n, type: :complex, precision: :double)
      freq = FFTW3::AlignedMemory.new(n, type: :complex, precision: :double)
      output = FFTW3::AlignedMemory.new(n, type: :complex, precision: :double)

      original = n.times.map { Complex(rand, rand) }
      input.write(original)

      fwd = FFTW3::Plan.dft_1d(n, input, freq, direction: :forward)
      fwd.execute
      fwd.destroy!

      bwd = FFTW3::Plan.dft_1d(n, freq, output, direction: :backward)
      bwd.execute
      bwd.destroy!

      result = output.read
      result.each_with_index do |c, i|
        expect(c.real / n).to be_within(1e-10).of(original[i].real)
        expect(c.imaginary / n).to be_within(1e-10).of(original[i].imaginary)
      end
    end
  end

  describe "R2C -> C2R roundtrip (double)" do
    it "recovers original real data after R2C + C2R" do
      n = 32
      complex_n = n / 2 + 1
      input = FFTW3::AlignedMemory.new(n, type: :real, precision: :double)
      freq = FFTW3::AlignedMemory.new(complex_n, type: :complex, precision: :double)
      output = FFTW3::AlignedMemory.new(n, type: :real, precision: :double)

      original = n.times.map { rand }
      input.write(original)

      fwd = FFTW3::Plan.dft_r2c_1d(n, input, freq)
      fwd.execute
      fwd.destroy!

      bwd = FFTW3::Plan.dft_c2r_1d(n, freq, output)
      bwd.execute
      bwd.destroy!

      result = output.read
      result.each_with_index do |val, i|
        expect(val / n).to be_within(1e-10).of(original[i])
      end
    end
  end

  describe "Parseval's theorem" do
    it "energy in time domain equals energy in frequency domain" do
      n = 64
      input = FFTW3::AlignedMemory.new(n, type: :complex, precision: :double)
      output = FFTW3::AlignedMemory.new(n, type: :complex, precision: :double)

      original = n.times.map { Complex(rand, rand) }
      input.write(original)

      plan = FFTW3::Plan.dft_1d(n, input, output, direction: :forward)
      plan.execute
      plan.destroy!

      time_energy = original.sum { |c| c.abs2 }
      freq_result = output.read
      freq_energy = freq_result.sum { |c| c.abs2 } / n

      expect(freq_energy).to be_within(1e-8).of(time_energy)
    end
  end

  describe "known signal: single frequency sin wave" do
    it "produces peak at the correct frequency bin" do
      n = 64
      freq_bin = 5
      input = FFTW3::AlignedMemory.new(n, type: :complex, precision: :double)
      output = FFTW3::AlignedMemory.new(n, type: :complex, precision: :double)

      data = n.times.map { |i| Complex(Math.sin(2 * Math::PI * freq_bin * i / n), 0.0) }
      input.write(data)

      plan = FFTW3::Plan.dft_1d(n, input, output, direction: :forward)
      plan.execute
      plan.destroy!

      result = output.read
      magnitudes = result.map(&:abs)
      peak_index = magnitudes.each_with_index.max_by { |mag, _| mag }[1]

      expect(peak_index).to eq(freq_bin).or eq(n - freq_bin)
    end
  end
end
