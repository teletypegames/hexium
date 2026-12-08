package main

import (
	"os"
	"path/filepath"
	"testing"
)

func testSet(t *testing.T) *set {
	t.Helper()
	s, err := readSet(filepath.Join("..", "..", "boards", "boards.txt"))
	if err != nil {
		t.Fatal(err)
	}
	return s
}

func TestPlayUndoRestores(t *testing.T) {
	s := testSet(t)
	for _, bd := range s.boards {
		st := bd.start()
		r := &rng{lo: 1, hi: 2}
		side := byte(sideA)
		for ply := 0; ply < 40; ply++ {
			ms := st.gen(side)
			if len(ms) == 0 {
				break
			}
			before := *st
			for _, m := range ms {
				f := st.play(m, side)
				st.undo(m, side, f)
				if st.b != before.b || st.cnt != before.cnt {
					t.Fatalf("%s: undo of %v did not restore the position", bd.name, m)
				}
			}
			st.play(ms[mod(r.next(), len(ms))], side)
			side = other(side)
		}
	}
}

func TestLeafBestIsDepthOne(t *testing.T) {
	s := testSet(t)
	for _, bd := range s.boards {
		st := bd.start()
		r := &rng{lo: 3, hi: 4}
		side := byte(sideA)
		for ply := 0; ply < 30; ply++ {
			ms := st.gen(side)
			if len(ms) == 0 {
				break
			}
			want := -127
			for _, m := range ms {
				f := st.play(m, side)
				want = max(want, st.eval(side))
				st.undo(m, side, f)
			}
			se := &searcher{st: st, budget: 1 << 30}
			if got := se.leafBest(side, -127, 127); got != want {
				t.Fatalf("%s ply %d: leafBest %d, depth one %d", bd.name, ply, got, want)
			}
			st.play(ms[mod(r.next(), len(ms))], side)
			side = other(side)
		}
	}
}

func TestStrongerWins(t *testing.T) {
	s := testSet(t)
	bd := &s.boards[2]
	wins := 0
	for seed := uint16(1); seed <= 10; seed++ {
		r := playGame(bd, level{0, 1}, level{2, 65535}, seed)
		if r.b > r.a {
			wins++
		}
	}
	if wins < 9 {
		t.Fatalf("depth 2 beat random play only %d times out of 10", wins)
	}
}

func TestTerminal(t *testing.T) {
	st := &state{cells: make([]int, 10)}
	st.cnt = [3]int{0, 3, 2}
	if v := st.terminal(sideA); v != -(100 + 4>>2) {
		t.Fatalf("a with 3 against 2 and 5 empty: %d", v)
	}
	st.cnt = [3]int{0, 8, 2}
	if v := st.terminal(sideA); v != 100+6>>2 {
		t.Fatalf("a with 8 against 2: %d", v)
	}
}

func TestAsymmetricBoardFails(t *testing.T) {
	p := filepath.Join(t.TempDir(), "b.txt")
	rows := "board x bad\n"
	for r := 0; r < side; r++ {
		line := ""
		for q := 0; q < side; q++ {
			c := "."
			if q == 0 && r == 0 {
				c = "a"
			}
			line += c + " "
		}
		rows += line + "\n"
	}
	os.WriteFile(p, []byte("opponent x 1 1 hi\n"+rows), 0o644)
	if _, err := readSet(p); err == nil {
		t.Fatal("a board without side b was accepted")
	}
}
