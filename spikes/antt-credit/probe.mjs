// Random-graph check of the three properties proved about the AnTT model, against the real function.
import { ancestorWeights, IMPLICIT_CREDIT_FLOOR } from "./implicitCredit.mjs";
let seed = 12345;
const rand = () => ((seed = (seed * 1103515245 + 12345) % 2 ** 31) / 2 ** 31);
const pick = (n) => Math.floor(rand() * n);
const weights = [undefined, 0, -1, 0.05, 0.2, 0.5, 0.8, 1, 1.5, NaN, Infinity];
let runs = 0, fails = [];
for (let t = 0; t < 20000; t++) {
  const n = 2 + pick(9), edges = [];
  for (let i = pick(25); i > 0; i--) edges.push({ fromKey: `s${pick(n)}`, toKey: `s${pick(n)}`, weight: weights[pick(weights.length)] });
  const skill = `s${pick(n)}`, best = ancestorWeights(skill, edges);
  runs++;
  for (const [k, w] of best) {
    if (k === skill) fails.push(["never_self", skill, k, w]);
    if (!(w >= IMPLICIT_CREDIT_FLOOR)) fails.push(["above_floor", k, w]);
    if (!(w <= 1)) fails.push(["at_most_one", k, w]);
  }
}
console.log(`${runs} random graphs (self-loops, cycles, odd weights); ${fails.length} violations`, fails.slice(0, 5));
