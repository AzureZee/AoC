#+feature dynamic-literals
package main
import "core:fmt"
import "core:slice"
import "core:strings"

input_str := #load("./day2_input", string)
color_map := map[u8]int { 'o'=0, 'y'=1, 'g'=2, 'b'=3, 'v'=4, 'r'=5 }

main :: proc() {
	input := transmute([]u8)strings.trim_right_proc(input_str, strings.is_space)
	prog := slice.clone(input)
	for ch, i in input {
		prog[i] = cast(u8)color_map[ch]
	}

	part1 := calc_distance(prog)

	slice.reverse_sort(prog)
	part2 := calc_distance(prog)

	fmt.printfln("part 1: %v\npart 2: %v", part1, part2)
}
calc_distance :: proc(prog: []u8) -> (distance: int = 0) {
	curr := color_map['r']
	for ch in prog {
		next := cast(int)ch
		if next == curr {
			distance += 6
			continue
		}
		if next > curr {
			distance += next - curr
		}
		else {
			distance += 6 - (curr - next)
		}
		curr = next
	}
	return
}
