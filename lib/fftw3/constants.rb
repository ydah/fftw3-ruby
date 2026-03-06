# frozen_string_literal: true

module FFTW3
  # Planner flags
  MEASURE         = 0
  DESTROY_INPUT   = 1 << 0
  UNALIGNED       = 1 << 1
  CONSERVE_MEMORY = 1 << 2
  EXHAUSTIVE      = 1 << 3
  PRESERVE_INPUT  = 1 << 4
  PATIENT         = 1 << 5
  ESTIMATE        = 1 << 6
  WISDOM_ONLY     = 1 << 21

  # Direction
  FORWARD  = -1
  BACKWARD = 1

  # R2R kinds
  R2HC    = 0
  HC2R    = 1
  DHT     = 2
  REDFT00 = 3
  REDFT01 = 4
  REDFT10 = 5
  REDFT11 = 6
  RODFT00 = 7
  RODFT01 = 8
  RODFT10 = 9
  RODFT11 = 10
end
