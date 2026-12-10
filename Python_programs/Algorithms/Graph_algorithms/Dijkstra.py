import heapq


graph_edges = [
    (0, 1, 5),
    (0, 2, 8),
    (1, 2, 2),
    (1, 3, 9),
    (2, 3, 4)
]


def build_adjacency_list(edge_list):
    graph = {}
    for source, target, weight in edge_list:
        graph.setdefault(source, []).append([target, weight])
        graph.setdefault(target, [])
    return graph


graph = build_adjacency_list(graph_edges)

print("Full adjacency list:")
for vertex in sorted(graph):
    print(f"  {vertex}: {graph[vertex]}")
print()


def dijkstra(graph, start):
    distances = {vertex: float('inf') for vertex in graph}
    distances[start] = 0
    parents = {start: None}
    heap = [(0, start)]

    while heap:
        current_distance, vertex = heapq.heappop(heap)
        if current_distance > distances[vertex]:
            continue

        for neighbor, weight in graph.get(vertex, []):
            new_distance = distances[vertex] + weight
            if new_distance < distances[neighbor]:
                distances[neighbor] = new_distance
                heapq.heappush(heap, (new_distance, neighbor))
                parents[neighbor] = vertex

    paths = {}
    for vertex, distance in distances.items():
        if distance == float('inf'):
            continue
        path = [vertex]
        current = parents.get(vertex)
        while current is not None:
            path.append(current)
            current = parents[current]
        paths[vertex] = path[::-1]

    return distances, paths


distances, paths = dijkstra(graph, 0)
print("Distances:", distances)
print("Paths:", paths)


def build_weighted_list(edge_list):
    graph = {}
    for source, target, weight in edge_list:
        print(source, target, weight)
        graph.setdefault(source, []).append((target, weight))
        graph.setdefault(target, [])
    return graph


weighted_graph = build_weighted_list(graph_edges)
print(weighted_graph)


def dijkstra_without_heap(graph, start, end):
    distances = {vertex: float('inf') for vertex in graph}
    visited = set()
    distances[start] = 0

    while True:
        current_vertex = None
        smallest_distance = float('inf')

        for vertex, distance in distances.items():
            if vertex not in visited and distance < smallest_distance:
                smallest_distance = distance
                current_vertex = vertex

        if current_vertex is None:
            break
        if current_vertex == end:
            return distances[current_vertex]

        visited.add(current_vertex)
        for neighbor, weight in graph.get(current_vertex, []):
            new_distance = distances[current_vertex] + weight
            if new_distance < distances[neighbor]:
                distances[neighbor] = new_distance

    return float('inf')


print(dijkstra_without_heap(weighted_graph, 0, 3))


def dijkstra_without_heap_full(graph, start):
    distances = {vertex: float('inf') for vertex in graph}
    distances[start] = 0
    visited = set()

    while True:
        current_vertex = None
        smallest_distance = float('inf')
        for vertex, distance in distances.items():
            if vertex not in visited and distance < smallest_distance:
                smallest_distance = distance
                current_vertex = vertex

        if current_vertex is None:
            break

        visited.add(current_vertex)
        for neighbor, weight in graph.get(current_vertex, []):
            new_distance = distances[current_vertex] + weight
            if new_distance < distances[neighbor]:
                distances[neighbor] = new_distance

    return distances


print(dijkstra_without_heap_full(weighted_graph, 0))
