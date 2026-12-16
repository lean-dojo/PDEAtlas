# What a PDEAtlas theorem trusts

The default build (`lake build`) checks every theorem of PDEAtlas in Lean's kernel. After a build,

```bash
lake env lean --run scripts/Audit.lean
```

reads the compiled library, the examples included, follows every declaration down to the axioms it
rests on, and fails if one of them is not `propext`, `Classical.choice` or `Quot.sound`. Along the
way it prints how many modules and declarations it read and which axioms it found. It only sees
declarations that have a name. An `example` leaves none behind, but the build checks it in the
kernel just as it checks a theorem, and a `sorry` in it is a build error.

## Always

- The kernel of Lean 4.37.0 and the three standard axioms.
- Mathlib, SymLean, FloatLib and the eight packages that come with them (Batteries, Aesop, Qq,
  ProofWidgets, ImportGraph, LeanSearchClient, Plausible, Cli), at the revisions pinned in
  `lake-manifest.json`. Our statements use their definitions (`fderiv`, the Bochner and the
  interval integral, `MeasureTheory.eLpNorm`, `Real.rpow`, and so on), so they mean what those
  definitions mean. What a SymLean proof trusts is in SymLean's own
  [`TRUST.md`](https://github.com/lean-dojo/SymLean/blob/main/TRUST.md).
- The definitions of PDEAtlas that a statement names. A theorem about a weak solution, about
  `W^{k,p}(Ω)` or about `∂[i] u` means what these definitions say, so they have to be read along
  with it. The module docs say where a statement differs from its source. In particular, `fderiv`
  is zero where a function is not differentiable, so an equation written with derivatives is the
  classical equation only together with the regularity hypotheses of the statement.
- The tactics `cas` and `cega` and the command `#cas` build proof terms, and the kernel checks
  them. What they print (a formula, a report, a certificate summary) is output and proves nothing
  by itself: what counts is the theorem that was checked.
  `python3 Blueprint/Tools/build-cas-ledger.py` lists their call sites in
  `Blueprint/Generated/CasLedgerData.lean`.

## Only in the fast profile

- `lake build -R -Kcertificates=fast` lets `cega [fast]` check finite certificates with compiled
  code. This trusts Lean's compiler and runtime, and the theorem then shows an extra axiom. There
  are four such call sites in the library, in
  `PDE/Elliptic/PotentialTheory/FundamentalSolution/PlanarKernelBounds.lean` and
  `PlanarAxisKernelBounds.lean`. The profile is off by default and builds into `.lake/build-fast`,
  and the default build checks the same certificates in the kernel.

## Compiled code that cannot reach a theorem

- Seven opaque constants from `partial def`s: six in the planner of `#cas [pdesolve]`
  (`PDE/Symbolic/Command/CAS/PDESolve.lean`) and one in the report on spherical Bessel zeros
  (`PDE/Symbolic/Command/CAS/SphericalBessel.lean`). The kernel never unfolds them, so no proof
  depends on their code. A wrong result makes a command fail or print a different report.
- Nine constructor indices `T.ctorIdx`, each implemented by the unsafe definition
  `T.ctorIdx._impl` that Lean generates for an inductive type with several constructors. Only
  compiled code uses the implementation; the kernel uses the logical definition.
- No `@[csimp]` lemma, no `@[extern]`, no `native_decide`, and no `implemented_by` attribute
  written in the sources.
- The audit script counts the opaque constants, the unsafe constants, the `implemented_by`
  attributes and the `csimp` lemmas, and fails when one of the four counts changes. It doesn't
  look for `@[extern]`, and it can't tell when one constant is replaced by another of the same
  kind.
- Elaborators, delaborators and notation (`∂[i]`, `∇·`, `W^{k,p}(Ω)`, the PDE routes of `cas`).
  They produce terms or print them, and the kernel checks the terms.

## What no build checks

- That a statement is the theorem of the source it cites. The module docs name the result of
  Evans or of a paper that a theorem formalizes and say where it differs, but that part is prose.
- The Blueprint: its exposition, its figures and its maps. The library build doesn't check that
  the published statement cards match the library declarations (see the
  [build notes](Blueprint/README.md#published-site)).
- `NOTICE`, the account of where the 42 modules of general lemmas come from.
- `formalization.yaml`, the release metadata.

## Options that the library sets

Inside `PDE/`, no file raises a resource limit (`maxHeartbeats`, `maxRecDepth`,
`synthInstance.maxHeartbeats`), and only the following linters are turned off. The 42 modules of
`NOTICE` turn off `linter.style.header`, which asks for the license line of our header: they
aren't under the license of the library, and their headers name the authors instead. In
`PDE/Examples`, files of `#cas` reports turn off `linter.hashCommand`, files that hold only
examples turn off `linter.privateModule`, and a printed report wider than 100 characters turns
off `linter.style.longLine` for one command. `set_option quotPrecheck false in` appears only in
front of local notations, and two declarations carry `@[nolint unusedArguments]`.
`bash scripts/counts.sh` counts the modules that turn the header linter off.

## The other checks

The same run of `scripts/Audit.lean` checks that no two theorems of the library have the same
statement as kernel terms, and that none restates a theorem of a module of Lean, Mathlib, SymLean
or FloatLib that the library imports. It checks every theorem that has a name of its own: those
written in the sources, private ones included, and those that Lean derives under a name, for
example from the fields of structures and from instances that are propositions. The auxiliary
theorems that Lean generates under an internal name (`_proof_1`, `congr_simp` and the like) and
the equation lemmas `eq_def` are left out. This check doesn't see two statements that agree only after a definition is unfolded or
after hypotheses are reordered.

Every library module starts with a doc about its contents. For results taken from a source, the
docs explain differences from it. Many modules include a References section.
Every public theorem, definition, instance, type and structure field written in the library's
sources has a docstring. Review keeps this. No script checks it, and Lean's `missingDocs` linter,
on in 322 modules, does not cover theorems or instances. `bash scripts/counts.sh` takes its counts
from the sources (lines, theorems, modules, References sections, the modules of `NOTICE`, the
modules that turn on `missingDocs`) and fails when a module has no doc.
