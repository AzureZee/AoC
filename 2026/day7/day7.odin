package main
import "core:fmt"
import "core:slice"
import "core:strconv"
import "core:strings"

input_str := #load("./day7_input", string)

Vec2 :: struct {
	x, y: int,
}
M: LocMap
main :: proc() {
	part1, part2: Vec2
	M = parse()
	part1 = find_loc("SHOVEL")
	fmt.printfln("part 1: %v,%v\npart 2: %v,%v", part1.x, part1.y, part2.x, part2.y)
}
find_loc :: proc(id: ID) -> Vec2 {
	switch l in M[id] {
	case Abs:
		return l
	case Rel:
		dt := l.dt
		abs := find_loc(l.from)
		return {dt.x + abs.x, dt.y + abs.y}
	case Between:
		abs1 := find_loc(l[0])
		abs2 := find_loc(l[1])
		return {(abs1.x + abs2.x) / 2, (abs1.y + abs2.y) / 2}

	}
	return {}
}

parse :: proc() -> LocMap {
	input := strings.split_lines(input_str)
	M := make(LocMap)
	for s in input {
		if s == "" {continue}
		w := strings.split(s, " ")
		id := w[0]
		last := slice.last(w)
		switch w[2] {
		case "at":
			M[id] = parse_pos(last)
		case "between":
			M[id] = Between{w[3], last}
		case:
			M[id] = Rel{parse_pos(w[2]), last}
		}
	}
	return M
	parse_pos :: proc(s: string) -> Vec2 {
		pos := strings.split(s, ",")
		x, _ := strconv.parse_int(pos[0])
		y, _ := strconv.parse_int(pos[1])
		return {x, y}
	}
}
LocMap :: map[ID]Loc
Loc :: union {
	Abs,
	Rel,
	Between,
}
ID :: string
Abs :: Vec2
Between :: [2]ID
Rel :: struct {
	dt:   Vec2,
	from: ID,
}
