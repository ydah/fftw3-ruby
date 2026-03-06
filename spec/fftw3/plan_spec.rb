# frozen_string_literal: true

require "stringio"

RSpec.describe FFTW3::Plan do
  let(:n) { 8 }
  let(:precision) { :double }

  describe "#flops" do
    it "returns flop counts" do
      input = FFTW3::AlignedMemory.new(n, type: :complex, precision: precision)
      output = FFTW3::AlignedMemory.new(n, type: :complex, precision: precision)
      data = n.times.map { Complex(rand, 0.0) }
      input.write(data)

      plan = FFTW3::Plan.dft_1d(n, input, output, direction: :forward)

      flops = plan.flops
      expect(flops).to be_a(Hash)
      expect(flops).to have_key(:add)
      expect(flops).to have_key(:mul)
      expect(flops).to have_key(:fma)
      plan.destroy!
    end
  end

  describe "#cost" do
    it "returns the plan cost" do
      input = FFTW3::AlignedMemory.new(n, type: :complex, precision: precision)
      output = FFTW3::AlignedMemory.new(n, type: :complex, precision: precision)
      data = n.times.map { Complex(rand, 0.0) }
      input.write(data)

      plan = FFTW3::Plan.dft_1d(n, input, output, direction: :forward)

      cost = plan.cost
      expect(cost).to be_a(::Float)
      plan.destroy!
    end
  end

  describe "#estimate_cost" do
    it "returns the estimated cost" do
      input = FFTW3::AlignedMemory.new(n, type: :complex, precision: precision)
      output = FFTW3::AlignedMemory.new(n, type: :complex, precision: precision)
      data = n.times.map { Complex(rand, 0.0) }
      input.write(data)

      plan = FFTW3::Plan.dft_1d(n, input, output, direction: :forward)

      est = plan.estimate_cost
      expect(est).to be_a(::Float)
      plan.destroy!
    end
  end

  describe "#destroy!" do
    it "can be called multiple times" do
      input = FFTW3::AlignedMemory.new(n, type: :complex, precision: precision)
      output = FFTW3::AlignedMemory.new(n, type: :complex, precision: precision)
      data = n.times.map { Complex(rand, 0.0) }
      input.write(data)

      plan = FFTW3::Plan.dft_1d(n, input, output, direction: :forward)
      plan.destroy!
      expect { plan.destroy! }.not_to raise_error
    end
  end

  describe "#to_s" do
    it "returns a textual representation of the plan" do
      input = FFTW3::AlignedMemory.new(n, type: :complex, precision: precision)
      output = FFTW3::AlignedMemory.new(n, type: :complex, precision: precision)
      input.write(n.times.map { Complex(rand, 0.0) })

      plan = FFTW3::Plan.dft_1d(n, input, output, direction: :forward)

      expect(plan.to_s).to be_a(String)
      expect(plan.to_s).not_to be_empty
      plan.destroy!
    end
  end

  describe "#print" do
    it "writes the plan description to an IO object" do
      input = FFTW3::AlignedMemory.new(n, type: :complex, precision: precision)
      output = FFTW3::AlignedMemory.new(n, type: :complex, precision: precision)
      input.write(n.times.map { Complex(rand, 0.0) })

      plan = FFTW3::Plan.dft_1d(n, input, output, direction: :forward)
      io = StringIO.new

      plan.print(io)

      expect(io.string).not_to be_empty
      plan.destroy!
    end
  end

  describe "new-array execute" do
    it "executes with different buffers" do
      input = FFTW3::AlignedMemory.new(n, type: :complex, precision: precision)
      output = FFTW3::AlignedMemory.new(n, type: :complex, precision: precision)
      data = n.times.map { Complex(rand, 0.0) }
      input.write(data)

      plan = FFTW3::Plan.dft_1d(n, input, output, direction: :forward)
      plan.execute

      input2 = FFTW3::AlignedMemory.new(n, type: :complex, precision: precision)
      output2 = FFTW3::AlignedMemory.new(n, type: :complex, precision: precision)
      data2 = n.times.map { Complex(rand, 0.0) }
      input2.write(data2)

      plan.execute_dft(input2, output2)

      result = output2.read
      expect(result.length).to eq(n)
      plan.destroy!
    end
  end
end
