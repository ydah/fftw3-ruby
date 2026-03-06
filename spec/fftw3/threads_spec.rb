# frozen_string_literal: true

RSpec.describe FFTW3::Threads do
  let(:precision) { :double }

  describe ".init" do
    it "initializes thread support" do
      expect { FFTW3::Threads.init(precision: precision) }.not_to raise_error
    end
  end

  describe ".plan_with_nthreads" do
    it "sets the number of threads" do
      FFTW3::Threads.init(precision: precision)
      expect { FFTW3::Threads.plan_with_nthreads(2, precision: precision) }.not_to raise_error
    end
  end

  describe ".cleanup" do
    it "cleans up thread resources" do
      FFTW3::Threads.init(precision: precision)
      expect { FFTW3::Threads.cleanup(precision: precision) }.not_to raise_error
    end
  end

  describe ".planner_nthreads" do
    it "returns the configured planner thread count when supported" do
      FFTW3::Threads.init(precision: precision)
      FFTW3::Threads.plan_with_nthreads(2, precision: precision)

      value = FFTW3::Threads.planner_nthreads(precision: precision)
      skip "planner_nthreads is not supported by this FFTW build" if value.nil?

      expect(value).to eq(2)
    end
  end
end
