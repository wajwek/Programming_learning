from collections import deque

graph = {
    'A': ['B', 'C'],
    'B': ['D', 'E'],
    'C': ['F'],
    'D': [],
    'E': ['F'],  # E connects to F
    'F': []
}

def bfs(graph, start):
    # Keep visited nodes in a set to avoid infinite loops.
    visited = set()
    # Initialize the queue with the starting node.
    queue = deque([start])
    # Mark the starting node as visited.
    visited.add(start)

    print("BFS order:")

    while queue:  # Continue while the queue is not empty.
        node = queue.popleft()
        print(node, end=" ")

        # Check all neighbors of the current node.
        for neighbor in graph[node]:
            if neighbor not in visited:
                visited.add(neighbor)
                queue.append(neighbor)

# Run the traversal.
bfs(graph, 'A')
# Typical output: A B C D E F

print()
def bfs_second(arr, start):
    visited = set()
    queue = deque([start])
    visited.add(start)
    while queue:
        node = queue.popleft()
        for neighbor in arr[node]:
            if neighbor not in visited:
                queue.append(neighbor)
                visited.add(neighbor)

    print("Visited: ", visited)
bfs_second(graph, 'A')
