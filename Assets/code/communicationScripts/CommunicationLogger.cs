using System;
using System.Collections.Generic;
using System.Linq;
using System.Text;
[Serializable]
public class CommunicationLogger
{
        public List<CommunicationLogEntry> logs;
        public CommunicationLogger()
        {
             logs = new List<CommunicationLogEntry>();
        }
    }

