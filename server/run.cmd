@echo off
cd /d "%~dp0"
if not exist build\classes (
    call build.cmd
)
java -cp build\classes datetimechecker.server.DateTimeCheckerServer
