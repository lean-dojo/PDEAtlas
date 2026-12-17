# Contributing to PDEAtlas

I'm always happy to hear from people who want to contribute to PDEAtlas :) New PDE theory, proofs,
generalizations of the results that are already here and clearer documentation are all welcome,
and so are PDE routes for the computer algebra system and general lemmas taken upstream to
Mathlib. Issues help a lot too, and you don't need to write Lean for them. A correction of our
reading of Evans or of a paper is as welcome as a correction of the Lean code. If you're unsure
where an idea fits, open an issue before putting a lot of work into it.

## What PDEAtlas is for

I wanted to open Evans and be able to use the theorems from a graduate PDE course in a Lean proof,
with all their hypotheses in view. So PDEAtlas follows Evans's *Partial Differential Equations*,
and we try to be more general than the book wherever the argument allows. For instance, smooth
functions are dense in $W^{k,p}(U)$, $1 \le p < \infty$, on every open set $U$, where Evans proves
it for bounded $U$.

PDEAtlas is also the general theory under [BlowupZoo](https://github.com/lean-dojo/BlowupZoo),
where we formalize finite-time blowup and nonuniqueness for fluid equations. The nonuniqueness
theorem for Navier–Stokes is a nice example of how the two fit together. PDEAtlas proves that
every unstable profile gives a family of suitable Leray–Hopf solutions with one initial datum and
pairwise different velocities at time one (`NavierStokes.Nonuniqueness.of_unstableProfile`).
BlowupZoo checks the certificates for the numerical profile and the unstable eigenpair of Hou,
Wang and Yang, and with them proves their nonuniqueness theorem.

When a proof there needs a general lemma that no library has, the lemma comes here, so that the
next proof can use it too. That only works if the general parts stay general: nothing in them
depends on one application, and their hypotheses are as weak as the arguments allow. We'd like
them to be good enough to go upstream to Mathlib or Tau Ceti, and we coordinate work on general
PDE lemmas with the
[Tau Ceti PDE roadmap](https://github.com/TauCetiProject/TauCetiRoadmap/blob/main/TauCetiRoadmap/PDE/README.md).

Computing matters to us too. [SymLean](https://github.com/lean-dojo/SymLean) has the tactics
`cas` and `cega`, which do exact calculations and certified numerical bounds inside a proof, and
PDEAtlas extends them to PDE operators. That way a long calculation can enter an argument through
an ordinary theorem.

And we care about research and exposition that help mathematicians, not only people who write
Lean. Our [Blueprint](https://lean-dojo.github.io/PDEAtlas/) puts proof ideas and worked examples
next to selected Lean statements.

## Getting started

Use the toolchain and dependency revisions committed in the repository, and avoid `lake update`
unless the contribution is a dependency update.

```bash
git clone https://github.com/lean-dojo/PDEAtlas.git
cd PDEAtlas
lake exe cache get
lake build
```

If you change a SymLean API that PDEAtlas uses, update PDEAtlas's dependency and its call sites
together.

Search PDEAtlas, the pinned Mathlib, SymLean and FloatLib before adding a declaration:

```bash
rg "name_or_concept" PDE -g '*.lean'
rg "name_or_concept" .lake/packages/mathlib/Mathlib -g '*.lean' --no-ignore
rg "name_or_concept" .lake/packages/SymLean .lake/packages/floatlib -g '*.lean' --no-ignore
```

## How the library is laid out

The mathematics is under `PDE/`, and `PDE.lean` imports all of it apart from the examples.

| Folders | Contents |
| --- | --- |
| `PDE/Common`, `PDE/CoordinateSystems`, `PDE/FDeriv`, `PDE/Notation`, `PDE/Problem` | Euclidean and spacetime conventions, coordinate formulas, Fréchet-derivative operators, the shared notation `∂[i]` and `∇·`, typed residual problems and well-posedness |
| `PDE/Analysis` | Analysis that doesn't depend on an equation, including spline approximation, oscillatory and asymptotic integrals, `Lᵖ` and weak compactness, Fredholm and spectral theory, the abstract evolution theory (Gelfand triples, Galerkin approximation, Lions–Magenes spaces, Aubin–Lions compactness, energy identities, Grönwall inequalities) and the modules of general lemmas that [NOTICE](NOTICE) lists |
| `PDE/LinearAlgebra`, `PDE/Combinatorics` | Finite-dimensional linear algebra and symmetric powers |
| `PDE/Analytic`, `PDE/Cauchy` | The Cauchy–Kovalevskaya theorem by majorant series, and analytic existence and local uniqueness for Cauchy problems |
| `PDE/DistributionTheory`, `PDE/Spaces` | Distributions and their calculus, Hölder spaces and Sobolev theory |
| `PDE/CalculusOfVariations`, `PDE/EnergyMethods` | Direct, variational and energy arguments shared by several equations |
| `PDE/Elliptic`, `PDE/Parabolic`, `PDE/Hyperbolic` | Elliptic, parabolic and hyperbolic equations, among them potential theory, heat equations, transport, waves, conservation laws and Hamilton–Jacobi equations |
| `PDE/Fluid` | Incompressible calculus, the Euler, Navier–Stokes, Stokes and Boussinesq equations and their axisymmetric reductions, transport systems in the half-plane, the De Gregorio model and checked model solutions |
| `PDE/Representations`, `PDE/Solution` | Separation of variables, traveling-wave and similarity constructions, and finite-time singularity theory |
| `PDE/HilbertProblems` | Hilbert's problems on the calculus of variations, each quoted as Hilbert asked it and answered for a stated class from the general theory |
| `PDE/AutoDiff` | Formal multivariate jets, residual losses and gradient steps |
| `PDE/Symbolic`, `PDE/Numerics` | The PDE routes of SymLean's `cas` and `#cas`, and certificate engines for PDE quantities |
| `PDE/Examples` | Compiled examples, which the Lake library builds and no library module imports |

Next to `PDE/`, `Blueprint/` holds the Blueprint, which `Blueprint.lean` assembles from its
chapters, and `scripts/` holds the audit and `counts.sh`.

The path follows the mathematics: a theorem that holds for many equations sits under its analytic
subject, and a theorem about one equation sits under that equation. General analysis must not
depend on an equation-specific application. In the evolution theory,
`PDE/Analysis/Evolution/Galerkin/` holds the statements that mention an approximation family, a
trial projection or a finite-dimensional scheme; statements about abstract trajectories, weak time
derivatives or distributions go in `Integrated/`, `Time/`, `Gelfand/` or `LionsMagenes/`.

Expressions and tactics of the computer algebra system belong in SymLean. PDEAtlas keeps the routes
for PDE operators in `PDE/Symbolic/` and the finite certificate checks for PDE quantities in
`PDE/Numerics/Certificates/`, and a generic certificate engine goes to `CAS/Numerics/` of SymLean.
A compiled example goes in `PDE/Examples/`, and exposition or a diagram in `Blueprint/`, which has
[its own guide](Blueprint/README.md).

Import the narrow modules that own the declarations you use, update callers and exports together
when moving code, and remove obsolete declarations rather than adding forwarding aliases. A library
module that no other library module imports with `public import` goes into `PDE.lean`.

[NOTICE](NOTICE) lists modules that carry proofs of Levent Alpöge and Tristan Buckmaster, included
with their permission. They aren't under the license of the library, and a module outside that
list doesn't import one of them (`PDE.lean` apart). If such a module needs one of their lemmas,
it proves the lemma from Mathlib with a proof of its own. A proof from a module of NOTICE is never
copied or moved into a module under the license.

## Conventions

Reuse Mathlib's definitions, bundled maps, notation and lemmas when they fit, and keep new
assumptions as weak as the argument allows. State a fact once: a lemma that is a case of an
existing theorem is proved from that theorem in a line or two, or it is left out, and a family of
variants (two signs, two components, a strict and a weak inequality) has one proof. The same goes
for a lemma that moves upstream: once Mathlib has it, we use Mathlib's and delete ours.

Follow Mathlib's conventions and the layout of nearby files:

- `UpperCamelCase` for types, `lowerCamelCase` for functions and data, `snake_case` for
  propositions and theorems. Preserve the spelling of referenced declarations in theorem names.
- Put every declaration in a namespace. The calculus of `PDE/FDeriv` and other general lemmas go
  in `PDE`, lemmas meant for dot notation in the namespace of their type
  (`ContDiff.partialDeriv`). The modules of `PDE/Symbolic` and `PDE/Numerics` declare in the
  SymLean namespaces they extend.
- Write an acronym as one word, upper case inside a name (`hilbertPV`, `IsSquareIBPAdmissibleOn`).
  Keep the standard ones (`PV`, `IVP`, `ACL`, `IBP`, `LDL`, `LDU`, `CK` for `C^{k,γ}`) and spell
  out the rest (`reflectTestFunction`, not `reflectTF`).
- Use a structure for a mathematical object that later theorems keep using, such as an evolution
  equation, a Gelfand triple, a Sobolev element with its weak derivatives or a solution operator.
  Keep a coercivity bound, regularity assumption, energy estimate or trace condition of a single
  theorem as an explicit hypothesis or predicate.
- Give public declarations mathematical docstrings. Explain an argument or a design choice in a
  comment rather than narrating tactic calls.
- Write the mathematics in docstrings, the Blueprint and the README in Evans's notation: `Du`
  for the gradient and for the derivative matrix of a vector field, `D_x u` for the spatial
  gradient of a spacetime field, `D²u` for the Hessian and `D^k u`, `(u·D)u`, `Δu`, `div u` and
  `curl u` (`\operatorname{div}`, `\operatorname{curl}` in TeX), `u_t`, `∂u/∂ν`, `H¹₀(Ω)` and
  `W^{k,p}_0(Ω)`, and one norm style per file, `‖u‖_{L^p}` (`‖u‖_∞` for the supremum norm of
  bounded continuous functions). Keep `∂_t` as an operator (`∂_t + b·D`, `∂_t^k u`), before
  parentheses or a subscripted unknown (`∂_t(Ju)`, `∂_t u_i`), and where the spatial
  derivatives of the same unknown are written with `∂` (`∂_t u + ∂_x f(u) = 0`). A code span
  that quotes Lean keeps Lean's syntax, so `∇ u` (Mathlib's `gradient`, or the weak gradient of
  the `Sobolev` scope) and `∇· u` (the shared divergence) appear only as Lean, and so does
  Mathlib's gradient vector where a statement needs it apart from the derivative, as in
  `⟨∇f(x), v⟩ = Df(x)[v]`. Where a docstring also uses a Lean variable or binder named `D` (a
  region in `PDE/Hyperbolic/Transport`, the derivative field in
  `PDE/CalculusOfVariations/EulerLagrange`), the gradient there is written with Lean's `∇`.
- Keep lines within 100 characters, keep `classical`, local instances and options narrowly
  scoped, and add `@[simp]` only for a stable canonical simplification.
- Use the shared notation (`∂[i]`, `∇·`, the `Sobolev` scope) rather than local aliases.
- Complete every proof: no `sorry`, `admit`, custom axioms, disabled linters or resource-limit
  overrides. [TRUST.md](TRUST.md) lists the few linters that files under `PDE/` turn off (in
  `PDE/Examples` and in the modules of NOTICE) and why.

Copy the copyright header and module layout from the nearest file, and keep existing author
attribution when moving or adapting code. We use Lean's module system: mathematical modules use
`public import` and `@[expose] public section`, metaprogramming modules also use
`public meta import` and `public meta section`, and an import that only proofs need is a plain
`import`.

## Calculations and certificates

For supported concrete expressions, use `cas` for exact algebra, derivatives and integrals and
`cega` for numerical bounds, with domain hypotheses supplied through `cas using h` when needed.
Keep the surrounding analytic argument in ordinary Lean. A direct Mathlib proof is fine when the
computer algebra system doesn't support the expression. Import the smallest frontend that works:
`CAS.ExactTactic`, `CAS.IntegrationTactic` or `CAS.CEGA`.

External numerical data come in through SymLean's certificate interface `CAS.Numerics`. Keep the
analytic soundness theorem explicit: imported data establish no claim by themselves. Use
`cega [fast]` for large finite certificate checks rather than `native_decide` or `decide +native`.
In the default build, the kernel checks it.

## Documentation and sources

Documentation lives in the module docs (`/-! ... -/`) and docstrings, as in Mathlib. Start each
module with a doc about its contents. For a result taken from a source, state its hypotheses
and conclusion, name the source and explain any differences. For a named
result, add a short `## How it works` section: the idea of the proof, which steps are classical
and which are ours, and the declarations that carry it. A nice example is the doc of
[`OpenDomain.lean`](PDE/Spaces/Sobolev/Approximation/Density/OpenDomain.lean).

Explain the mathematical question, the hypotheses and the argument, and keep worked examples
concrete. Write from the formal argument rather than paraphrasing a textbook paragraph sentence by
sentence. Cite the source near the result and in the Blueprint card, and verify the edition before
recording page numbers. A module doc that cites a source ends with a `## References` section that
gives each source in full: authors, title, journal or publisher, year, the section, theorem or
equation used, and a DOI, arXiv or publisher link. Cite only what you have read, in the edition
you name. A figure should say what it draws and distinguish an illustration from a certified
solution.

The [Blueprint guide](Blueprint/README.md) covers statement cards, the site build and the files
under `Blueprint/Generated/`, and the [source records](Blueprint/Sources/README.md) name the
editions that page numbers refer to. The Blueprint is prose, so `Blueprint.lean` and the chapters
may turn off `linter.style.longLine` and `linter.style.emptyLine`, and they turn off
`linter.hashCommand` for each `#doc`, `#docs` and `#cas` command. Verso deprecates its `{{ … }}`
HTML quotation, so the page head in `Blueprint.lean` and the modules of `Blueprint/Commands` that
write it turn off `linter.deprecated.syntax`. One chapter,
`Blueprint/Chapters/Sobolev/Inequalities/MorreyEmbeddings.lean`, raises `maxHeartbeats` for
VersoBlueprint's dependency inference.

## Checking a change

Build the changed module first, then the library:

```bash
lake build +PDE.Symbolic.Calculus.Operators
lake build
```

The `+` selects a module. Lake applies the repository's options, including `autoImplicit=false`,
Mathlib's standard linters and warnings as errors. `lake build -R -Kcertificates=fast` builds the
fast profile into `.lake/build-fast`, and `lake build -R` returns to the kernel profile. Keep every
certificate module under 60 s and 8 GB in the kernel profile, since a plain `lake build` runs many
of them in parallel.

After the build, run the audit and the two source checks:

```bash
lake env lean --run scripts/Audit.lean
bash scripts/counts.sh
python3 Blueprint/Tools/build-cas-ledger.py --check
```

The audit reads the compiled library. It fails on an axiom other than `propext`,
`Classical.choice` and `Quot.sound`. For duplicates it skips Lean's generated auxiliaries and
fails on a theorem that restates one in the library or its imports. It also fails on a pair of
equal definitions that its list doesn't accept, and on a change in the counts of compiled code
that TRUST.md accounts for. Last, it fails on a declaration whose name Mathlib also declares
(Lean's generated names apart), since no file could import both.
`scripts/counts.sh` counts the sources (lines, theorems, modules, References sections, the modules
of NOTICE) and checks the layout of the library, and the lines marked "must be 0" have to print 0.
When a number that `README.md` or `TRUST.md` states changes, update it there. The ledger check
makes sure that `Blueprint/Generated/CasLedgerData.lean` still names the lines of the `cas` and
`cega` calls. After moving such a call, regenerate it with
`python3 Blueprint/Tools/build-cas-ledger.py` (it needs the Python package `regex`). Each script
explains its checks at the top.

[TRUST.md](TRUST.md) says what a theorem of the library trusts. A change that adds something
trusted (compiled code that a proof runs, an option that a linter needs off) says so in TRUST.md.

## By hand or with an agent

We use AI coding agents ourselves, to write and repair proofs and documentation. We choose the
statements, definitions and sources, and we check the claims. Contributions made with an agent are
welcome on the same terms. Whether you wrote it by hand or with an agent, a contribution goes
through the passes below.

1. **Statement.** The Lean statement says what its source says, or something more general. The
   module doc names the result it formalizes (Evans with section and theorem, or a paper with page
   and equation) and says where the two differ. Every hypothesis is in the statement, regularity
   included. This matters in Lean, where `fderiv` is zero at points where a function isn't
   differentiable, so an equation written with derivatives is the classical PDE only together with
   its regularity hypotheses.
2. **Soundness.** `lake build` checks every proof in Lean's kernel, the numerical certificates
   included, and the audit passes. No `sorry`, `admit`, `native_decide` or new axioms, and anything
   newly trusted is written down in [TRUST.md](TRUST.md).
3. **Generality and reuse.** Mathlib, PDEAtlas, SymLean and FloatLib come before new general
   mathematics. State a result in the generality its proof gives, keep special cases as short
   corollaries, and don't add a second copy of a definition or theorem. A theorem with the same
   statement as another fails the audit, but a lemma that is a case of a more general one doesn't,
   so this pass needs a careful look.
4. **Documentation.** Every module has its doc and every public declaration its docstring, a named
   result has its `## How it works`, and `bash scripts/counts.sh` prints 0 where it must. If the
   Blueprint has a card for the result, compare its formulas and proof idea with the Lean
   declarations, since no build checks that they match.
5. **Independent review.** Someone other than the author reads the statements, the differences
   from the source and the documentation. Say in the pull request what was reviewed and what wasn't.
6. **Credits.** Cite every source, and keep existing author attribution when moving or adapting
   code.

## Issues and pull requests

Open an issue when a statement, a hypothesis, a docstring or a sentence of the Blueprint looks
wrong or unclear. Name the declaration or the page, say what you expected, and give your source:
Evans with section and theorem, or a paper with page and equation. For a substantial addition,
open an issue first, with the mathematical statement and where it belongs.

Keep a pull request to one result or one fix, with a description that a mathematician can read.
For a new or revised theorem, give its hypotheses, its conclusion and its source, and for a
focused correction, the change and the commands you used to check it. List each pass with what
was checked and what came out of it, and if an AI agent helped, say so and how.

PDEAtlas is released under the [Apache License 2.0](LICENSE), apart from the modules that
[NOTICE](NOTICE) lists, and contributions are accepted under the same license.

If there's a piece of PDE theory you'd like to see in PDEAtlas, please open an issue and tell us
about it!
