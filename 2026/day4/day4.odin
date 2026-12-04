#+feature dynamic-literals
#+feature using-stmt
package main
import "core:fmt"
import "core:slice"
import "core:strings"

input_str := #load("./day4_input", string)
main :: proc() {
	input := strings.split_lines(input_str)
	part1, part2: int
	subset: [dynamic]u8
	for barcode in input {
		part1 += min_cost(transmute([]u8)barcode, &subset)
	}

	barcode := strings.join(input, "")
	part2 = min_cost(transmute([]u8)barcode, &subset)

	fmt.printfln("part 1: %v\npart 2: %v", part1, part2)
}
min_cost :: proc(barcode: []u8, subset: ^[dynamic]u8) -> (minimal: int = 1) {
	next: for cost in 1 ..= len(barcode) {
		resize(subset, cost)
		slice.zero(subset[:])
		for c, i in barcode {
			if c == '?' {continue}
			pos := i % cost
			if subset[pos] != 0 && c != subset[pos] {
				continue next
			}
			subset[pos] = c
		}
		return cost
	}
	return
}
