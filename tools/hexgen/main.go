package main

import (
	"flag"
	"fmt"
	"os"
	"path/filepath"
)

func main() {
	root := flag.String("root", ".", "the game's folder")
	flag.Usage = func() {
		fmt.Fprintln(os.Stderr, "usage: hexgen [-root dir] generate|check|report")
		flag.PrintDefaults()
	}
	flag.Parse()
	if flag.NArg() != 1 {
		flag.Usage()
		os.Exit(2)
	}
	s, err := readSet(filepath.Join(*root, "boards", "boards.txt"))
	if err != nil {
		fmt.Fprintln(os.Stderr, err)
		os.Exit(1)
	}
	files := map[string]string{
		filepath.Join(*root, "boards", "boards.asm"):   boardsAsm(s),
		filepath.Join(*root, "boards", "selftest.asm"): selftestAsm(s),
	}
	switch flag.Arg(0) {
	case "generate":
		for p, c := range files {
			if err := os.WriteFile(p, []byte(c), 0o644); err != nil {
				fmt.Fprintln(os.Stderr, err)
				os.Exit(1)
			}
		}
		fmt.Printf("%d boards, %d opponents\n", len(s.boards), len(s.opps))
	case "check":
		bad := false
		for p, c := range files {
			old, err := os.ReadFile(p)
			if err != nil || string(old) != c {
				fmt.Fprintf(os.Stderr, "%s is not what the generator writes: run make boards\n", p)
				bad = true
			}
		}
		if bad {
			os.Exit(1)
		}
		fmt.Printf("%d boards, %d opponents, the generated files are up to date\n", len(s.boards), len(s.opps))
	case "report":
		report(s)
	default:
		flag.Usage()
		os.Exit(2)
	}
}

// report plays every board between neighbouring opponents and shows the node counts the search needs.
func report(s *set) {
	for i := range s.boards {
		bd := &s.boards[i]
		st := bd.start()
		o := s.opps[bd.opp]
		fmt.Printf("%2d %-16s cells %2d moves %3d  vs %-8s", i+1, bd.name, len(st.cells), len(st.gen(sideA)), o.name)
		r := playGame(bd, s.opps[max(bd.opp-1, 0)].lv, o.lv, uint16(i*7919+1))
		fmt.Printf(" weaker vs it: %2d-%2d in %3d moves\n", r.a, r.b, r.plies)
	}
}
