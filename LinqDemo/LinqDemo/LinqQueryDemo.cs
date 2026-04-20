public class LinqQueryDeMO
{
    public static void Main()
    {
        string[] names = { "Alice", "Bob", "Charlie", "David", "Eve" };

        // LINQ query to select names that start with 'A'
        var query = from name in names
                    where name.StartsWith("A")
                    select name;

        // Execute the query and print the results
        foreach (var name in query)
        {
            Console.WriteLine(name);
        }
    }
}