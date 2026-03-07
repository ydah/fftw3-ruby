# FFTW3-Ruby

Comprehensive Ruby FFI bindings for [FFTW3](http://www.fftw.org/) (Fastest Fourier Transform in the West).

Supports double/float/long\_double/quad precision, Basic/Advanced/Guru/Guru64 interfaces, Wisdom persistence, and multithreading.

## Requirements

- Ruby 3.1+
- libfftw3 (FFTW 3.3.x)

### Installing FFTW3

**Ubuntu/Debian:**

```bash
sudo apt-get install libfftw3-dev
```

**macOS (Homebrew):**

```bash
brew install fftw
```

## Installation

Add this line to your application's Gemfile:

```ruby
gem 'fftw3-ruby'
```

And then execute:

```bash
bundle install
```

## Usage

### Basic 1D Complex DFT

```ruby
require 'fftw3'

n = 8
input  = FFTW3::AlignedMemory.new(n, type: :complex, precision: :double)
output = FFTW3::AlignedMemory.new(n, type: :complex, precision: :double)

data = (0...n).map { |i| Complex(Math.sin(2 * Math::PI * i / n), 0.0) }
input.write(data)

plan = FFTW3::Plan.dft_1d(n, input, output, direction: :forward, flags: [:estimate])
plan.execute

result = output.read
puts result.map { |c| "(%.4f, %.4f)" % [c.real, c.imaginary] }

plan.destroy!
input.free!
output.free!
```

### Real-to-Complex (R2C)

```ruby
n = 16
input  = FFTW3::AlignedMemory.new(n, type: :real)
output = FFTW3::AlignedMemory.new(n / 2 + 1, type: :complex)

input.write(n.times.map { |i| Math.sin(2 * Math::PI * i / n) })

plan = FFTW3::Plan.dft_r2c_1d(n, input, output)
plan.execute

result = output.read
```

### Multithreading

```ruby
FFTW3::Threads.init
FFTW3::Threads.plan_with_nthreads(4)

# Plans created after this use 4 threads
plan = FFTW3::Plan.dft_1d(n, input, output, direction: :forward, flags: [:measure])
plan.execute

FFTW3::Threads.cleanup
```

```ruby
marker = FFI::MemoryPointer.new(:int)
marker.write_int(7)

FFTW3::Threads.set_callback(data: marker) do |work, jobdata, elsize, njobs, data_ptr|
  njobs.times do |index|
    work.call(jobdata + (elsize * index))
  end
end

# Set this before creating plans. Reset with:
FFTW3::Threads.set_callback(nil)
```

### Wisdom

```ruby
# Save optimized plan wisdom
FFTW3::Wisdom.export_to_file('wisdom.fftw')

# Load in another session
FFTW3::Wisdom.import_from_file('wisdom.fftw')
```

```ruby
require "stringio"

io = StringIO.new
FFTW3::Wisdom.export_to_io(io)
FFTW3::Wisdom.import_from_io(StringIO.new(io.string))

# Best-effort import from system wisdom store
FFTW3::Wisdom.import_system
```

### Float Precision

```ruby
input  = FFTW3::AlignedMemory.new(n, type: :complex, precision: :float)
output = FFTW3::AlignedMemory.new(n, type: :complex, precision: :float)

plan = FFTW3::Plan.dft_1d(n, input, output, direction: :forward, precision: :float)
```

### Checking Available Precisions

```ruby
FFTW3.available_precisions  # => [:double, :float, :long_double]
FFTW3.double_available?     # => true
FFTW3.float_available?      # => true
```

### Inspecting Plans And Runtime Metadata

```ruby
plan = FFTW3::Plan.dft_1d(n, input, output, direction: :forward)

puts plan.to_s
puts FFTW3.version
puts FFTW3.compiler

FFTW3::Threads.init
FFTW3::Threads.plan_with_nthreads(4)
FFTW3::Threads.planner_nthreads # => 4 on supported builds
```

## API Reference

### FFTW3::Plan

Factory methods for creating plans:

| Method | Description |
|--------|-------------|
| `Plan.dft_1d` / `dft_2d` / `dft_3d` / `dft` | Complex DFT |
| `Plan.dft_r2c_1d` / `dft_r2c_2d` / `dft_r2c_3d` / `dft_r2c` | Real-to-Complex |
| `Plan.dft_c2r_1d` / `dft_c2r_2d` / `dft_c2r_3d` / `dft_c2r` | Complex-to-Real |
| `Plan.r2r_1d` / `r2r_2d` / `r2r_3d` / `r2r` | Real-to-Real |
| `Plan.many_dft` / `many_dft_r2c` / `many_dft_c2r` / `many_r2r` | Advanced (batched) |
| `Plan.guru_dft` / `guru_split_dft` / ... | Guru interface |
| `Plan.guru64_dft` / `guru64_split_dft` / ... | Guru64 interface |

Instance methods:

| Method | Description |
|--------|-------------|
| `#execute` | Execute the plan |
| `#execute_dft(in, out)` | New-array execute |
| `#flops` | Returns `{add:, mul:, fma:}` |
| `#cost` / `#estimate_cost` | Plan cost |
| `#destroy!` | Manually destroy the plan |

### FFTW3::Threads

| Method | Description |
|--------|-------------|
| `Threads.init` / `cleanup` | Initialize and release FFTW thread state |
| `Threads.plan_with_nthreads(n)` | Set planner/execution thread count |
| `Threads.planner_nthreads` | Read current planner thread count when supported |
| `Threads.make_planner_thread_safe` | Enable FFTW's optional planner lock when supported |
| `Threads.set_callback { |work, jobdata, elsize, njobs, data| ... }` | Replace FFTW's threading backend at runtime |
| `Threads.set_callback_supported?` | Check whether the linked FFTW exposes `threads_set_callback` |

### Constants

**Planner flags:** `FFTW3::ESTIMATE`, `FFTW3::MEASURE`, `FFTW3::PATIENT`, `FFTW3::EXHAUSTIVE`, `FFTW3::PRESERVE_INPUT`, `FFTW3::DESTROY_INPUT`, `FFTW3::WISDOM_ONLY`
Additional planner flags from `fftw3.h` are also exposed, such as `FFTW3::ESTIMATE_PATIENT`, `FFTW3::ALLOW_PRUNING`, and `FFTW3::NO_SIMD`.

**Direction:** `FFTW3::FORWARD` (-1), `FFTW3::BACKWARD` (+1), or `:forward` / `:backward` symbols

**R2R kinds:** `FFTW3::R2HC`, `FFTW3::HC2R`, `FFTW3::DHT`, `FFTW3::REDFT00`..`FFTW3::REDFT11`, `FFTW3::RODFT00`..`FFTW3::RODFT11`

## Development

```bash
bundle install
bundle exec rake spec
```

## License

The gem is available as open source under the terms of the [MIT License](https://opensource.org/licenses/MIT).

Note: FFTW3 itself is licensed under GPLv2+. Using this gem requires an installed FFTW3 library.
