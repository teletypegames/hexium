package main

// rng is the C64's 16-bit xorshift, step by step as the 6502 code does it.
type rng struct{ lo, hi byte }

func (r *rng) next() byte {
	c := r.hi & 1
	a := r.lo>>1 | c<<7
	c = r.lo & 1
	a ^= r.hi
	r.hi = a
	a = a>>1 | c<<7
	a ^= r.lo
	r.lo = a
	a ^= r.hi
	r.hi = a
	return a
}

// mod is A mod n by repeated subtraction, as on the C64.
func mod(a byte, n int) int {
	v := int(a)
	for v >= n {
		v -= n
	}
	return v
}

// level is how a computer opponent plays: depth 0 picks a random move.
type level struct {
	depth  int
	budget int
}

type searcher struct {
	st     *state
	nodes  int
	budget int
	abort  bool
}

func clamp(v, alpha, beta int) int {
	if v < alpha {
		return alpha
	}
	if v > beta {
		return beta
	}
	return v
}

// leafBest is a depth-1 search without making the moves: the best gain of a move.
func (se *searcher) leafBest(s byte, alpha, beta int) int {
	st := se.st
	o := other(s)
	best := -1
	for _, t := range st.cells {
		if st.b[t] != empty {
			continue
		}
		f := 2 * st.countNeighbours(t, o)
		var g int
		switch {
		case st.hasNeighbour(t, s):
			g = f + 1
		case st.hasJumper(t, s):
			g = f
		default:
			continue
		}
		if g > best {
			best = g
		}
	}
	if best < 0 {
		return clamp(st.terminal(s), alpha, beta)
	}
	return clamp(st.eval(s)+best, alpha, beta)
}

func (st *state) hasJumper(t int, s byte) bool {
	for _, o := range r2 {
		if st.b[t+o] == s {
			return true
		}
	}
	return false
}

func (se *searcher) search(s byte, depth, alpha, beta int) int {
	st := se.st
	if depth == 0 {
		return clamp(st.eval(s), alpha, beta)
	}
	se.nodes++
	if se.nodes > se.budget {
		se.abort = true
		return alpha
	}
	if depth == 1 {
		return se.leafBest(s, alpha, beta)
	}
	ms := st.gen(s)
	if len(ms) == 0 {
		return clamp(st.terminal(s), alpha, beta)
	}
	for _, m := range ms {
		flips := st.play(m, s)
		v := -se.search(other(s), depth-1, -beta, -alpha)
		st.undo(m, s, flips)
		if se.abort {
			return alpha
		}
		if v >= beta {
			return beta
		}
		if v > alpha {
			alpha = v
		}
	}
	return alpha
}

// choose picks side s's move; ok is false when s cannot move.
func choose(st *state, s byte, lv level, r *rng) (move, bool) {
	ms := st.gen(s)
	if len(ms) == 0 {
		return move{}, false
	}
	for i := range ms {
		j := mod(r.next(), len(ms))
		ms[i], ms[j] = ms[j], ms[i]
	}
	se := &searcher{st: st, budget: lv.budget}
	for d := 1; d <= lv.depth; d++ {
		alpha, bm := -127, 0
		for i, m := range ms {
			flips := st.play(m, s)
			v := -se.search(other(s), d-1, -127, -alpha)
			st.undo(m, s, flips)
			if se.abort {
				break
			}
			if v > alpha {
				alpha, bm = v, i
			}
		}
		if se.abort {
			break
		}
		ms[0], ms[bm] = ms[bm], ms[0]
	}
	return ms[0], true
}

// result is how a game between two computer opponents ended.
type result struct {
	a, b, plies int
	check       uint16
}

// playGame plays board bd between levels la (side A, first) and lb.
func playGame(bd *board, la, lb level, seed uint16) result {
	st := bd.start()
	r := &rng{lo: byte(seed), hi: byte(seed >> 8)}
	s := byte(sideA)
	res := result{}
	for res.plies < maxPly {
		lv := la
		if s == sideB {
			lv = lb
		}
		m, ok := choose(st, s, lv, r)
		if !ok {
			st.cnt[other(s)] += st.empties()
			break
		}
		st.play(m, s)
		res.check = (res.check<<1 | res.check>>15) ^ uint16(m.from)<<8 ^ uint16(m.to)
		res.plies++
		s = other(s)
	}
	res.a, res.b = st.cnt[sideA], st.cnt[sideB]
	return res
}
