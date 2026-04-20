using Microsoft.Extensions.Logging;


using ILoggerFactory factory = LoggerFactory.Create(builder => builder.AddConsole());
ILogger logger = factory.CreateLogger("Program");
Random rand = new Random();
for (int i = 0; i < 100; i++)
{
     // Choosing the size of string
    // Using Next() string
    int stringlen = rand.Next(4, 10);
    int randValue;
    string str = "";
    char letter;


    for (int j = 0; j < stringlen; j++)
    {

        // Generating a random number.
        randValue = rand.Next(0, 26);

        // Generating random character by converting
        // the random number into character.
        letter = Convert.ToChar(randValue + 65);

        // Appending the letter to string.
        str = str + letter;
    }
    logger.LogInformation(str);

    logger.Log(LogLevel.Information, "Generated string: {str}", str);

}

