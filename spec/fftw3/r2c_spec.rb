# frozen_string_literal: true

RSpec.describe "Real-to-Complex DFT (R2C)" do
  let(:precision) { :double }

  describe "1D R2C" do
    it "performs R2C transform" do
      n = 8
      output_n = n / 2 + 1
      input = FFTW3::AlignedMemory.new(n, type: :real, precision: precision)
      output = FFTW3::AlignedMemory.new(output_n, type: :complex, precision: precision)

      data = (0...n).map { |i| Math.sin(2 * Math::PI * i / n) }
      input.write(data)

      plan = FFTW3::Plan.dft_r2c_1d(n, input, output, flags: [:estimate])
      plan.execute

      result = output.read
      expect(result.length).to eq(output_n)
      plan.destroy!
    end
  end

  describe "2D R2C" do
    it "performs 2D R2C transform" do
      n0 = 4
      n1 = 4
      output_n = n0 * (n1 / 2 + 1)
      input = FFTW3::AlignedMemory.new(n0 * n1, type: :real, precision: precision)
      output = FFTW3::AlignedMemory.new(output_n, type: :complex, precision: precision)

      data = (n0 * n1).times.map { rand }
      input.write(data)

      plan = FFTW3::Plan.dft_r2c_2d(n0, n1, input, output, flags: [:estimate])
      plan.execute

      result = output.read
      expect(result.length).to eq(output_n)
      plan.destroy!
    end
  end

  describe "3D R2C" do
    it "performs 3D R2C transform" do
      n0 = 2
      n1 = 3
      n2 = 4
      output_n = n0 * n1 * (n2 / 2 + 1)
      input = FFTW3::AlignedMemory.new(n0 * n1 * n2, type: :real, precision: precision)
      output = FFTW3::AlignedMemory.new(output_n, type: :complex, precision: precision)

      data = (n0 * n1 * n2).times.map { rand }
      input.write(data)

      plan = FFTW3::Plan.dft_r2c_3d(n0, n1, n2, input, output, flags: [:estimate])
      plan.execute

      result = output.read
      expect(result.length).to eq(output_n)
      plan.destroy!
    end
  end

  describe "ND R2C" do
    it "performs ND R2C transform" do
      dims = [4, 4]
      total_in = dims.reduce(:*)
      total_out = dims[0..-2].reduce(1, :*) * (dims.last / 2 + 1)
      input = FFTW3::AlignedMemory.new(total_in, type: :real, precision: precision)
      output = FFTW3::AlignedMemory.new(total_out, type: :complex, precision: precision)

      data = total_in.times.map { rand }
      input.write(data)

      plan = FFTW3::Plan.dft_r2c(dims, input, output, flags: [:estimate])
      plan.execute

      result = output.read
      expect(result.length).to eq(total_out)
      plan.destroy!
    end
  end
end
