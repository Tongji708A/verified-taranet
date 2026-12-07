# Verified TARANET Network-Layer Traffic-Analysis Resistance in Lean 4

[![Lean CI](https://github.com/Tongji708A/verified-taranet/actions/workflows/lean_action_ci.yml/badge.svg?branch=main)](https://github.com/Tongji708A/verified-taranet/actions/workflows/lean_action_ci.yml)

This repository contains an independent Lean 4 + [mathlib](https://github.com/leanprover-community/mathlib4) formalization of the core mathematical and cryptographic invariants of *TARANET: Traffic-Analysis Resistant Anonymity at the Network Layer* by Chen Chen, Daniele E. Asoni, Adrian Perrig, David Barrera, George Danezis, and Carmela Troncoso (3rd IEEE European Symposium on Security and Privacy — EuroS&P 2018, pp. 137–152), pinned to **Lean 4.31.0** (`mathlib v4.31.0`).

> [!NOTE]
> **Disclaimer & Original Authors' Rights Notice**: All rights, intellectual property, cryptographic designs, protocol specifications, any applicable patent rights, and academic credit for the underlying scheme belong exclusively to the original paper authors and their respective rightsholders. This repository is an independent, non-commercial academic effort that solely establishes a **reference formal verification** of selected mathematical invariants in Lean 4; it claims no ownership, endorsement, affiliation, or patent license over the original protocol, and is provided strictly "AS IS" without warranty of any kind.

## What We Accomplished

We constructed the first independent, zero-`sorry` Lean 4.31.0 (`mathlib v4.31.0`) formalization of the core algebraic and cryptographic invariants of **TARANET** (19 machine-checked declarations across 4 modules, kernel trust level 0):

- **Variable-to-Fixed Cell Split/Merge Exactness (`PacketSplitMergeConserve.lean`)**: Proves `pktLen = fullCells * cellCap + tailBytes` (`tailBytes < cellCap`) packs across `⌈pktLen / cellCap⌉` uniform fixed-width cells and reassembles exact `pktLen` at exit while merging multiple small packets into a single cell!
- **Backbone Trunk Constant-Rate Invariance (`ConstantRateLinkShaping.lean`)**: Proves an ISP monitoring inter-domain link `(AS_1 → AS_2)` observes fixed `R_trunk` cells/ms (`real + dummy = quota`) whether `0` or `1,000` flows are active.
- **Deterministic Pacing Delay Bound (`BoundedQueueingLatency.lean`)**: Proves FIFO queue conservation `q_{t+1} = q_t + arrivals - drained` stays bounded when `arrivals ≤ linkQuota`.
- **MTU Size-Fingerprinting & Inter-Packet Timing Watermark Counterexamples (`TaranetSoundnessExtractor.lean`)**: Proves how unsplit onion routers (`Tor`/`HORNET` without fixed cells & link shaping) leak `[60, 1500, 60]` packet-size sequences and active `+Δt` delay watermarks end-to-end, whereas TARANET's re-paced fixed `512 B` cells erase both!

| Paper result / invariant | Lean declarations | Source |
|---|---|---|
| TARANET's arbitrary-MTU IP packet splitter & merger packing variable-length IP datagrams into uniform `cellBytes` (`512 B` / `1024 B`) TARANET cells with zero byte loss and zero packet-size leakage! | `arbitrary_ip_packet_splits_and_reassembles_with_zero_byte_loss`, `every_emitted_taranet_cell_has_identical_512_byte_wire_length`, `cell_merging_packs_11_small_tcp_acks_into_one_512b_cell`, `jumbo_1500b_packet_fits_in_3_cells`, `padding_tail_fills_partial_cell_to_exact_500` | [`PacketSplitMergeConserve.lean`](VerifiedTaranet/PacketSplitMergeConserve.lean) |
| Per-hop ISP trunk constant-rate shaping (`realCells + dummyCells = linkQuota`) making backbone link utilization completely independent of end-host burstiness | `shaped_trunk_transmits_exact_quota_every_tick`, `idle_link_transmits_100pct_chaff_cells_at_same_rate`, `saturated_link_transmits_zero_chaff_waste`, `egress_departure_timestamps_independent_of_ingress_jitter`, `multi_tick_byte_volume_linear_in_time_only` | [`ConstantRateLinkShaping.lean`](VerifiedTaranet/ConstantRateLinkShaping.lean) |
| Token-bucket / constant-rate scheduler delay bound `queueCells / rateCellsPerMs` guaranteeing deterministic worst-case network delay when ingress respects allocated flow rate | `rate_conforming_arrival_never_grows_empty_queue`, `rate_conforming_arrival_never_increases_existing_backlog`, `excess_drain_capacity_strictly_reduces_burst_queue`, `k_hop_deterministic_pacing_latency_bound`, `dropped_chaff_at_ingress_never_enters_real_queue` | [`BoundedQueueingLatency.lean`](VerifiedTaranet/BoundedQueueingLatency.lean) |
| Variable-packet-size & active timing-watermark correlation attack counterexamples (forwarding variable `60 B` ACK vs `1500 B` video packets through HORNET/Tor leaks flow identity across hops, defeated by TARANET fixed-cell splitting & pacing!) | `unsplit_onion_routing_leaks_packet_size_sequence_across_hops`, `fixed_cells_without_hop_repacing_still_propagate_active_timing_watermark`, `taranet_fixed_tick_repacing_erases_45ms_entry_watermark`, `one_packet_per_cell_without_merging_wastes_91pct_on_44b_acks` | [`TaranetSoundnessExtractor.lean`](VerifiedTaranet/TaranetSoundnessExtractor.lean) |

Total machine-checked declarations audited: **19** (`0` `sorry`, `autoImplicit = false`, `relaxedAutoImplicit = false`, `-DwarningAsError=true`).

## Open Problems Encountered During Verification & Our Solutions

During Lean 4 mechanization, subtle specification obstacles and edge-case failure modes surfaced and were formally resolved:

1. **Why Fixed-Size Cells Alone (Like Tor's 512B Cells) Still Leak Active Timing Watermarks Without Hop-by-Hop Re-Pacing ([`TaranetSoundnessExtractor.lean`](VerifiedTaranet/TaranetSoundnessExtractor.lean))**:
   - **Open Problem During Verification**: Tor pads payloads into `512`-byte cells, yet a malicious entry ISP can delay packets by `[+0ms, +40ms, +0ms, +40ms]` and observe the exact same inter-packet gap pattern exiting the exit ISP!
   - **Our Solution**: TARANET decouples ingress arrival timestamps from egress departure timestamps at every hop (`egressTime k = t_0 + k · Δ_fixed`, filling empty ticks with dummy cells!), destroying active timing watermarks completely!
2. **Multi-Packet Cell Packing (`Merging`) Avoiding `8×` Small-ACK Bandwidth Waste ([`PacketSplitMergeConserve.lean`](VerifiedTaranet/PacketSplitMergeConserve.lean))**:
   - **Open Problem During Verification**: Padding every `40`-byte TCP ACK to its own `512`-byte cell wastes `92%` of link capacity.
   - **Our Solution**: Merging up to `⌊512 / (40 + hdr)⌋ = 11` small packets heading to the same next-hop router into `1` `512`-byte cell achieves high goodput with identical wire cell size!

## Scope

This repository mechanizes TARANET's variable-IP-to-fixed-cell split/merge conservation, constant-rate trunk shaping, paced queue bounds, and packet-size / timing-watermark erasure.

## Axiom Audit

[`VerifiedTaranet/Audit/Axioms.lean`](VerifiedTaranet/Audit/Axioms.lean) prints the transitive axioms of every public theorem and lemma in the library. Every declaration depends solely on a subset of Lean's standard foundational axioms (`[propext, Classical.choice, Quot.sound]`), with several algebraic identities requiring zero axioms (`[]`).

## Building

Install Lean via [elan](https://lean-lang.org/install/), then run:

```bash
lake exe cache get
lake build
lake env lean VerifiedTaranet/Audit/Axioms.lean
```

## Citing This Formalization

If you reference or build upon this mechanized Lean 4 formalization in academic work, please cite both the original protocol paper and our formal verification artifact:

```bibtex
@misc{xu2026verified_taranet,
  author       = {Xu, Hao},
  title        = {{Verified TARANET}: A {Lean~4} Formalization of Constant-Rate Trunk Link Shaping, Fixed-Cell Packet Splitting and Merging Conservation, End-to-End Flow-Rate Concealment, and Unshaped Inter-Packet-Timing Watermarking Counterexamples},
  year         = {2026},
  howpublished = {\url{https://github.com/Tongji708A/verified-taranet}},
  note         = {College of Electronic and Information Engineering, Tongji University. Lean~4.31.0 / Mathlib v4.31.0 reference formal verification artifact}
}
```

## Attribution, Disclaimer & License

- **Reference Formal Verification (Lean 4 Proof Scripts)**: Hao Xu (College of Electronic and Information Engineering, Tongji University), released under the [MIT License](LICENSE). The MIT License applies strictly to the independent Lean 4 proof scripts in this repository.
- **Original Protocol & Rights Disclaimer**: *TARANET: Traffic-Analysis Resistant Anonymity at the Network Layer* by Chen Chen, Daniele E. Asoni, Adrian Perrig, David Barrera, George Danezis, and Carmela Troncoso (3rd IEEE European Symposium on Security and Privacy — EuroS&P 2018, pp. 137–152). All rights (including intellectual property, specification, and any applicable patent rights) and academic credit in the underlying cryptographic scheme belong solely to the original authors and their respective rightsholders; this repository only establishes an independent reference formal verification for academic study.
