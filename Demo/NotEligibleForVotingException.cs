using System;

public class NotEligibleForVotingException : Exception
{
    public NotEligibleForVotingException(string message) : base(message)
    {
    }
}


public class VotingSystem
{
    public void CheckEligibility(int age)
    {
        if (age < 18)
        {
            throw new NotEligibleForVotingException("Age must be 18 or above.");
        }

        Console.WriteLine("You are eligible to vote ✅");
    }
}