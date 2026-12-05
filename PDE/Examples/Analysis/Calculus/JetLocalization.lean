/-
Copyright (c) 2026 PDEAtlas Team. All rights reserved.
Released under Apache 2.0 license as described in the file LICENSE.
Authors: PDEAtlas Team
-/

module

public import PDE.Analysis.Calculus.Jet.Localization

/-!
# A cutoff that keeps a prescribed second jet along a curve

Along a curve on which a map smooth on an open set has zero value and zero first derivative, the
cutoff of `exists_smooth_cutoff_localization` keeps the second derivative wherever it is nonzero:
there the cutoff equals one near the curve, and elsewhere `second_jet_smul_of_lower_jet_eq_zero`
multiplies a zero second derivative by the cutoff value. Only the image of the time support of the
prescribed second derivative must lie in the compact set.
-/

set_option linter.privateModule false

noncomputable section

open Filter Function Set
open scoped ContDiff Topology

namespace PDE.Examples.Calculus

open PDE.Analysis

variable {E F : Type*}
  [NormedAddCommGroup E] [NormedSpace ℝ E]
  [NormedAddCommGroup F] [NormedSpace ℝ F]

/-- Localization preserves the prescribed second jet along the curve; only the image of the
time support of `B` must lie in the compact set. There is no regularity, injectivity, or
isolation premise on the remaining curve. -/
example [FiniteDimensional ℝ E]
    {γ : ℝ → E} {B : ℝ → E →L[ℝ] E →L[ℝ] F} {J : Set ℝ}
    {Q : E → F} {Ω K : Set E}
    (hQ : ContDiffOn ℝ ∞ Q Ω) (hΩ : IsOpen Ω)
    (hK : IsCompact K) (hKΩ : K ⊆ Ω)
    (hγ : MapsTo γ J Ω) (hBK : γ '' tsupport B ⊆ K)
    (hjet : ∀ s ∈ J, Q (γ s) = 0 ∧ fderiv ℝ Q (γ s) = 0 ∧
      fderiv ℝ (fderiv ℝ Q) (γ s) = B s) :
    ∃ χ : E → ℝ, ContDiff ℝ ∞ χ ∧ HasCompactSupport χ ∧ tsupport χ ⊆ Ω ∧
      let P := Ω.indicator (fun x ↦ χ x • Q x)
      ContDiff ℝ ∞ P ∧ HasCompactSupport P ∧ tsupport P ⊆ Ω ∧
      ∀ s ∈ J, P (γ s) = 0 ∧ fderiv ℝ P (γ s) = 0 ∧
        fderiv ℝ (fderiv ℝ P) (γ s) = B s := by
  obtain ⟨χ, U, hχ, hχc, hχΩ, _, hU, hKU, _, _, hP, hPc, hPΩ, hPQ⟩ :=
    exists_smooth_cutoff_localization hQ hΩ hK hKΩ
  let P := Ω.indicator (fun x ↦ χ x • Q x)
  refine ⟨χ, hχ, hχc, hχΩ, hP, hPc, hPΩ, ?_⟩
  intro s hs
  obtain ⟨hzero, hfirst, hsecond⟩ := hjet s hs
  by_cases hsB : s ∈ tsupport B
  · have hmem : γ s ∈ U := hKU (hBK ⟨s, hsB, rfl⟩)
    have heq : P =ᶠ[𝓝 (γ s)] Q := by
      filter_upwards [hU.mem_nhds hmem] with x hx
      exact hPQ hx
    exact ⟨heq.self_of_nhds.trans hzero, (heq.fderiv_eq (𝕜 := ℝ)).trans hfirst,
      ((heq.fderiv (𝕜 := ℝ)).fderiv_eq (𝕜 := ℝ)).trans hsecond⟩
  · have hBzero : B s = 0 := image_eq_zero_of_notMem_tsupport hsB
    have hmem : Ω ∈ 𝓝 (γ s) := hΩ.mem_nhds (hγ hs)
    have heq : P =ᶠ[𝓝 (γ s)] (fun x ↦ χ x • Q x) := by
      filter_upwards [hmem] with x hx
      exact indicator_of_mem hx _
    obtain ⟨hRzero, hRfirst, hRsecond⟩ := second_jet_smul_of_lower_jet_eq_zero
      (hχ.contDiffAt.of_le (by simp)) ((hQ.contDiffAt hmem).of_le (by simp))
      hzero hfirst
    refine ⟨heq.self_of_nhds.trans hRzero,
      (heq.fderiv_eq (𝕜 := ℝ)).trans hRfirst, ?_⟩
    rw [((heq.fderiv (𝕜 := ℝ)).fderiv_eq (𝕜 := ℝ)), hRsecond, hsecond, hBzero,
      smul_zero]

end PDE.Examples.Calculus
