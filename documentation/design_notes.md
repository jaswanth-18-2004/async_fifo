# Asynchronous FIFO (SystemVerilog)

## Design Notes

Why Gray code: only one bit changes per step, so a pointer sampled by the other clock is either the old or the new value.

Why an extra pointer bit: it separates full from empty when the addresses match.

Flags are pessimistic: synchronizer delay can keep full or empty set a little longer, which is safe.
