@echo off
cd /d "%~dp0"
if not exist build\classes mkdir build\classes
javac -d build\classes src\datetimechecker\server\*.java
