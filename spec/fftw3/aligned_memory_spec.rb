# frozen_string_literal: true

require "bigdecimal"

RSpec.describe FFTW3::AlignedMemory do
  describe "real memory" do
    it "allocates and reads/writes double real data" do
      n = 8
      mem = FFTW3::AlignedMemory.new(n, type: :real, precision: :double)
      data = n.times.map { |i| i.to_f }
      mem.write(data)

      result = mem.read
      expect(result).to eq(data)
      mem.free!
    end

    it "allocates and reads/writes float real data" do
      n = 8
      mem = FFTW3::AlignedMemory.new(n, type: :real, precision: :float)
      data = n.times.map { |i| i.to_f }
      mem.write(data)

      result = mem.read
      result.each_with_index do |val, i|
        expect(val).to be_within(1e-5).of(data[i])
      end
      mem.free!
    end

    it "allocates and reads/writes long double real data", skip: !FFTW3.long_double_available? do
      n = 8
      mem = FFTW3::AlignedMemory.new(n, type: :real, precision: :long_double)
      data = n.times.map { |i| BigDecimal((i.to_f / 3).to_s) }
      mem.write(data)

      result = mem.read
      result.each_with_index do |value, index|
        expect(value.to_f).to be_within(1e-15).of(data[index].to_f)
      end
      mem.free!
    end
  end

  describe "complex memory" do
    it "allocates and reads/writes double complex data" do
      n = 4
      mem = FFTW3::AlignedMemory.new(n, type: :complex, precision: :double)
      data = [Complex(1.0, 2.0), Complex(3.0, 4.0), Complex(5.0, 6.0), Complex(7.0, 8.0)]
      mem.write(data)

      result = mem.read
      expect(result).to eq(data)
      mem.free!
    end

    it "allocates and reads/writes float complex data" do
      n = 4
      mem = FFTW3::AlignedMemory.new(n, type: :complex, precision: :float)
      data = [Complex(1.0, 2.0), Complex(3.0, 4.0), Complex(5.0, 6.0), Complex(7.0, 8.0)]
      mem.write(data)

      result = mem.read
      result.each_with_index do |val, i|
        expect(val.real).to be_within(1e-5).of(data[i].real)
        expect(val.imaginary).to be_within(1e-5).of(data[i].imaginary)
      end
      mem.free!
    end

    it "allocates and reads/writes long double complex data", skip: !FFTW3.long_double_available? do
      n = 4
      mem = FFTW3::AlignedMemory.new(n, type: :complex, precision: :long_double)
      data = [
        Complex(BigDecimal("1.0"), BigDecimal("2.0")),
        Complex(BigDecimal("3.0"), BigDecimal("4.0")),
        Complex(BigDecimal("5.0"), BigDecimal("6.0")),
        Complex(BigDecimal("7.0"), BigDecimal("8.0"))
      ]
      mem.write(data)

      result = mem.read
      expect(result.map { |value| [value.real.to_s("F"), value.imaginary.to_s("F")] }).to eq(
        data.map { |value| [value.real.to_s("F"), value.imaginary.to_s("F")] }
      )
      mem.free!
    end
  end

  describe "#free!" do
    it "can be called multiple times without error" do
      mem = FFTW3::AlignedMemory.new(8, type: :real, precision: :double)
      mem.free!
      expect { mem.free! }.not_to raise_error
    end
  end
end
