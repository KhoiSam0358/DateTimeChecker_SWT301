@echo off
cd /d "%~dp0"
if not exist build\DateTimeChecker.jar (
    call build.cmd
)
java -jar build\DateTimeChecker.jar
