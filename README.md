Install Powershell 7.
Clone this repository or download the zip file.

Edit the script (e.g.):

```
    $config = @(
        @{

            distFile = "$($UpdateFolder)\configs\worldserver.conf.dist";
            confFile = "$($UpdateFolder)\configs\worldserver.conf";
            # backupPath = "$($UpdateFolderIndividualProgression)\configs"; # Optional: specify a path to copy the modified confFile to
            edits = @(
                @{ find = 'DataDir = "."'; replace = 'DataDir = "data"' };
                @{ find = 'LogsDir = ""'; replace = 'LogsDir = "logs"' };
                @{ find = 'TempDir = ""'; replace = 'TempDir = "temp"' };
                @{ find = 'SourceDirectory = ""'; replace = 'SourceDirectory = "source/azerothCore"' };
                @{ find = 'MySQLExecutable = ""'; replace = 'MySQLExecutable = "mysql/bin/mysql.exe"' };
                @{ find = 'MapUpdate.Threads = 1'; replace = 'MapUpdate.Threads = 4' };
                @{ find = 'EnablePlayerSettings = 0'; replace = 'EnablePlayerSettings = 1' };
                @{ find = 'DBC.EnforceItemAttributes = 1'; replace = 'DBC.EnforceItemAttributes = 0' };
            )
        }
    )
```

In this case, the script will delete the worldserver.conf file, create a copy of the worldserver.conf.dist, rename it to "worldserver.conf" and then edit the file according to the "edits" array (e.g. replacing "DataDir = "."" with "DataDir = "data"").

You can add as many files and edits as you want.
