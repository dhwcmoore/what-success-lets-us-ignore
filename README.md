# What Success Lets Us Ignore

**What does a successful result let us treat as making no difference, and for which judgement?**

A scoring rule can treat two errors equally while the difference between them is known and recorded. That stipulation belongs to the scoring rule. Using the score to claim equal dependability takes a further assumption. Whether to give the difference standing in the judgement is a question for the analyst.

Read the [research note](paper/note.tex) for the argument, the ledger example that prompted it, and an application to Checked Answerability's own 72-item result.

## Worked comparisons

| Comparison | Same recognised result | Difference the check exposes |
|---|---|---|
| Sampled motion | Both exact endpoints are zero | A speed bound establishes confinement while movement between samples remains open. |
| Prediction | The same correct recorded prediction | Fixing a statement before public announcement leaves open whether the predictor already knew the outcome. |
| Evaluation | Both systems score 95/100 | A uniform draw yields equal error probabilities. Extra weight on insufficient-evidence items can make the probabilities differ. |

## Run

Requires OCaml and Make. No package manager or network is needed after checkout.

```sh
make check
make paper   # Optional, requires pdflatex and standard LaTeX packages
```

The report derives classes from the criterion, lists cases excluded by each assumption, and prints a witness or a pair that disagrees. An empty class is reported as inconsistent. The command fails if any returned status differs from the expected result. The PDF builds to `_build/note.pdf`.

The runnable cases use the [pinned extraction](vendor/README.md) of the finite checker from Checked Answerability. Results apply to the declared models. The research note gives independent arguments for the continuous motion bound and for coverage of the evaluation profiles.
