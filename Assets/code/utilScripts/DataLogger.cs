using System.Collections;
using System.Collections.Generic;
using System.IO;
using UnityEngine;

public class DataLogger : MonoBehaviour
{
    // Start is called before the first frame update
    void Start()
    {
        
    }

    // Update is called once per frame
    void Update()
    {
        
    }

    public static void saveDataIntoFile(string data, string fileName, string extension, string droneName = "")
    {
        //successfulDroneNumberDirectory = "SimulationResults/{numberOfDrones}-{numberOfDronesIndex / (numberOfExecutions * numberOfCases)}" 
        // Example: FilePath = SimulationResults/2000-0/accumulatedNumberOfCollisionsPerInterval-0.txt
        string FilePath = PlayerPrefs.GetString("successfulDroneNumberDirectory") + "/" + fileName + "-" + PlayerPrefs.GetInt("executionNumber");

        if (!string.IsNullOrEmpty(droneName))
            FilePath += "-" + droneName;

        FilePath += "." + extension;

        // "Using" statement ensures proper disposal of resources
        using (Stream stream = File.Open(FilePath, FileMode.Append, FileAccess.Write, FileShare.Read))
        using (StreamWriter streamWriter = new StreamWriter(stream))
        {
            streamWriter.WriteLine(data);
        }
    }
}
