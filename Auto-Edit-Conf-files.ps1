<#
.SYNOPSIS
    Automates the configuration of AzerothCore server files.

.DESCRIPTION
    This script automates the setup and modification of AzerothCore configuration files.
    It deletes existing .conf files, creates copies from .dist files, and then applies a series of specified find-and-replace edits to the new files.
    The script is designed to be easily configurable by modifying the $config array.

.NOTES
    Version: 1.3
    Author: Antares
    Creation Date: 2025-10-21
    Purpose/Change: Added optional backupPath parameter.
#>

#==========================================================================================================================================================================
# Variables
#==========================================================================================================================================================================

$ScriptName = $MyInvocation.MyCommand.Name
# $PSScriptRoot = Split-Path -Parent -Path $MyInvocation.MyCommand.Definition

#==========================================================================================================================================================================
# Functions
#==========================================================================================================================================================================

function Start-Log {
    try {
        $logDir = Join-Path -Path $PSScriptRoot -ChildPath "logs"
        if (-not (Test-Path -Path $logDir)) {
            New-Item -Path $logDir -ItemType Directory -Force | Out-Null
        }
        $logFile = Join-Path -Path $logDir -ChildPath "$($ScriptName)_$($CurrentDate).log"
        Start-Transcript -Path $logFile -Append
    }
    catch {
        Write-Host "An error occurred while starting the log: $($_.Exception.Message)" -ForegroundColor Red
    }
}

#==========================================================================================================================================================================
# Script Body
#==========================================================================================================================================================================

$UpdateFolder = "F:\Azerothcore\Update"
$UpdateFolderIndividualProgression = "F:\Azerothcore\Update Individual Progression"


try {
    $CurrentDate = Get-Date -Format "yyyyMMdd_HHmmss"
    Start-Log

    # Configuration for file edits
    # IMPORTANT: Update these paths to match your environment.
    # distFile: The full path to the .dist file.
    # confFile: The full path to the .conf file that will be created/modified.
    # backupPath (Optional): An additional path to copy the final .conf file to after modifications.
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
        },
        @{
            distFile = "$($UpdateFolder)\configs\modules\playerbots.conf.dist";
            confFile = "$($UpdateFolder)\configs\modules\playerbots.conf";
            # backupPath = "$($UpdateFolderIndividualProgression)\configs\modules"; # Optional: leave empty or remove if no backup is needed
            edits = @(
                @{ find = 'AiPlayerbot.MinRandomBots = 500'; replace = 'AiPlayerbot.MinRandomBots = 600' };
                @{ find = 'AiPlayerbot.MaxRandomBots = 500'; replace = 'AiPlayerbot.MaxRandomBots = 800' };
                @{ find = 'AiPlayerbot.BotActiveAlone = 100'; replace = 'AiPlayerbot.BotActiveAlone = 20' };
            )
        },
        @{
            distFile = "$($UpdateFolder)\configs\modules\mod_ahbot.conf.dist";
            confFile = "$($UpdateFolder)\configs\modules\mod_ahbot.conf";
            # backupPath = "$($UpdateFolderIndividualProgression)\configs\modules"; # Optional: leave empty or remove if no backup is needed
            edits = @(
                @{ find = 'AuctionHouseBot.EnableSeller = false'; replace = 'AuctionHouseBot.EnableSeller = true' };
                @{ find = 'AuctionHouseBot.ItemsPerCycle = 150'; replace = 'AuctionHouseBot.ItemsPerCycle = 100' };
                @{ find = 'AuctionHouseBot.ListingExpireTimeInSecondsMin = 900'; replace = 'AuctionHouseBot.ListingExpireTimeInSecondsMin = 1800' };
                @{ find = 'AuctionHouseBot.GUIDs = 0'; replace = 'AuctionHouseBot.GUIDs = 1' };
                @{ find = 'AuctionHouseBot.Buyer.Enabled = false'; replace = 'AuctionHouseBot.Buyer.Enabled = true' };
                @{ find = 'MaxItems = 15000'; replace = 'MaxItems = 20000' };
            )
        }
    )

    foreach ($fileConfig in $config) {
        $distPath = $fileConfig.distFile
        $confPath = $fileConfig.confFile
        $backupPath = $fileConfig.backupPath

        # Check for placeholder paths
        if ($distPath -eq "C:\path\to\your\azerothcore\worldserver.conf.dist" -or $confPath -eq "C:\path\to\your\azerothcore\worldserver.conf") {
            Write-Host "Warning: Please update the 'distFile' and 'confFile' paths in the script for '$($fileConfig.confFile)' to your actual file locations." -ForegroundColor Yellow
            continue
        }

        if (-not (Test-Path -Path $distPath)) {
            Write-Host "Error: Distribution file '$distPath' not found!" -ForegroundColor Red
            continue
        }

        if (Test-Path -Path $confPath) {
            Write-Host "`nDeleting existing configuration file: '$confPath'" -ForegroundColor Yellow
            Remove-Item -Path $confPath -Force
        }

        Write-Host "Creating new configuration file: '$confPath' from '$distPath'" -ForegroundColor Green
        Copy-Item -Path $distPath -Destination $confPath -Force

        Write-Host "Applying edits to '$($fileConfig.confFile)'..." -ForegroundColor Cyan
        $content = Get-Content -Path $confPath -Raw
        foreach ($edit in $fileConfig.edits) {
            if ($content -match [regex]::Escape($edit.find)) {
                $content = $content.Replace($edit.find, $edit.replace)
                Write-Host "  Replaced '$($edit.find)' with '$($edit.replace)'" -ForegroundColor Green
            }
            else {
                Write-Host "  Warning: Pattern '$($edit.find)' not found in '$($fileConfig.confFile)'" -ForegroundColor Yellow
            }
        }
        Set-Content -Path $confPath -Value $content -Force

        # Optional: Copy to backup path
        if (-not ([string]::IsNullOrEmpty($backupPath))) {
            try {
                $backupDir = Split-Path -Parent -Path $backupPath
                if (-not (Test-Path -Path $backupDir)) {
                    New-Item -Path $backupDir -ItemType Directory -Force | Out-Null
                }
                Copy-Item -Path $confPath -Destination $backupPath -Force
                Write-Host "Copied modified configuration to backup path: '$backupPath'" -ForegroundColor Magenta
            }
            catch {
                Write-Host "Error copying to backup path '$backupPath': $($_.Exception.Message)" -ForegroundColor Red
            }
        }
    }

    Write-Host "Script finished successfully." -ForegroundColor Green
}
catch {
    Write-Host "An error occurred (line $($_.InvocationInfo.ScriptLineNumber)): $($_.Exception.Message)" -ForegroundColor Red
}
finally {
    if ($transcriptStarted) {
        Stop-Transcript
    }
    pause
}