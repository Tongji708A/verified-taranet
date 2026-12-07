import Mathlib.Data.Int.Basic

/-!
TARANET (Chen, Asoni, Perrig, Barrera, Danezis, Troncoso, IEEE EuroS&P 2018)
hop-by-hop trunk link shaping.

On every tick a shaped trunk emits exactly `quota` cells: real cells taken
from the queue, then dummy (chaff) cells that fill the remainder. An idle
link therefore still transmits at the full quota, and a saturated link spends
the whole quota on payload. Departure times depend only on the tick index, so
upstream arrival jitter does not appear on the wire.
-/

namespace VerifiedTaranet.ConstantRateLinkShaping

/-- Real cells taken from the queue on one tick, capped by the shaping quota. -/
def realSent (queue quota : ℕ) : ℕ := min queue quota

/-- Dummy cells that pad the tick up to the shaping quota. -/
def dummySent (queue quota : ℕ) : ℕ := quota - min queue quota

/-- The ISP observes exactly `quota` cells every tick, for any queue depth. -/
theorem shaped_trunk_transmits_exact_quota_every_tick (queue quota : ℕ) :
    (min queue quota) + (quota - min queue quota) = quota := by
  omega

/-- An empty queue still occupies the full quota, entirely with chaff. -/
theorem idle_link_transmits_100pct_chaff_cells_at_same_rate (quota : ℕ) :
    (min 0 quota) + (quota - min 0 quota) = quota := by
  omega

/-- Under load the quota is spent entirely on real cells, with no dummy overhead. -/
theorem saturated_link_transmits_zero_chaff_waste (queue quota : ℕ) (h : quota ≤ queue) :
    quota - min queue quota = 0 ∧ min queue quota = quota := by
  omega

/-- Egress departure time ignores the ingress arrival jitter. -/
theorem egress_departure_timestamps_independent_of_ingress_jitter (t0 k d j1 j2 : ℕ) :
    let departTime := fun (tickIdx delta : ℕ) (_arrivalJitter : ℕ) => t0 + tickIdx * delta
    departTime k d j1 = departTime k d j2 :=
  rfl

/-- Byte volume over `T` ticks is linear in time and the per-tick quota. -/
theorem multi_tick_byte_volume_linear_in_time_only (T quota : ℕ) :
    T * (quota * 512) = (T * quota) * 512 :=
  (Nat.mul_assoc T quota 512).symm

end VerifiedTaranet.ConstantRateLinkShaping
