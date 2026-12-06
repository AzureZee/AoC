#+feature dynamic-literals
#+feature using-stmt
package main
import "core:container/queue"
import "core:fmt"
import "core:strings"

input_str := #load("./day5_input", string)
DISPLAY_MAX :: 10000
main :: proc() {
	btns := parse(input_str)

	seen: [DISPLAY_MAX]bool
	seen[0] = true

	history: queue.Queue(int)
	queue.init(&history)
	queue.push_back(&history, 0)

	part1, part2: u64

	for level := 0; queue.len(history) > 0; level += 1{
		len := queue.len(history)
		for _ in 0 ..< len {
			old := queue.pop_front(&history)
			part2 += u64(old)
			if level == 3 { part1 = part2 }
			for b in btns {
				new := apply(old, b)
				if !seen[new] {
					seen[new] = true
					queue.push_back(&history, new)
				}
			}
		}
	}

	fmt.printfln("part 1: %v\npart 2: %v", part1, part2)
}

apply :: proc(old: int, b: Button) -> int {
	new := old
	switch b.kind {
	case .append:
		new = new * 10 + b.digit_1
	case .remove:
		new /= 10
	case .mul:
		new *= b.digit_1
	case .div:
		new /= b.digit_1
	case .oct:
		buf: [64]byte
		numstr := transmute([]u8)fmt.bprintf(buf[:], "%o", new)
		new = strtoi(numstr)
	case .replace:
		buf: [64]byte
		numstr := transmute([]u8)fmt.bprint(buf[:], new)
		for &n in numstr {
			if n == itoa(b.digit_1) {
				n = itoa(b.digit_2)
			}
		}
		new = strtoi(numstr)
	}
	return new < DISPLAY_MAX ? new : old
}
Button :: struct {
	kind: enum {
		mul, div, oct,
		append, remove,
		replace,
	},
	digit_1, digit_2: int,
}
parse :: proc(s: string) -> []Button {
	s := strings.trim_right(s, " \r\n\t")
	toks := strings.split(s, " ")
	btns := make([dynamic]Button, 0, len(toks))
	for &t in toks {
		t = strings.trim(t, "[]")
		first := t[0]
		last := t[len(t) - 1]
		btn := Button{}
		switch first {
		case '0' ..= '9':
			btn.digit_1 = atoi(first)
			if len(t) < 2 {
				btn.kind = .append
			} else {
				btn.kind = .replace
				btn.digit_2 = atoi(last)
			}
		case 'o':
			btn.kind = .oct
		case 'b':
			btn.kind = .remove
		case:
			btn.kind = first == '*' ? .mul : .div
			btn.digit_1 = atoi(last)
		}
		append(&btns, btn)
	}
	return btns[:]
}
atoi :: proc(a: u8) -> int { return int(a - '0') }
itoa :: proc(i: int) -> u8 { return u8(i + '0') }
strtoi :: proc(str: []u8) -> int {
	e := len(str) - 1
	res: int
	for n, i in str { res += atoi(n) * pow(10, e - i) }
	return res
}
pow :: proc(n: int, e: int) -> int {
	if e == 0 {return 1}
	res := n
	for _ in 0 ..< e - 1 { res *= n }
	return res
}
