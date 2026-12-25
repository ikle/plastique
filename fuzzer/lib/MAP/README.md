# Mapping Helper Modules

## MAP::Fuzzer — Generic Map Fuzzer

Public interface:

    make_bit_map ($o) → $map

* `make_bit_map` — Calculate mapping for `count` bits from input table
  (`cols`, `rows`) to output table of same size.

  The function takes a single argument: a configuration object with the
  following fields:

  * `cols` and `rows` — table size;
  * `count` and `order` — number of source bits and minimal number of bits to
    store `count`.
  * `cb` — is a callback function that computes a bit table of a specified
    size, based on a configuration object (first argument) and two sets of
    natural numbers smaller than `count`. These numbers serve as indices for
    the bit vector being examined. The first set consists of indices
    corresponding to the active bits of the input vector, while the second
    set corresponds to the inactive bits.

  * `name` — is the prefix for the name of the signal under analysis; it may
    be preceded by a “!” character to indicate that the input vector is
    inverted.

  This function computes a series of mapping instances for a positive
  (non-inverting) mapping, as well as a series of mapping instances for a
  negative (inverting) mapping. Based on this data, it then attempts to
  determine the positions and the phase (direct or inverted) of the signal
  vector being analyzed.

