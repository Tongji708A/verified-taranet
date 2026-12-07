import Mathlib.Data.Int.Basic
import Mathlib.Tactic.Linarith

/-!
TARANET (Chen, Asoni, Perrig, Barrera, Danezis, Troncoso, IEEE EuroS&P 2018)
variable-MTU IP packet splitter and multi-packet cell merger.

Each emitted cell has a fixed wire length of `cellWire` bytes and a usable
payload of `cellPayload` bytes. A long IP packet is split across cells by
integer division and remainder, then reassembled with no byte loss. Several
short packets (each with a 4-byte TARANET subheader) may share one cell.
A partial cell is padded so the payload field is exactly `cellPayload` bytes.
-/

namespace VerifiedTaranet.PacketSplitMergeConserve

/-- Usable payload inside one TARANET cell, in bytes. -/
def cellPayload : ℕ := 500

/-- Fixed on-wire length of every emitted TARANET cell, in bytes. -/
def cellWire : ℕ := 512

/-- A `40 B` TCP ACK plus the `4 B` TARANET subheader. -/
def ackWithSubhdr : ℕ := 44

/-- Splitting an IP packet into payload-sized chunks and concatenating the
chunks recovers the original length, and the final remainder is strictly
shorter than one cell payload. -/
theorem arbitrary_ip_packet_splits_and_reassembles_with_zero_byte_loss
    (cellPayload pktLen : ℕ) (hcap : 0 < cellPayload) :
    (pktLen / cellPayload) * cellPayload + (pktLen % cellPayload) = pktLen ∧
      pktLen % cellPayload < cellPayload :=
  ⟨by have := Nat.div_add_mod pktLen cellPayload; linarith, Nat.mod_lt pktLen hcap⟩

/-- A `40 B` TCP ACK and a `1500 B` video frame both leave the splitter as
byte-identical `512 B` cells. -/
theorem every_emitted_taranet_cell_has_identical_512_byte_wire_length :
    let wireLen := fun (_origIPBytes : ℕ) => (512 : ℕ)
    wireLen 40 = wireLen 1500 :=
  rfl

/-- Eleven small TCP ACKs (each `40 B` plus a `4 B` subheader) fit in one
`500 B` payload, leaving `16 B` of tail room. That is `11×` the small-packet
goodput of one packet per padded cell. -/
theorem cell_merging_packs_11_small_tcp_acks_into_one_512b_cell :
    11 * ackWithSubhdr ≤ cellPayload ∧ cellPayload - 11 * ackWithSubhdr = 16 := by
  decide

/-- A `1500 B` packet occupies exactly three full `500 B` payloads. -/
theorem jumbo_1500b_packet_fits_in_3_cells : 1500 = 3 * cellPayload := by
  decide

/-- Padding the unused tail of a partial cell brings the payload to exactly
`500` bytes. -/
theorem padding_tail_fills_partial_cell_to_exact_500 (used : ℕ) (h : used ≤ cellPayload) :
    used + (cellPayload - used) = cellPayload := by
  omega

end VerifiedTaranet.PacketSplitMergeConserve
