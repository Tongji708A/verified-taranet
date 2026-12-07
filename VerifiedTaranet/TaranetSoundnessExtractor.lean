import Mathlib.Data.Int.Basic

/-!
TARANET (Chen, Asoni, Perrig, Barrera, Danezis, Troncoso, IEEE EuroS&P 2018)
soundness of shaping against unshaped network-layer onion routers.

Without cell splitting, wire length is the original IP length plus a fixed
header, so an SSH keystroke and a video chunk stay distinguishable on every
hop. Fixed-size cells that are forwarded on arrival still copy an entry-link
timing watermark onto the exit link. TARANET's fixed egress clock drops that
watermark. One packet per cell also wastes most of a cell on a short ACK.
-/

namespace VerifiedTaranet.TaranetSoundnessExtractor

/-- On-wire length of an unsplit onion packet: payload plus a fixed header. -/
def wireSize (origBytes hdr : ℕ) : ℕ := origBytes + hdr

/-- Immediate forward: egress time is arrival plus a constant propagation delay. -/
def egressTime (arr propDelay : ℕ) : ℕ := arr + propDelay

/-- TARANET shaped egress: slot `k` leaves at a fixed tick, independent of arrival. -/
def egressTick (k : ℕ) : ℕ := 1000 + k * 20

/-- Usable bytes inside one fixed cell when packets are not merged. -/
def cellPayload : ℕ := 500

/-- A `40 B` TCP ACK plus a `4 B` subheader. -/
def ackBytes : ℕ := 44

/-- An unsplit network-layer onion router emits `[188, 1528]` for a `60 B`
SSH keystroke and a `1400 B` video chunk behind a `128 B` header. Those
lengths differ, so a passive observer can subtract the header on both the
entry and the exit link and match the original size sequence. -/
theorem unsplit_onion_routing_leaks_packet_size_sequence_across_hops :
    wireSize 60 128 = 188 ∧ wireSize 1400 128 = 1528 ∧
      wireSize 60 128 ≠ wireSize 1400 128 ∧
      (wireSize 60 128 - 128, wireSize 1400 128 - 128) = (60, 1400) := by
  decide

/-- Fixed-size cells that leave as soon as they arrive preserve a `+45` ms
entry watermark. With arrivals `100` and `165 = 120 + 45`, the exit gap is
`65`, while the unwatermarked gap from `120` is `20`, for every propagation
delay. -/
theorem fixed_cells_without_hop_repacing_still_propagate_active_timing_watermark
    (prop : ℕ) :
    (120 + 45) = 165 ∧
      egressTime (120 + 45) prop - egressTime 100 prop = 65 ∧
      egressTime 120 prop - egressTime 100 prop = 20 ∧
      egressTime (120 + 45) prop - egressTime 100 prop ≠
        egressTime 120 prop - egressTime 100 prop := by
  unfold egressTime
  omega

/-- A fixed `20` ms egress clock emits slot 2 exactly `20` after slot 1,
with no dependence on a `+45` ms entry delay. -/
theorem taranet_fixed_tick_repacing_erases_45ms_entry_watermark (entryDelay : ℕ) :
    let shaped := fun (k _delay : ℕ) => egressTick k
    shaped 2 entryDelay - shaped 1 entryDelay = 20 ∧
      shaped 2 (entryDelay + 45) = shaped 2 entryDelay := by
  decide

/-- Sending one `44 B` ACK per `500 B` cell leaves `456 B` unused, more than
ten times the ACK itself. -/
theorem one_packet_per_cell_without_merging_wastes_91pct_on_44b_acks :
    cellPayload - ackBytes = 456 ∧ 456 > ackBytes * 10 := by
  decide

end VerifiedTaranet.TaranetSoundnessExtractor
