/-
Copyright (c) 2026 PDEAtlas Team. All rights reserved.
Released under Apache 2.0 license as described in the file LICENSE.
Authors: PDEAtlas Team
-/

module

public import PDE.FDeriv.PartialDeriv.Power

/-!
# The square rule from the power rule

`PDE.partialDeriv_sq`, the coordinate derivative of a square, is the power rule
`DifferentiableAt.partialDeriv_fun_pow` at the exponent `2`. The example derives its statement.
-/

set_option linter.privateModule false

namespace PDE.Examples.PartialDerivPower

open PDE

variable {d : ℕ} {f : ℝ^d → ℝ} {y : ℝ^d}

/-- The statement of `PDE.partialDeriv_sq` is the power rule at the exponent `2`. -/
example (hf : DifferentiableAt ℝ f y) (k : Fin d) :
    (∂[k] (fun y ↦ f y ^ 2)) y = 2 * f y * (∂[k] f) y := by
  simpa using hf.partialDeriv_fun_pow 2 k

end PDE.Examples.PartialDerivPower
