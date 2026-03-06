# frozen_string_literal: true

RSpec.describe "Advanced Interface (many)" do
  let(:precision) { :double }

  describe "many_dft" do
    it "performs batched 1D DFT" do
      n = 8
      howmany = 4
      total = n * howmany
      input = FFTW3::AlignedMemory.new(total, type: :complex, precision: precision)
      output = FFTW3::AlignedMemory.new(total, type: :complex, precision: precision)

      data = total.times.map { Complex(rand, 0.0) }
      input.write(data)

      plan = FFTW3::Plan.many_dft(
        rank: 1, n: [n], howmany: howmany,
        input: input, inembed: nil, istride: 1, idist: n,
        output: output, onembed: nil, ostride: 1, odist: n,
        direction: :forward
      )
      plan.execute

      result = output.read
      expect(result.length).to eq(total)
      plan.destroy!
    end
  end

  describe "many_dft_r2c" do
    it "performs batched R2C" do
      n = 8
      howmany = 3
      out_n = n / 2 + 1
      input = FFTW3::AlignedMemory.new(n * howmany, type: :real, precision: precision)
      output = FFTW3::AlignedMemory.new(out_n * howmany, type: :complex, precision: precision)

      data = (n * howmany).times.map { rand }
      input.write(data)

      plan = FFTW3::Plan.many_dft_r2c(
        rank: 1, n: [n], howmany: howmany,
        input: input, inembed: nil, istride: 1, idist: n,
        output: output, onembed: nil, ostride: 1, odist: out_n
      )
      plan.execute

      result = output.read
      expect(result.length).to eq(out_n * howmany)
      plan.destroy!
    end
  end

  describe "many_dft_c2r" do
    it "performs batched C2R" do
      n = 8
      howmany = 3
      complex_n = n / 2 + 1
      input = FFTW3::AlignedMemory.new(complex_n * howmany, type: :complex, precision: precision)
      output = FFTW3::AlignedMemory.new(n * howmany, type: :real, precision: precision)

      data = (complex_n * howmany).times.map { Complex(rand, rand) }
      input.write(data)

      plan = FFTW3::Plan.many_dft_c2r(
        rank: 1, n: [n], howmany: howmany,
        input: input, inembed: nil, istride: 1, idist: complex_n,
        output: output, onembed: nil, ostride: 1, odist: n
      )
      plan.execute

      result = output.read
      expect(result.length).to eq(n * howmany)
      plan.destroy!
    end
  end

  describe "many_r2r" do
    it "performs batched R2R" do
      n = 8
      howmany = 3
      total = n * howmany
      input = FFTW3::AlignedMemory.new(total, type: :real, precision: precision)
      output = FFTW3::AlignedMemory.new(total, type: :real, precision: precision)

      data = total.times.map { rand }
      input.write(data)

      plan = FFTW3::Plan.many_r2r(
        rank: 1, n: [n], howmany: howmany,
        input: input, inembed: nil, istride: 1, idist: n,
        output: output, onembed: nil, ostride: 1, odist: n,
        kinds: [FFTW3::R2HC]
      )
      plan.execute

      result = output.read
      expect(result.length).to eq(total)
      plan.destroy!
    end
  end
end
