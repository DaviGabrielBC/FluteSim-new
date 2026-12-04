using System;
using System.Globalization;

/// <summary>
/// Reads optional "-name value" arguments given to a standalone build, e.g.
/// FluteSimA.exe -batchmode -nographics -rates 4,8 -executions 10
/// In the Editor these arguments are absent, so every getter returns its default.
/// </summary>
public static class CommandLineArgs
{
    public static string GetString(string name, string defaultValue = null)
    {
        string[] args = Environment.GetCommandLineArgs();
        for (int i = 0; i < args.Length - 1; i++)
        {
            if (string.Equals(args[i], name, StringComparison.OrdinalIgnoreCase))
                return args[i + 1];
        }
        return defaultValue;
    }

    public static int GetInt(string name, int defaultValue)
    {
        string value = GetString(name);
        return value == null ? defaultValue : int.Parse(value, CultureInfo.InvariantCulture);
    }

    public static float GetFloat(string name, float defaultValue)
    {
        string value = GetString(name);
        return value == null ? defaultValue : float.Parse(value, CultureInfo.InvariantCulture);
    }

    // comma-separated list, e.g. "-rates 4,8,12"; null when the argument is absent
    public static float[] GetFloats(string name)
    {
        string value = GetString(name);
        if (value == null)
            return null;

        string[] parts = value.Split(',');
        float[] values = new float[parts.Length];
        for (int i = 0; i < parts.Length; i++)
            values[i] = float.Parse(parts[i], CultureInfo.InvariantCulture);
        return values;
    }
}
