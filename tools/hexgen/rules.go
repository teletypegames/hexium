// Package main is the Hexium board generator and the reference of the C64 rules and search.
package main

// The board is a 13x13 grid of axial coordinates (q, r); the playable area is
// q, r in 2..10 (a 9x9 rhombus), so every neighbour and jump offset of a
// playable cell stays inside the grid.
const (
	gridW   = 13
	gridLen = gridW * gridW
	side    = 9

	empty = 0
	sideA = 1
	sideB = 2
	wall  = 3

	clone   = 255 // the from of a clone move
	maxMove = 250 // moves kept per position
	maxPly  = 200 // a game stops after this many moves
)

// n1 are the six neighbours, r2 the twelve cells two steps away, in the C64's order.
var (
	n1 = [6]int{1, -1, gridW, -gridW, 1 - gridW, gridW - 1}
	r2 = [12]int{2, -2, 2 * gridW, -2 * gridW, 2 - 2*gridW, 2*gridW - 2,
		gridW + 1, -gridW - 1, 2 - gridW, gridW - 2, 1 - 2*gridW, 2*gridW - 1}
)

func index(q, r int) int { return (r+2)*gridW + q + 2 }

// state is a position: the cells and the number of pieces of each side.
type state struct {
	b     [gridLen]byte
	cnt   [3]int
	cells []int // the playable cells in ascending order
}

type move struct{ to, from int }

func other(s byte) byte { return 3 - s }

func (st *state) empties() int { return len(st.cells) - st.cnt[1] - st.cnt[2] }

func (st *state) hasNeighbour(t int, s byte) bool {
	for _, o := range n1 {
		if st.b[t+o] == s {
			return true
		}
	}
	return false
}

func (st *state) countNeighbours(t int, s byte) int {
	n := 0
	for _, o := range n1 {
		if st.b[t+o] == s {
			n++
		}
	}
	return n
}

// gen lists side s's moves: every clone (one a target), then every jump.
func (st *state) gen(s byte) []move {
	var ms []move
	for _, t := range st.cells {
		if len(ms) == maxMove {
			return ms
		}
		if st.b[t] == empty && st.hasNeighbour(t, s) {
			ms = append(ms, move{t, clone})
		}
	}
	for _, t := range st.cells {
		if st.b[t] != empty {
			continue
		}
		for _, o := range r2 {
			if len(ms) == maxMove {
				return ms
			}
			if st.b[t+o] == s {
				ms = append(ms, move{t, t + o})
			}
		}
	}
	return ms
}

// play makes move m for side s and returns the flipped cells.
func (st *state) play(m move, s byte) []int {
	o := other(s)
	st.b[m.to] = s
	if m.from == clone {
		st.cnt[s]++
	} else {
		st.b[m.from] = empty
	}
	var flips []int
	for _, d := range n1 {
		c := m.to + d
		if st.b[c] == o {
			st.b[c] = s
			flips = append(flips, c)
		}
	}
	st.cnt[s] += len(flips)
	st.cnt[o] -= len(flips)
	return flips
}

func (st *state) undo(m move, s byte, flips []int) {
	o := other(s)
	for _, c := range flips {
		st.b[c] = o
	}
	st.cnt[s] -= len(flips)
	st.cnt[o] += len(flips)
	st.b[m.to] = empty
	if m.from == clone {
		st.cnt[s]--
	} else {
		st.b[m.from] = s
	}
}

func (st *state) eval(s byte) int { return st.cnt[s] - st.cnt[other(s)] }

// terminal scores the end when side s cannot move: the other side takes every empty cell.
func (st *state) terminal(s byte) int {
	d := st.cnt[s] - st.cnt[other(s)] - st.empties()
	switch {
	case d > 0:
		return 100 + d>>2
	case d < 0:
		return -(100 + (-d)>>2)
	}
	return 0
}
