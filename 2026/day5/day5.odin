#+feature dynamic-literals
#+feature using-stmt
package main
import "core:fmt"
import "core:slice"
import "core:strconv"
import "core:strings"
import "core:unicode"

input_str := #load("./day5_input", string)
sb: strings.Builder
main :: proc() {
	m := map[u64]int{}
	btns := parse(input_str)
	part1, part2: u64
	for b1 in btns {
		for b2 in btns {
			for b3 in btns {
				screen := press(b1, b2, b3)
				if ok := screen in m; !ok {
					m[screen] = 0
				}
			}
		}
	}
	for b2 in btns {
		for b3 in btns {
			screen := press(b2, b3)
			if ok := screen in m; !ok {
				m[screen] = 0
			}
		}
	}
	for b3 in btns {
		screen := press(b3)
		if ok := screen in m; !ok {
			m[screen] = 0
		}
	}
	ms, _ := slice.map_keys(m)
	for n in ms {part1 += n}

	fmt.printfln("part 1: %v\npart 2: %v", part1, part2)
}
press :: proc(btns: ..Button) -> (screen: u64) {
	for b in btns {
		switch b.kind {
		case .append:
			screen = screen * 10 + b.val1
		case .remove:
			screen /= 10
		case .mul:
			screen *= b.val1
		case .div:
			screen /= b.val1
		case .oct:
			numstr := transmute([]u8)fmt.sbprintf(&sb, "%o", screen)
			defer strings.builder_reset(&sb)
			screen = strtoi(numstr)
		case .replace:
			numstr := transmute([]u8)fmt.sbprint(&sb, screen)
			defer strings.builder_reset(&sb)
			for &n in numstr {
				if n == itoa(b.val1) {
					n = itoa(b.val2)
				}
			}
			screen = strtoi(numstr)
		}
	}
	return
}
Button :: struct {
	kind:       enum {
		mul,
		div,
		oct,
		append,
		remove,
		replace,
	},
	val1, val2: u64,
}
parse :: proc(s: string) -> []Button {
	s := strings.trim_right(s, " \r\n\t")
	toks := strings.split(s, " ")
	btns := make([dynamic]Button, 0, len(toks))
	for &t in toks {
		t = strings.trim(t, "[]")
		first := t[0]
		btn := Button{}
		switch first {
		case '0' ..= '9':
			btn.val1 = atoi(first)
			if len(t) < 2 {
				btn.kind = .append
			} else {
				btn.kind = .replace
				btn.val2 = atoi(t[3])
			}
		case 'o':
			btn.kind = .oct
		case 'b':
			btn.kind = .remove
		case:
			btn.kind = first == '*' ? .mul : .div
			btn.val1 = atoi(t[1])
		}
		append(&btns, btn)
	}
	return btns[:]
}
atoi :: proc(a: u8) -> u64 {
	return u64(a - '0')
}
strtoi :: proc(str: []u8) -> u64 {
	e := len(str) - 1
	res: u64
	for n, i in str {
		res += atoi(n) * pow(10, e - i)
	}
	return res
}
pow :: proc(n: u64, e: int) -> u64 {
	if e == 0 {return 1}
	if e == 1 {return n}
	res := n
	for _ in 0 ..< e - 1 {
		res *= n
	}
	return res
}
itoa :: proc(i: u64) -> u8 {
	return u8(i + '0')
}
