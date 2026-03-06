# frozen_string_literal: true

require "stringio"
require "tempfile"

RSpec.describe FFTW3::Wisdom do
  let(:precision) { :double }

  after do
    FFTW3::Wisdom.forget!(precision: precision)
  end

  describe ".export_to_string / .import_from_string" do
    it "exports and imports wisdom via string" do
      n = 16
      input = FFTW3::AlignedMemory.new(n, type: :complex, precision: precision)
      output = FFTW3::AlignedMemory.new(n, type: :complex, precision: precision)
      data = n.times.map { Complex(rand, 0.0) }
      input.write(data)

      plan = FFTW3::Plan.dft_1d(n, input, output, direction: :forward, flags: [:estimate])
      plan.execute
      plan.destroy!

      wisdom_str = FFTW3::Wisdom.export_to_string(precision: precision)
      expect(wisdom_str).to be_a(String)
      expect(wisdom_str).not_to be_empty

      FFTW3::Wisdom.forget!(precision: precision)
      result = FFTW3::Wisdom.import_from_string(wisdom_str, precision: precision)
      expect(result).to be true
    end
  end

  describe ".export_to_file / .import_from_file" do
    it "exports and imports wisdom via file" do
      n = 16
      input = FFTW3::AlignedMemory.new(n, type: :complex, precision: precision)
      output = FFTW3::AlignedMemory.new(n, type: :complex, precision: precision)
      data = n.times.map { Complex(rand, 0.0) }
      input.write(data)

      plan = FFTW3::Plan.dft_1d(n, input, output, direction: :forward, flags: [:estimate])
      plan.execute
      plan.destroy!

      Tempfile.create("fftw_wisdom") do |f|
        result = FFTW3::Wisdom.export_to_file(f.path, precision: precision)
        expect(result).to be true

        FFTW3::Wisdom.forget!(precision: precision)
        result = FFTW3::Wisdom.import_from_file(f.path, precision: precision)
        expect(result).to be true
      end
    end
  end

  describe ".export_to_io / .import_from_io" do
    it "exports and imports wisdom via IO callbacks" do
      n = 16
      input = FFTW3::AlignedMemory.new(n, type: :complex, precision: precision)
      output = FFTW3::AlignedMemory.new(n, type: :complex, precision: precision)
      data = n.times.map { Complex(rand, 0.0) }
      input.write(data)

      plan = FFTW3::Plan.dft_1d(n, input, output, direction: :forward, flags: [:estimate])
      plan.execute
      plan.destroy!

      io = StringIO.new
      FFTW3::Wisdom.export_to_io(io, precision: precision)
      expect(io.string).not_to be_empty

      FFTW3::Wisdom.forget!(precision: precision)
      imported = FFTW3::Wisdom.import_from_io(StringIO.new(io.string), precision: precision)
      expect(imported).to be true
    end
  end

  describe ".import_system" do
    it "returns a boolean result" do
      expect([true, false]).to include(FFTW3::Wisdom.import_system(precision: precision))
    end
  end

  describe ".forget!" do
    it "clears wisdom" do
      expect { FFTW3::Wisdom.forget!(precision: precision) }.not_to raise_error
    end
  end
end
