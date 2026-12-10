def prim(graph, start_node):
    visited = []
    mst = []

    # Start at the selected vertex.
    visited.append(start_node)

    # Continue until every vertex has been visited.
    while len(visited) < len(graph):
        smallest_cost = None
        smallest_from = None
        smallest_to = None

        # Find the cheapest edge leaving the visited set.
        for node in visited:
            for neighbor in graph[node]:
                if neighbor not in visited:
                    cost = graph[node][neighbor]

                    if smallest_cost is None or cost < smallest_cost:
                        smallest_cost = cost
                        smallest_from = node
                        smallest_to = neighbor

        # If no new edge was found, the graph may be disconnected.
        if smallest_to is None:
            break

        # Add the new vertex and edge to the minimum spanning tree.
        visited.append(smallest_to)
        mst.append((smallest_from, smallest_to, smallest_cost))

    return mst


# Example graph
graph = {
    'A': {'B': 4, 'C': 2},
    'B': {'A': 4, 'C': 1, 'D': 5},
    'C': {'A': 2, 'B': 1, 'D': 8},
    'D': {'B': 5, 'C': 8}
}

result = prim(graph, 'A')
print("Minimum Spanning Tree:", result)
