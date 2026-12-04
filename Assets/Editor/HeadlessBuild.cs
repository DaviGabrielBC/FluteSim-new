using System.Linq;
using UnityEditor;
using UnityEditor.Build.Reporting;

/// <summary>
/// Builds a Windows player of the simulator from the command line, without opening the Editor window:
/// Unity.exe -batchmode -quit -projectPath <FluteSim folder> -executeMethod HeadlessBuild.Build -buildName FluteSimA
/// The player goes to Builds/<buildName>/. Copies that run in parallel need different -buildName values,
/// because PlayerPrefs (used to pass parameters between scenes) are stored per product name.
/// </summary>
public static class HeadlessBuild
{
    public static void Build()
    {
        string buildName = CommandLineArgs.GetString("-buildName", "FluteSimHeadless");
        string buildFolder = CommandLineArgs.GetString("-buildFolder", "Builds/" + buildName);
        string[] scenes = EditorBuildSettings.scenes.Where(scene => scene.enabled).Select(scene => scene.path).ToArray();

        // the product name is changed only for this build, so the Editor keeps its own PlayerPrefs
        string originalProductName = PlayerSettings.productName;
        PlayerSettings.productName = buildName;
        BuildReport report;
        try
        {
            report = BuildPipeline.BuildPlayer(scenes, buildFolder + "/" + buildName + ".exe",
                BuildTarget.StandaloneWindows64, BuildOptions.None);
        }
        finally
        {
            PlayerSettings.productName = originalProductName;
        }

        if (report.summary.result != BuildResult.Succeeded)
            EditorApplication.Exit(1);
    }
}
