package main

import (
	"bufio"
	"fmt"
	"os"
	"strconv"
	"strings"
)

// Cell values of a board drawing and of the C64 board records.
const (
	cellOff   = 0
	cellEmpty = 1
	cellA     = 2
	cellB     = 3
)

// The board area of the screen: columns areaX..areaX+areaW-1, rows areaY..areaY+areaH-1.
const (
	areaX = 1
	areaW = 27
	areaY = 3
	areaH = 20
)

type opponent struct {
	name, line string
	lv         level
}

type board struct {
	name   string
	opp    int
	cells  [side][side]byte // [r][q]
	x0, y0 int
}

type set struct {
	opps   []opponent
	boards []board
}

// readSet reads boards.txt: opponent lines, then boards of nine drawn rows each.
//
//	opponent <name> <depth> <budget> <line>
//	board <opponent> <name>
//	- . a b    nine rows of nine cells: off, empty, side A, side B
func readSet(path string) (*set, error) {
	f, err := os.Open(path)
	if err != nil {
		return nil, err
	}
	defer f.Close()
	s := &set{}
	opp := map[string]int{}
	sc := bufio.NewScanner(f)
	ln := 0
	var cur *board
	row := 0
	for sc.Scan() {
		ln++
		line := strings.TrimSpace(sc.Text())
		if line == "" || strings.HasPrefix(line, "#") {
			continue
		}
		fail := func(format string, a ...any) error {
			return fmt.Errorf("%s:%d: %s", path, ln, fmt.Sprintf(format, a...))
		}
		if cur != nil && row < side {
			tok := strings.Fields(line)
			if len(tok) != side {
				return nil, fail("a board row needs %d cells, not %d", side, len(tok))
			}
			for q, t := range tok {
				v, ok := map[string]byte{"-": cellOff, ".": cellEmpty, "a": cellA, "b": cellB}[t]
				if !ok {
					return nil, fail("unknown cell %q", t)
				}
				cur.cells[row][q] = v
			}
			row++
			if row == side {
				if err := cur.validate(); err != nil {
					return nil, fail("board %q: %v", cur.name, err)
				}
				s.boards = append(s.boards, *cur)
				cur = nil
			}
			continue
		}
		f := strings.Fields(line)
		switch f[0] {
		case "opponent":
			if len(f) < 5 {
				return nil, fail("opponent <name> <depth> <budget> <line>")
			}
			d, err1 := strconv.Atoi(f[2])
			b, err2 := strconv.Atoi(f[3])
			if err1 != nil || err2 != nil || d < 0 || d > 4 || b < 1 || b > 65535 {
				return nil, fail("bad depth or budget")
			}
			if line := strings.Join(f[4:], " "); len(line) > lineLength || len(f[1]) > nameLength {
				return nil, fail("the name is longer than %d or the line longer than %d characters", nameLength, lineLength)
			}
			opp[f[1]] = len(s.opps)
			s.opps = append(s.opps, opponent{name: f[1], line: strings.Join(f[4:], " "), lv: level{d, b}})
		case "board":
			if len(f) < 3 {
				return nil, fail("board <opponent> <name>")
			}
			o, ok := opp[f[1]]
			if !ok {
				return nil, fail("unknown opponent %q", f[1])
			}
			cur = &board{name: strings.Join(f[2:], " "), opp: o}
			if len(cur.name) > nameLength {
				return nil, fail("the board name is longer than %d characters", nameLength)
			}
			row = 0
		default:
			return nil, fail("unknown line")
		}
	}
	if cur != nil {
		return nil, fmt.Errorf("%s: board %q has only %d rows", path, cur.name, row)
	}
	return s, sc.Err()
}

// validate checks that the board is fair (the same seen from the other side) and places it on the screen.
func (b *board) validate() error {
	na := 0
	minc, maxc, minr, maxr := 99, -1, 99, -1
	for r := 0; r < side; r++ {
		for q := 0; q < side; q++ {
			v, w := b.cells[r][q], b.cells[side-1-r][side-1-q]
			mirror := map[byte]byte{cellOff: cellOff, cellEmpty: cellEmpty, cellA: cellB, cellB: cellA}[v]
			if w != mirror {
				return fmt.Errorf("not symmetric at q %d r %d", q, r)
			}
			if v == cellA {
				na++
			}
			if v != cellOff {
				c, y := 2*q+r, 2*r
				minc, maxc = min(minc, c), max(maxc, c+1)
				minr, maxr = min(minr, y), max(maxr, y+1)
			}
		}
	}
	if na == 0 {
		return fmt.Errorf("no pieces")
	}
	w, h := maxc-minc+1, maxr-minr+1
	if w > areaW || h > areaH {
		return fmt.Errorf("%dx%d does not fit the board area", w, h)
	}
	b.x0 = areaX + (areaW-w)/2 - minc
	b.y0 = areaY + (areaH-h)/2 - minr
	st := b.start()
	if len(st.gen(sideA)) == 0 || len(st.gen(sideB)) == 0 {
		return fmt.Errorf("a side cannot move at the start")
	}
	return nil
}

func (b *board) start() *state {
	st := &state{}
	for i := range st.b {
		st.b[i] = wall
	}
	for r := 0; r < side; r++ {
		for q := 0; q < side; q++ {
			v := b.cells[r][q]
			if v == cellOff {
				continue
			}
			i := index(q, r)
			st.b[i] = v - 1
			if v >= cellA {
				st.cnt[v-1]++
			}
		}
	}
	for i := range st.b {
		if st.b[i] != wall {
			st.cells = append(st.cells, i)
		}
	}
	return st
}
