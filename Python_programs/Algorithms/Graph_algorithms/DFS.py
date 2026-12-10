edges = [
    ('A', 'B'),
    ('A', 'C'),
    ('B', 'D'),
    ('B', 'E'),
    ('C', 'E'),
    ('C', 'F'),
    ('D', 'G'),
    ('E', 'G'),
    ('F', 'H'),
    ('G', 'H')
]


def adjacency_matrix(edge_list):
    # 1. Collect unique vertices.
    vertices = set()
    for source, target in edge_list:
        vertices.add(source)
        vertices.add(target)

    # 2. Sort the vertices so A=0, B=1, C=2, and so on.
    sorted_vertices = sorted(vertices)
    vertex_to_index = {
        vertex: index for index, vertex in enumerate(sorted_vertices)
    }

    # 3. Initialize an empty N x N matrix filled with zeroes.
    size = len(sorted_vertices)
    matrix = [[0] * size for _ in range(size)]

    # 4. Mark directed edges in the matrix.
    for source, target in edge_list:
        source_index = vertex_to_index[source]
        target_index = vertex_to_index[target]
        matrix[source_index][target_index] = 1

    return vertex_to_index, matrix


vertex_indices, test_matrix = adjacency_matrix(edges)

print("--- Vertex indices ---")
for vertex, index in vertex_indices.items():
    print(f"Vertex {vertex} -> {index}")

print("\n--- Adjacency matrix ---")
for row in test_matrix:
    print(row)


def adjacency_list(edge_list):
    graph = {}
    for source, target in edge_list:
        graph.setdefault(source, []).append(target)
        graph.setdefault(target, [])
    return dict(sorted(graph.items()))


print()
adjacency = adjacency_list(edges)
print(adjacency)
print("=================== DFS =====================")


def dfs(graph, start, visited=None):
    if visited is None:
        visited = set()

    visited.add(start)
    for neighbor in graph[start]:
        if neighbor not in visited:
            dfs(graph, neighbor, visited)
    return visited


def contains_cycle(graph, start, visited=None, current_path=None):
    if visited is None:
        visited = set()
    if current_path is None:
        current_path = set()

    visited.add(start)
    current_path.add(start)

    for neighbor in graph.get(start, []):
        if neighbor in current_path:
            return True
        if neighbor not in visited and contains_cycle(graph, neighbor, visited, current_path):
            return True

    current_path.remove(start)
    return False


def has_cycle(graph):
    visited = set()
    for vertex in graph:
        if vertex not in visited and contains_cycle(graph, vertex, visited):
            return True
    return False


def is_connected(graph):
    for vertex in graph:
        visited = dfs(graph, vertex)
        if len(visited) == len(graph):
            return True
    return False


print(is_connected(adjacency))
