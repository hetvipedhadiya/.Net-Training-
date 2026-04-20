using System;
using System.IO;
using System.Security.Cryptography;
using System.Text;

class Program
{
    static void Main(string[] args)
    {
        try
        {
            Console.WriteLine("=== FILE ENCRYPTION / DECRYPTION (IN-PLACE) ===");

            Console.Write("Enter file path: ");
            string? filePath = Console.ReadLine();

            if (!File.Exists(filePath))
            {
                Console.WriteLine(" File not found.");
                return;
            }

            Console.Write("Encrypt or Decrypt (E/D): ");
            string choice = Console.ReadLine().ToUpper();

            string originalKeyString = "mySecretKey21";

            if (choice == "E")
            {
                byte[] key = GenerateKey(originalKeyString);

                Console.WriteLine($"Encryption Key: {originalKeyString}");

                byte[] fileData = File.ReadAllBytes(filePath);
                byte[] encryptedData = EncryptData(fileData, key);

                File.WriteAllBytes(filePath, encryptedData);

                Console.WriteLine("File encrypted successfully (same file updated)");
            }
            else if (choice == "D")
            {
                Console.Write("Enter decryption key: ");
                string? userKeyString = Console.ReadLine();

                if (userKeyString != originalKeyString)
                {
                    Console.WriteLine("Incorrect key! Decryption failed.");
                    return;
                }

                byte[] key = GenerateKey(userKeyString);

                byte[] fileData = File.ReadAllBytes(filePath);
                byte[] decryptedData = DecryptData(fileData, key);

                File.WriteAllBytes(filePath, decryptedData);

                Console.WriteLine("File decrypted successfully (same file updated)");
            }
            else
            {
                Console.WriteLine("Invalid choice.");
            }
        }
        catch (Exception ex)
        {
            Console.WriteLine("Error:");
            Console.WriteLine(ex.Message);
        }
    }

    static byte[] GenerateKey(string keyString)
    {
        return SHA256.Create().ComputeHash(Encoding.UTF8.GetBytes(keyString));
    }

    static byte[] EncryptData(byte[] data, byte[] key)
    {
        using Aes aes = Aes.Create();
        aes.Key = key;
        aes.GenerateIV();

        using MemoryStream ms = new MemoryStream();

        // prepend IV
        ms.Write(aes.IV, 0, aes.IV.Length);

        using (CryptoStream cs = new CryptoStream(ms, aes.CreateEncryptor(), CryptoStreamMode.Write))
        {
            cs.Write(data, 0, data.Length);
        }

        return ms.ToArray();
    }

    static byte[] DecryptData(byte[] data, byte[] key)
    {
        using Aes aes = Aes.Create();
        aes.Key = key;

        byte[] iv = new byte[16];
        Array.Copy(data, 0, iv, 0, iv.Length);
        aes.IV = iv;

        using MemoryStream msInput = new MemoryStream(data, iv.Length, data.Length - iv.Length);
        using CryptoStream cs = new CryptoStream(msInput, aes.CreateDecryptor(), CryptoStreamMode.Read);
        using MemoryStream msOutput = new MemoryStream();

        cs.CopyTo(msOutput);

        return msOutput.ToArray();
    }
}