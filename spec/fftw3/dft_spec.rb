# frozen_string_literal: true

RSpec.describe "Basic Complex DFT" do
  let(:n) { 8 }
  let(:precision) { :double }

  describe "1D DFT" do
    it "performs forward DFT" do
      input = FFTW3::AlignedMemory.new(n, type: :complex, precision: precision)
      output = FFTW3::AlignedMemory.new(n, type: :complex, precision: precision)
      data = (0...n).map { |i| Complex(Math.sin(2 * Math::PI * i / n), 0.0) }
      input.write(data)

      plan = FFTW3::Plan.dft_1d(n, input, output, direction: :forward)
      plan.execute

      result = output.read
      expect(result).to be_an(Array)
      expect(result.length).to eq(n)
      plan.destroy!
    end

    it "performs backward DFT" do
      input = FFTW3::AlignedMemory.new(n, type: :complex, precision: precision)
      output = FFTW3::AlignedMemory.new(n, type: :complex, precision: precision)
      data = (0...n).map { |i| Complex(Math.sin(2 * Math::PI * i / n), 0.0) }
      input.write(data)

      plan = FFTW3::Plan.dft_1d(n, input, output, direction: :backward)
      plan.execute

      result = output.read
      expect(result.length).to eq(n)
      plan.destroy!
    end
  end

  describe "2D DFT" do
    it "performs forward 2D DFT" do
      n0 = 4
      n1 = 4
      total = n0 * n1
      input = FFTW3::AlignedMemory.new(total, type: :complex, precision: precision)
      output = FFTW3::AlignedMemory.new(total, type: :complex, precision: precision)
      data = total.times.map { Complex(rand, 0.0) }
      input.write(data)

      plan = FFTW3::Plan.dft_2d(n0, n1, input, output, direction: :forward)
      plan.execute

      result = output.read
      expect(result.length).to eq(total)
      plan.destroy!
    end
  end

  describe "3D DFT" do
    it "performs forward 3D DFT" do
      n0 = 2
      n1 = 3
      n2 = 4
      total = n0 * n1 * n2
      input = FFTW3::AlignedMemory.new(total, type: :complex, precision: precision)
      output = FFTW3::AlignedMemory.new(total, type: :complex, precision: precision)
      data = total.times.map { Complex(rand, 0.0) }
      input.write(data)

      plan = FFTW3::Plan.dft_3d(n0, n1, n2, input, output, direction: :forward)
      plan.execute

      result = output.read
      expect(result.length).to eq(total)
      plan.destroy!
    end
  end

  describe "N-dimensional DFT" do
    it "performs forward ND DFT" do
      dims = [4, 4]
      total = dims.reduce(:*)
      input = FFTW3::AlignedMemory.new(total, type: :complex, precision: precision)
      output = FFTW3::AlignedMemory.new(total, type: :complex, precision: precision)
      data = total.times.map { Complex(rand, 0.0) }
      input.write(data)

      plan = FFTW3::Plan.dft(dims, input, output, direction: :forward)
      plan.execute

      result = output.read
      expect(result.length).to eq(total)
      plan.destroy!
    end
  end
end
