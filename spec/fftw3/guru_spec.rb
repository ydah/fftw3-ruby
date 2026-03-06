# frozen_string_literal: true

RSpec.describe "Guru Interface" do
  let(:precision) { :double }

  describe "guru_dft" do
    it "performs guru DFT with iodim" do
      n = 8
      input = FFTW3::AlignedMemory.new(n, type: :complex, precision: precision)
      output = FFTW3::AlignedMemory.new(n, type: :complex, precision: precision)
      data = n.times.map { Complex(rand, 0.0) }
      input.write(data)

      dims = [{ n: n, is: 1, os: 1 }]
      howmany_dims = []

      plan = FFTW3::Plan.guru_dft(dims, howmany_dims, input, output,
                                  sign: :forward, flags: [:estimate])
      plan.execute

      result = output.read
      expect(result.length).to eq(n)
      plan.destroy!
    end
  end

  describe "guru_split_dft" do
    it "performs guru split DFT" do
      n = 8
      ri = FFTW3::AlignedMemory.new(n, type: :real, precision: precision)
      ii = FFTW3::AlignedMemory.new(n, type: :real, precision: precision)
      ro = FFTW3::AlignedMemory.new(n, type: :real, precision: precision)
      io = FFTW3::AlignedMemory.new(n, type: :real, precision: precision)

      ri.write(n.times.map { rand })
      ii.write(n.times.map { 0.0 })

      dims = [{ n: n, is: 1, os: 1 }]

      plan = FFTW3::Plan.guru_split_dft(dims, [], ri, ii, ro, io, flags: [:estimate])
      plan.execute

      result_real = ro.read
      result_imag = io.read
      expect(result_real.length).to eq(n)
      expect(result_imag.length).to eq(n)
      plan.destroy!
    end
  end

  describe "guru_dft_r2c" do
    it "performs guru R2C" do
      n = 8
      out_n = n / 2 + 1
      input = FFTW3::AlignedMemory.new(n, type: :real, precision: precision)
      output = FFTW3::AlignedMemory.new(out_n, type: :complex, precision: precision)

      input.write(n.times.map { rand })
      dims = [{ n: n, is: 1, os: 1 }]

      plan = FFTW3::Plan.guru_dft_r2c(dims, [], input, output, flags: [:estimate])
      plan.execute

      result = output.read
      expect(result.length).to eq(out_n)
      plan.destroy!
    end
  end

  describe "guru_dft_c2r" do
    it "performs guru C2R" do
      n = 8
      complex_n = n / 2 + 1
      input = FFTW3::AlignedMemory.new(complex_n, type: :complex, precision: precision)
      output = FFTW3::AlignedMemory.new(n, type: :real, precision: precision)

      data = complex_n.times.map { Complex(rand, rand) }
      data[0] = Complex(data[0].real, 0.0)
      data[-1] = Complex(data[-1].real, 0.0)
      input.write(data)

      dims = [{ n: n, is: 1, os: 1 }]

      plan = FFTW3::Plan.guru_dft_c2r(dims, [], input, output, flags: [:estimate])
      plan.execute

      result = output.read
      expect(result.length).to eq(n)
      plan.destroy!
    end
  end

  describe "guru_r2r" do
    it "performs guru R2R" do
      n = 8
      input = FFTW3::AlignedMemory.new(n, type: :real, precision: precision)
      output = FFTW3::AlignedMemory.new(n, type: :real, precision: precision)
      input.write(n.times.map { rand })

      dims = [{ n: n, is: 1, os: 1 }]

      plan = FFTW3::Plan.guru_r2r(dims, [], input, output,
                                  kinds: [FFTW3::R2HC], flags: [:estimate])
      plan.execute

      result = output.read
      expect(result.length).to eq(n)
      plan.destroy!
    end
  end

  describe "batched guru_dft" do
    it "performs batched guru DFT" do
      n = 8
      batch = 4
      total = n * batch
      input = FFTW3::AlignedMemory.new(total, type: :complex, precision: precision)
      output = FFTW3::AlignedMemory.new(total, type: :complex, precision: precision)
      data = total.times.map { Complex(rand, 0.0) }
      input.write(data)

      dims = [{ n: n, is: 1, os: 1 }]
      howmany_dims = [{ n: batch, is: n, os: n }]

      plan = FFTW3::Plan.guru_dft(dims, howmany_dims, input, output,
                                  sign: :forward, flags: [:estimate])
      plan.execute

      result = output.read
      expect(result.length).to eq(total)
      plan.destroy!
    end
  end
end
