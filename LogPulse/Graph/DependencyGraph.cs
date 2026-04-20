namespace LogPulse.Graph
{
    public class DependencyGraph
    {
        private readonly Dictionary<string, List<string>> graph = new();

        public void AddDependency(string from, string to)
        {
            if (!graph.ContainsKey(from))
            {
                graph[from] = new List<string>();
            }
            graph[from].Add(to);
        }

        public bool HasCycle()
        {
            var visited = new HashSet<string>();
            var recursionStack = new HashSet<string>();
            foreach (var node in graph.Keys)
            {
                if (Detect(node, visited, recursionStack))
                {
                    return true;
                }
            }
            return false;
        }

        private bool Detect(string node, HashSet<string> visited, HashSet<string> recursionStack)
        {
            if (recursionStack.Contains(node))
            {
                return true;
            }
            if (visited.Contains(node))
            {
                return false;
            }
            visited.Add(node);
            recursionStack.Add(node);
            if (graph.ContainsKey(node))
            {
                foreach (var neighbor in graph[node])
                {
                    if (Detect(neighbor, visited, recursionStack))
                    {
                        return true;
                    }
                }
            }
            recursionStack.Remove(node);
            return false;
        }
    }
}