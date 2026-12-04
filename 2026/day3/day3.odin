#+feature dynamic-literals
#+feature using-stmt
package main
import "core:fmt"
import "core:strings"

input_str := #load("./day3_input", string)
main :: proc() {
	input := strings.split_lines(input_str)
	max := len(input[0]) // Max square length
	part1 := 0
	part2 := 0
	// all_possible_squares := 0
	for l in 1 ..< max {
		// grid_aligned := sqr(max - l)
		// rotated := grid_aligned * (l - 1)
		// all_possible_squares += grid_aligned + rotated
		for y in 0 ..< max - l {
			for x in 0 ..< max - l {
				// grid-aligned
				// 1-2
				// 3-4
				y1 := y; x1 := x
				y2 := y; x2 := x + l
				y3 := y + l; x3 := x
				y4 := y + l; x4 := x + l
				cor1 := input[y1][x1] == '#'
				cor2 := input[y2][x2] == '#'
				cor3 := input[y3][x3] == '#'
				cor4 := input[y4][x4] == '#'
				if cor1 && cor2 && cor3 && cor4 {
					part1 += 1
				}
				if l < 2 { continue }
				for i in 1 ..< l {
					// rotated
					cor1 = input[y1][x1 + i] == '#'
					cor4 = input[y4][x4 - i] == '#'
					cor2 = input[y2 + i][x2] == '#'
					cor3 = input[y3 - i][x3] == '#'
					if cor1 && cor2 && cor3 && cor4 {
						part2 += 1
					}
				}
			}
		}
	}
	part2 += part1
	fmt.printfln("part 1: %v\npart 2: %v", part1, part2)
}
sqr :: proc(n: int) -> int {
	return n * n
}
