# `ffi_read_*` / `ffi_write_*` access exactly the width their suffix names.
# Every variant but u32/i32 used to compile to a 32-bit access, so a declared
# 1- or 2-byte field read its neighbours' bytes back folded into the result
# (#3). The suffix now resolves through the shared FFI spec table, which also
# makes an unknown suffix a compile-time error rather than a silent 32-bit load.
#
# Byte-order note: the compiler targets little-endian LP64 only
# (arm64-darwin / x86_64-linux), so the byte-level expectations here are LE.
#
# (This uses the spinel-native FFI DSL, so there is no ruby oracle; the
# .expected is authored against the deterministic buffer semantics.)
module Split
  ffi_buffer :b, 8

  ffi_write_u32 :set, 0
  ffi_read_u32  :whole, 0
  ffi_read_u8   :b0, 0
  ffi_read_u8   :b1, 1
  ffi_read_u8   :b2, 2
  ffi_read_u8   :b3, 3
end

# One 4-byte store read back a byte at a time: each reader sees its own byte,
# not the four starting there. b1/b2 are the telling ones -- they used to come
# back as 262914 (0x040302) and 1027 (0x0403).
Split.set(Split.b, 0x04030201)
puts Split.whole(Split.b)
puts Split.b0(Split.b)
puts Split.b1(Split.b)
puts Split.b2(Split.b)
puts Split.b3(Split.b)

# Every width round-trips through its matching writer. Slots are 8 bytes apart
# so no two accessors can overlap even at the widest.
module W
  ffi_buffer :b, 64

  ffi_write_u8  :su8,  0
  ffi_read_u8   :gu8,  0
  ffi_write_i8  :si8,  8
  ffi_read_i8   :gi8,  8
  ffi_write_u16 :su16, 16
  ffi_read_u16  :gu16, 16
  ffi_write_i16 :si16, 24
  ffi_read_i16  :gi16, 24
  ffi_write_u32 :su32, 32
  ffi_read_u32  :gu32, 32
  ffi_write_i32 :si32, 40
  ffi_read_i32  :gi32, 40
  ffi_write_u64 :su64, 48
  ffi_read_u64  :gu64, 48
  ffi_write_i64 :si64, 56
  ffi_read_i64  :gi64, 56
end

W.su8(W.b, 255)
puts W.gu8(W.b)
W.si8(W.b, -128)
puts W.gi8(W.b)
W.su16(W.b, 65535)
puts W.gu16(W.b)
W.si16(W.b, -32768)
puts W.gi16(W.b)
W.su32(W.b, 4294967295)
puts W.gu32(W.b)
W.si32(W.b, -2147483648)
puts W.gi32(W.b)
W.su64(W.b, 72623859790382856)
puts W.gu64(W.b)
W.si64(W.b, -1234567890123456789)
puts W.gi64(W.b)

# A signed value stored through an unsigned writer keeps only the low byte and
# reads back zero-extended -- proof the store is 1 byte wide, not 4.
W.su8(W.b, -1)
puts W.gu8(W.b)

# The narrow slots are still independent after all of the above: writing one
# must not have disturbed its neighbour.
puts W.gi8(W.b)
puts W.gu16(W.b)

# An overflow-promoted integer reaches a writer as sp_Bigint*. It has to be
# narrowed to the integer it stands for; casting the pointer to the target
# width stores the pointer's own bits (and warns, which is fatal under the
# suite's -Werror build of the generated C).
module B
  ffi_buffer :b, 16
  ffi_write_u64 :s64, 0
  ffi_read_u64  :g64, 0
  ffi_write_u32 :s32, 8
  ffi_read_u32  :g32, 8
end

# out of a local, and straight from the literal
big = 18446744073709551615
B.s64(B.b, big)
puts B.g64(B.b)
B.s64(B.b, 18446744073709551615)
puts B.g64(B.b)

# and computed rather than written: 2**40 + 7 keeps only its low 32 bits
n = 1
40.times { n = n * 2 }
B.s32(B.b, n + 7)
puts B.g32(B.b)

# ptr keeps working alongside the widths.
module P
  ffi_buffer   :b, 16
  ffi_write_ptr :set, 0
  ffi_read_ptr  :get, 0
end
P.set(P.b, P.b)
puts(P.get(P.b) != nil)
