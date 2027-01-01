Get-CimInstance Win32_Process -Filter "Name='wsl.exe' OR Name='wslservice.exe'" | Select-Object ProcessId, Name, CommandLine | Format-List
