# frozen_string_literal: true

RSpec.describe "Complex-to-Real DFT (C2R)" do
  let(:precision) { :double }

  describe "1D C2R" do
    it "performs C2R transform" do
      n = 8
      complex_n = n / 2 + 1
      input = FFTW3::AlignedMemory.new(complex_n, type: :complex, precision: precision)
      output = FFTW3::AlignedMemory.new(n, type: :real, precision: precision)

      data = complex_n.times.map { Complex(rand, rand) }
      data[0] = Complex(data[0].real, 0.0)
      data[-1] = Complex(data[-1].real, 0.0)
      input.write(data)

      plan = FFTW3::Plan.dft_c2r_1d(n, input, output, flags: [:estimate])
      plan.execute

      result = output.read
      expect(result.length).to eq(n)
      expect(result).to all(be_a(::Float))
      plan.destroy!
    end
  end

  describe "2D C2R" do
    it "performs 2D C2R transform" do
      n0 = 4
      n1 = 4
      complex_n = n0 * (n1 / 2 + 1)
      input = FFTW3::AlignedMemory.new(complex_n, type: :complex, precision: precision)
      output = FFTW3::AlignedMemory.new(n0 * n1, type: :real, precision: precision)

      data = complex_n.times.map { Complex(rand, rand) }
      input.write(data)

      plan = FFTW3::Plan.dft_c2r_2d(n0, n1, input, output, flags: [:estimate])
      plan.execute

      result = output.read
      expect(result.length).to eq(n0 * n1)
      plan.destroy!
    end
  end

  describe "3D C2R" do
    it "performs 3D C2R transform" do
      n0 = 2
      n1 = 3
      n2 = 4
      complex_n = n0 * n1 * (n2 / 2 + 1)
      input = FFTW3::AlignedMemory.new(complex_n, type: :complex, precision: precision)
      output = FFTW3::AlignedMemory.new(n0 * n1 * n2, type: :real, precision: precision)

      data = complex_n.times.map { Complex(rand, rand) }
      input.write(data)

      plan = FFTW3::Plan.dft_c2r_3d(n0, n1, n2, input, output, flags: [:estimate])
      plan.execute

      result = output.read
      expect(result.length).to eq(n0 * n1 * n2)
      plan.destroy!
    end
  end

  describe "ND C2R" do
    it "performs ND C2R transform" do
      dims = [4, 4]
      total_out = dims.reduce(:*)
      total_in = dims[0..-2].reduce(1, :*) * (dims.last / 2 + 1)
      input = FFTW3::AlignedMemory.new(total_in, type: :complex, precision: precision)
      output = FFTW3::AlignedMemory.new(total_out, type: :real, precision: precision)

      data = total_in.times.map { Complex(rand, rand) }
      input.write(data)

      plan = FFTW3::Plan.dft_c2r(dims, input, output, flags: [:estimate])
      plan.execute

      result = output.read
      expect(result.length).to eq(total_out)
      plan.destroy!
    end
  end
end
