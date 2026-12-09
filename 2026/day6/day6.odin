package main
import "core:container/queue"
import "core:fmt"
import "core:slice"
import "core:strconv"
import "core:strings"

input_str := #load("./day6_input", string)

main :: proc() {
	part1: int
	part2: Vec2
	adj := parse_adj()
	coords, center := canonical_coord(adj)
	part1 = center
	c := [3]Vec2{coords[1], coords[2], coords[3]}
	t := [3]Vec2{{47, 30}, {29, 59}, {56, 35}}
	M := matrix_slove(c, t)
	part2 = affine_transform(M, coords[2026])

	fmt.printfln("part 1: %v\npart 2: %v,%v", part1, part2.x, part2.y)
}
AffineMatrix :: struct {
	a, b, d, e: int, //
	c, f:       int, //
	det:        int, //determinant
}
affine_transform :: proc(M: AffineMatrix, v: Vec2) -> Vec2 {
	a, b, d, e, c, f, det := **M
	x, y := **v
	return {x = (a * x + b * y + c) / det, y = (d * x + e * y + f) / det}

}
matrix_slove :: proc(c, t: [3]Vec2) -> (M: AffineMatrix) {
	Mat2x2 :: struct {
		a, b, d, e: int,
	}
	ConstB :: struct {
		p, q: int,
	}
	det :: proc(A: Mat2x2) -> int {
		a, b, d, e := **A
		return a * e - b * d
	}
	c1, c2, c3 := **c
	t1, t2, t3 := **t
	B_ab := ConstB{t2.x - t1.x, t3.x - t1.x}
	B_de := ConstB{t2.y - t1.y, t3.y - t1.y}
	A := Mat2x2 {
		a = c2.x - c1.x,
		d = c3.x - c1.x,
		b = c2.y - c1.y,
		e = c3.y - c1.y,
	}
	M = {
		a   = det({a = B_ab.p, d = B_ab.q, b = A.b, e = A.e}),
		d   = det({a = B_de.p, d = B_de.q, b = A.b, e = A.e}),
		b   = det({a = A.a, d = A.d, b = B_ab.p, e = B_ab.q}),
		e   = det({a = A.a, d = A.d, b = B_de.p, e = B_de.q}),
		det = det(A),
	}
	M.c = t1.x * M.det - (M.a * c1.x + M.b * c1.y)
	M.f = t1.y * M.det - (M.d * c1.x + M.e * c1.y)
	return
}
Corner :: struct {
	using v: ^Vertex,
	dist:    int,
}
get_4_corners :: proc(adj: Adj) -> []Corner {
	corners: [dynamic]Corner
	for _, v in adj {
		if len(v.neighbors) == 2 {
			append(&corners, {v, 0})
		}
	}
	v_order :: proc(a, b: Corner) -> bool {
		return a.id < b.id
	}
	slice.sort_by(corners[:], v_order)
	return corners[:]
}
Vec2 :: struct {
	x, y: int,
}
Coords :: map[ID]Vec2
canonical_coord :: proc(adj: Adj) -> (coords: Coords, center: ID) {
	q: queue.Queue(^Vertex)
	queue.init(&q)
	d: [4]map[ID]Distance

	corners := get_4_corners(adj)
	d[0] = bfs_vertex(&q, corners[0].v)
	for &c in corners {
		c.dist = d[0][c.id]
	}
	slice.sort_by(corners[:], proc(a, b: Corner) -> bool {
		return a.dist < b.dist
	})
	// other corners
	for c, i in corners[1:] {
		d[i + 1] = bfs_vertex(&q, c)
	}
	coords = make(Coords)
	// len := d[0][corners[1].id]
	// S = len
	// C00 = (0,0)     C10 = (S,0)
	// C01 = (0,S)     C11 = (S,S)
	// 对任意灯 v = (x,y)，四个方程:
	// d00 = x + y                      ← 到左下角
	// d10 = (S-x) + y                  ← 到右下角
	// d01 = x + (S-y)                  ← 到左上角
	// d11 = (S-x) + (S-y)              ← 到右上角
	// 两个未知数 x,y 难搞, 但是注意到 d10&d01 各有(-x)&(-y)
	// d00 + d01 = (x+y) + (x+S-y) = S + 2x => x = (d00 + d01 - S) / 2
	// d00 + d10 = (x+y) + (S-x+y) = S + 2y => y = (d00 + d10 - S) / 2
	// ^------------------------------------------^ C00 on (0,0)
	// d00 + x:d01/y:d10 - x:d10/y:d01 - d11 / 2 => now grid center on (0,0)
	for id in adj {
		base := d[0][id] - d[3][id]
		x := (base + d[1][id] - d[2][id]) / 2
		y := (base + d[2][id] - d[1][id]) / 2
		if x == 0 && y == 0 {center = id}
		coords[id] = {x, y}
	}
	return
}
ID :: int
Distance :: int
BfsResult :: map[ID]Distance
bfs_vertex :: proc(q: ^queue.Queue(^Vertex), S: ^Vertex) -> BfsResult {
	res := make(BfsResult)
	queue.push_back(q, S)
	defer queue.clear(q)
	res[S.id] = 0
	for queue.len(q^) != 0 {
		len := queue.len(q^)
		for _ in 0 ..< len {
			v := queue.pop_front(q)
			for nb in v.neighbors {
				if ok := nb.id in res; !ok {
					res[nb.id] = res[v.id] + 1
					queue.push_back(q, nb)
				}
			}
		}
	}
	return res
}
Vertex :: struct {
	neighbors: [dynamic; 4]^Vertex,
	id:        int,
}
Adj :: map[int]^Vertex
parse_adj :: proc() -> (adj: Adj) {
	input := strings.split_lines(input_str)
	adj = make(Adj)

	for s in input {
		if s == "" {continue}
		pair := strings.split(s, "-")
		cur := insert_v(&adj, pair[0])
		neighbors := pair[1]
		for nbid in strings.split_iterator(&neighbors, ",") {
			nb := insert_v(&adj, nbid)
			append(&nb.neighbors, cur)
			append(&cur.neighbors, nb)
		}
	}
	return
	insert_v :: proc(adj: ^Adj, idstr: string) -> (V: ^Vertex) {
		id, _ := strconv.parse_int(idstr)
		if v, ok := adj[id]; ok {
			V = v
		} else {
			V, _ = new(Vertex)
			V.id = id
			adj[id] = V
		}
		return
	}
}
