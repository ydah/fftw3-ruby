# frozen_string_literal: true

RSpec.describe "Real-to-Real (R2R)" do
  let(:precision) { :double }
  let(:n) { 8 }

  shared_examples "r2r transform" do |kind_name, kind_value|
    it "performs #{kind_name} transform" do
      input = FFTW3::AlignedMemory.new(n, type: :real, precision: precision)
      output = FFTW3::AlignedMemory.new(n, type: :real, precision: precision)
      data = n.times.map { rand }
      input.write(data)

      plan = FFTW3::Plan.r2r_1d(n, input, output, kind: kind_value, flags: [:estimate])
      plan.execute

      result = output.read
      expect(result.length).to eq(n)
      expect(result).to all(be_a(::Float))
      plan.destroy!
    end
  end

  include_examples "r2r transform", "R2HC", FFTW3::R2HC
  include_examples "r2r transform", "HC2R", FFTW3::HC2R
  include_examples "r2r transform", "DHT", FFTW3::DHT
  include_examples "r2r transform", "REDFT00", FFTW3::REDFT00
  include_examples "r2r transform", "REDFT01", FFTW3::REDFT01
  include_examples "r2r transform", "REDFT10", FFTW3::REDFT10
  include_examples "r2r transform", "REDFT11", FFTW3::REDFT11
  include_examples "r2r transform", "RODFT00", FFTW3::RODFT00
  include_examples "r2r transform", "RODFT01", FFTW3::RODFT01
  include_examples "r2r transform", "RODFT10", FFTW3::RODFT10
  include_examples "r2r transform", "RODFT11", FFTW3::RODFT11

  describe "2D R2R" do
    it "performs 2D R2R transform" do
      n0 = 4
      n1 = 4
      total = n0 * n1
      input = FFTW3::AlignedMemory.new(total, type: :real, precision: precision)
      output = FFTW3::AlignedMemory.new(total, type: :real, precision: precision)
      data = total.times.map { rand }
      input.write(data)

      plan = FFTW3::Plan.r2r_2d(n0, n1, input, output,
                                kind0: FFTW3::R2HC, kind1: FFTW3::R2HC, flags: [:estimate])
      plan.execute

      result = output.read
      expect(result.length).to eq(total)
      plan.destroy!
    end
  end
end
