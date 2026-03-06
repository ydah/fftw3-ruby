# frozen_string_literal: true

RSpec.describe "Guru64 Interface" do
  let(:precision) { :double }

  describe "guru64_dft" do
    it "performs guru64 DFT" do
      n = 8
      input = FFTW3::AlignedMemory.new(n, type: :complex, precision: precision)
      output = FFTW3::AlignedMemory.new(n, type: :complex, precision: precision)
      data = n.times.map { Complex(rand, 0.0) }
      input.write(data)

      dims = [{ n: n, is: 1, os: 1 }]

      plan = FFTW3::Plan.guru64_dft(dims, [], input, output,
                                    sign: :forward, flags: [:estimate])
      plan.execute

      result = output.read
      expect(result.length).to eq(n)
      plan.destroy!
    end
  end

  describe "guru64_dft_r2c" do
    it "performs guru64 R2C" do
      n = 8
      out_n = n / 2 + 1
      input = FFTW3::AlignedMemory.new(n, type: :real, precision: precision)
      output = FFTW3::AlignedMemory.new(out_n, type: :complex, precision: precision)
      input.write(n.times.map { rand })

      dims = [{ n: n, is: 1, os: 1 }]

      plan = FFTW3::Plan.guru64_dft_r2c(dims, [], input, output, flags: [:estimate])
      plan.execute

      result = output.read
      expect(result.length).to eq(out_n)
      plan.destroy!
    end
  end

  describe "guru64_dft_c2r" do
    it "performs guru64 C2R" do
      n = 8
      complex_n = n / 2 + 1
      input = FFTW3::AlignedMemory.new(complex_n, type: :complex, precision: precision)
      output = FFTW3::AlignedMemory.new(n, type: :real, precision: precision)

      data = complex_n.times.map { Complex(rand, rand) }
      data[0] = Complex(data[0].real, 0.0)
      data[-1] = Complex(data[-1].real, 0.0)
      input.write(data)

      dims = [{ n: n, is: 1, os: 1 }]

      plan = FFTW3::Plan.guru64_dft_c2r(dims, [], input, output, flags: [:estimate])
      plan.execute

      result = output.read
      expect(result.length).to eq(n)
      plan.destroy!
    end
  end

  describe "guru64_r2r" do
    it "performs guru64 R2R" do
      n = 8
      input = FFTW3::AlignedMemory.new(n, type: :real, precision: precision)
      output = FFTW3::AlignedMemory.new(n, type: :real, precision: precision)
      input.write(n.times.map { rand })

      dims = [{ n: n, is: 1, os: 1 }]

      plan = FFTW3::Plan.guru64_r2r(dims, [], input, output,
                                    kinds: [FFTW3::R2HC], flags: [:estimate])
      plan.execute

      result = output.read
      expect(result.length).to eq(n)
      plan.destroy!
    end
  end
end
