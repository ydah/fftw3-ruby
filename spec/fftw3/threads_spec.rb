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

  describe ".set_callback_supported?" do
    it "returns whether the linked FFTW threads library exposes callback hooks" do
      expect([true, false]).to include(FFTW3::Threads.set_callback_supported?(precision: precision))
    end
  end

  describe ".set_callback" do
    after do
      FFTW3::Threads.set_callback(nil, precision: precision) if FFTW3::Threads.set_callback_supported?(precision: precision)
      FFTW3::Threads.cleanup(precision: precision)
    end

    it "rejects objects that do not respond to #call" do
      expect {
        FFTW3::Threads.set_callback(Object.new, precision: precision)
      }.to raise_error(FFTW3::Error::InvalidArgument, /callback must respond to #call/)
    end

    it "registers a callback and passes user data through to the parallel loop" do
      skip "threads_set_callback is not supported by this FFTW build" unless FFTW3::Threads.set_callback_supported?(precision: precision)

      marker = ::FFI::MemoryPointer.new(:int)
      marker.write_int(1234)

      callback_calls = 0
      data_values = []

      FFTW3::Threads.set_callback(data: marker, precision: precision) do |work, jobdata, elsize, njobs, data_ptr|
        callback_calls += 1
        data_values << data_ptr.read_int

        njobs.times do |index|
          work.call(jobdata + (elsize * index))
        end
      end

      FFTW3::Threads.init(precision: precision)
      FFTW3::Threads.plan_with_nthreads(2, precision: precision)

      n = 1 << 15
      input = FFTW3::AlignedMemory.new(n, type: :complex, precision: precision)
      output = FFTW3::AlignedMemory.new(n, type: :complex, precision: precision)
      input.write(Array.new(n) { |i| Complex(Math.sin(i), Math.cos(i)) })

      plan = FFTW3::Plan.dft_1d(n, input, output, direction: :forward, flags: [:measure], precision: precision)
      plan.execute

      expect(callback_calls).to be > 0
      expect(data_values).to all(eq(1234))

      plan.destroy!
      input.free!
      output.free!
    end
  end
end
