package main
import "core:fmt"
import "core:slice"
import "core:strconv"
import "core:strings"

input_str := #load("./day1_input", string)
CounterMap :: map[string]int
Counter :: slice.Map_Entry(string, int)

main :: proc() {
	input := strings.split_lines(input_str)
	m := make(CounterMap)
	for str in input {
		if str == "" {continue}
		ok := str in m
		if ok {
			m[str] += 1
		} else {
			m[str] = 1
		}
	}
	ms, _ := slice.map_entries(m)
	slice.reverse_sort_by(ms, proc(a, b: Counter) -> bool {
		return a.value < b.value
	})

	end := len(ms) - 1
	part1 := 1; part2 := 1
	for i in 0 ..= 2 {
		n1, _ := strconv.parse_int(ms[i].key, 10)
		n2, _ := strconv.parse_int(ms[end - i].key, 10)
		part1 *= n1; part2 *= n2
	}
	fmt.printfln("part 1: %v\npart 2: %v", part1, part2)
}
