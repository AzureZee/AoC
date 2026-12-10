package main
import "core:container/queue"
import "core:fmt"
import "core:slice"
import "core:strings"

puzzle_input := #load("./day10_input", string)
main :: proc() {
	part1, part2: int = 1, 1
	regions := parse_all_regions(puzzle_input)

	for r in regions {
		count := 0
		for robot in r.robots {
			count += bfs(r.rmap, robot)
		}
		part1 *= count
	}
	fmt.printfln("part 1: %v\npart 2: %v", part1, part2)
}

Visited :: map[Pos]struct{}
bfs :: proc(m: RegionMap, robot: Pos) -> int {
	temp := context.temp_allocator
	q: queue.Queue(Pos)
	queue.init(&q, allocator = temp)
	moves := make([dynamic]Pos, temp)
	parent := make(map[Pos]Pos, temp)
	visited := make(Visited, temp)
	defer free_all(temp)

	queue.push_back(&q, robot)
	parent[robot] = {-1, -1}
	count := 0
	in_shelter: bool
	shelter_parent: Pos
	for {
		clear(&moves)
		pos := queue.pop_front(&q)
		if ok := pos in visited; !ok {
			visited[pos] = {}
			in_shelter = emit_moves(&moves, m, pos, visited)
			if in_shelter {
				shelter_parent = pos
				break
			}
			for new, i in moves {
				parent[new] = pos
				queue.push_back(&q, new)
			}
		}
	}
	par := shelter_parent
	for par != {-1, -1} {
		count += 1
		par = parent[par]
	}
	return count
}
Move_D :: Pos{+1, 0}
Move_U :: Pos{-1, 0}
Move_R :: Pos{0, +1}
Move_L :: Pos{0, -1}
Instructions :: [4]Pos{Move_D, Move_U, Move_R, Move_L}

emit_moves :: proc(
	buf: ^[dynamic]Pos,
	m: RegionMap,
	p: Pos,
	visited: Visited,
) -> (
	in_shelter: bool,
) {
	for i in Instructions {
		next := Pos{i.r + p.r, i.c + p.c}
		if ok := next in visited; ok {
			continue
		}
		t := m[next.r][next.c]
		switch t {
		case 'S':
			in_shelter = true
			return
		case '.':
			append(buf, next)
		case:
			continue
		}
	}
	return
}

Tile :: rune
RegionMap :: [dynamic][dynamic]Tile
Pos :: struct {
	r, c: int,
}
Robots :: [dynamic]Pos
Region :: struct {
	rmap:   RegionMap,
	robots: Robots,
}

parse_all_regions :: proc(str: string) -> []Region {
	sep := strings.contains_any(str, "\r") ? "\r\n\r\n" : "\n\n"
	regions := strings.split(str, sep)
	regions = slice.filter(regions, proc(s: string) -> bool {return s != ""})
	res := make([dynamic]Region, len(regions))
	for r, i in regions {
		res[i] = parse_region(r)
	}
	return res[:]
}
parse_region :: proc(region: string) -> Region {
	rows := strings.split_lines(region)
	rows = slice.filter(rows, proc(s: string) -> bool {return s != ""})
	rmap := make(RegionMap, len(rows))
	robots := make(Robots)
	for cols, r in rows {
		tiles := make([dynamic]Tile, len(cols))
		rmap[r] = tiles
		for t, c in cols {
			pos := Pos{r, c}
			rmap[r][c] = t
			if t == '@' {append(&robots, pos)}
		}
	}
	return {rmap, robots}
}

example := `###################
#@#...#@....#@....#
#.#.#.#.###.#.#####
#...#.#.#.#.#.#...#
#.#####.#.#.#.#.#.#
#....S#...#S#...#S#
###################

#########################
#@..#.#@....#@..#.#@....#
#.###.#.#####.#.#.#####.#
#.....#.#...#.#.#.#.#...#
#####.#.#.###.###.#.#.###
#....S#....S#....S#....S#
#########################

#########################
#@..#...#@....#.#@......#
#.#.#.#.#.#####.#.#.#####
#.#...#.#.#.....#.#.....#
#.#######.#.###.#.#####.#
#...#...#.#...#.#.#...#.#
#.#.#.###.###.#.#.###.#.#
#.#....S#.....#S#...#..S#
#########################
`
