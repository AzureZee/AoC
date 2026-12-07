#+feature dynamic-literals
#+feature using-stmt
package main
import "core:container/queue"
import "core:fmt"
import "core:slice"
import "core:strconv"
import "core:strings"

input_str := #load("./day6_input", string)
// input_str := """
// 	7-8
// 	6-9,8
// 	1-4,6
// 	5-7,6,2
// 	9-2,4
// 	3-1
// 	8-3
// 	"""


main :: proc() {
	part1, part2: int
	adj, maxid := parse()
	verties, _ := slice.map_values(adj)
	slice.sort(verties)
	corners: [dynamic; 4]^Vertex
	for v in verties {
		if len(v.neighbors) == 2 {
			append(&corners, v)
		}
	}

	q: queue.Queue(^Vertex)
	queue.init(&q)
	dist := make([]int, maxid + 1)
	next: for S in verties {
		slice.fill(dist, -1)
		dist[S.id] = 0
		queue.push_back(&q, S)
		for queue.len(q) != 0 {
			len := queue.len(q)
			for _ in 0 ..< len {
				v := queue.pop_front(&q)
				for nb in v.neighbors {
					if dist[nb.id] == -1 {
						dist[nb.id] = dist[v.id] + 1
						queue.push_back(&q, nb)
					}
				}
			}
		}
		tmp := dist[corners[0].id]
		for cor in corners[1:] {
			if tmp != dist[cor.id] {
				queue.clear(&q)
				continue next
			}
		}
		part1 = S.id
		break
	}

	fmt.printfln("part 1: %v\npart 2: %v", part1, part2)
}
Vertex :: struct {
	neighbors: [dynamic; 4]^Vertex,
	id:        int,
}
vertex_new :: proc(id: int) -> ^Vertex {
	n, _ := new(Vertex)
	n.id = id
	return n
}
parse :: proc() -> (adj: map[int]^Vertex, maxid: int) {
	input := strings.split_lines(input_str)
	adj = make(map[int]^Vertex)

	outloop: for s in input {
		if s == "" {continue}
		for c, i in s {
			if c == '-' {
				cur: ^Vertex
				id, _ := strconv.parse_int(s[:i])
				maxid = max(id, maxid)
				if v, ok := adj[id]; ok {
					cur = v
				} else {
					cur = vertex_new(id)
					adj[id] = cur
				}
				neighbors := s[i + 1:]
				for nbid in strings.split_iterator(&neighbors, ",") {
					nb: ^Vertex
					id, _ := strconv.parse_int(nbid)
					maxid = max(id, maxid)
					if v, ok := adj[id]; ok {
						nb = v
					} else {
						nb = vertex_new(id)
						adj[id] = nb
					}
					append(&nb.neighbors, cur)
					append(&cur.neighbors, nb)
				}
				continue outloop
			}
		}
	}
	return
}
