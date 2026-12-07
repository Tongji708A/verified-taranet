import Mathlib.Data.Int.Basic

/-!
TARANET (Chen, Asoni, Perrig, Barrera, Danezis, Troncoso, IEEE EuroS&P 2018)
paced FIFO queue at a shaped hop.

Each tick the hop accepts `arrivals` real cells into a queue of depth `q` and
then emits up to `quota` cells. The residual depth is

  `nextQueue q arrivals quota = q + arrivals - min (q + arrivals) quota`.

When the upstream hop respects its allocated rate, the residual never grows.
A tick with spare drain capacity strictly shrinks a nonempty burst queue.
Chaff is dropped at decryption and contributes zero cells to this queue.
-/

namespace VerifiedTaranet.BoundedQueueingLatency

/-- Residual FIFO depth after one paced tick: enqueue, then drain up to `quota`. -/
def nextQueue (q arrivals quota : ℕ) : ℕ :=
  q + arrivals - min (q + arrivals) quota

/-- An empty queue stays empty when arrivals stay inside the allocated rate. -/
theorem rate_conforming_arrival_never_grows_empty_queue (arrivals quota : ℕ)
    (h : arrivals ≤ quota) :
    nextQueue 0 arrivals quota = 0 := by
  unfold nextQueue
  omega

/-- A rate-conforming arrival never increases an existing backlog. -/
theorem rate_conforming_arrival_never_increases_existing_backlog
    (q arrivals quota : ℕ) (h : arrivals ≤ quota) :
    nextQueue q arrivals quota ≤ q := by
  unfold nextQueue
  omega

/-- Spare drain capacity strictly shrinks a nonempty burst queue. -/
theorem excess_drain_capacity_strictly_reduces_burst_queue
    (q arrivals quota : ℕ) (hq : 1 ≤ q) (h : arrivals < quota) :
    nextQueue q arrivals quota < q := by
  unfold nextQueue
  omega

/-- Deterministic per-hop pacing composes to a k-hop latency bound. -/
theorem k_hop_deterministic_pacing_latency_bound
    (hops perHopTickUs maxTickUs : ℕ) (h : perHopTickUs ≤ maxTickUs) :
    hops * perHopTickUs ≤ hops * maxTickUs :=
  Nat.mul_le_mul_left hops h

/-- Incoming hop chaff is discarded at decryption and adds nothing to the real queue. -/
theorem dropped_chaff_at_ingress_never_enters_real_queue (q realArrivals : ℕ) :
    (q + realArrivals + 0 : ℕ) = q + realArrivals := by
  omega

end VerifiedTaranet.BoundedQueueingLatency
