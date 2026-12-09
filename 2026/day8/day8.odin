package main
import "core:fmt"
import "core:slice"
import "core:strconv"
import "core:strings"

input_str := #load("./day8_input", string)
// input_str := "Seed: abcde\nPassword start: 60\nPassword length: 8"
main :: proc() {
	part1, part2: string
	a := parse()
	part1=getpass(a)
	// a.start += 100000000000000
	// part2 = getpass(a)
	fmt.printfln("part 1: %v\npart 2: %v", part1, part2)
}
getpass :: proc(a: Args) -> string {
	b := strings.builder_make()
	strings.write_string(&b, a.seed)
	for i := 1; len(b.buf[:]) < (a.start + a.len); i += 1 {
		j := i - 1
		s := b.buf[j:j + i]
		#reverse for i in s {
			strings.write_byte(&b, i)
		}
	}
	pass := string(b.buf[:])[a.start:a.start + a.len]
	return pass
}
Args :: struct {
	seed:       string,
	start, len: int,
}
parse :: proc() -> Args {
	input := strings.split_lines(input_str)
	a: Args
	for s, i in input {
		last := slice.last(strings.split(s, " "))
		switch i {
		case 0:
			a.seed = last
		case 1:
			a.start, _ = strconv.parse_int(last)
			a.start -= 1
		case 2:
			a.len, _ = strconv.parse_int(last)
		}
	}
	return a
}
