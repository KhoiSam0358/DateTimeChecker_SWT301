@echo off
cd /d "%~dp0"
if not exist build\classes mkdir build\classes
javac -d build\classes src\datetimechecker\desktop\*.java
set "JAR_EXE=jar"
if exist "%JAVA_HOME%\bin\jar.exe" set "JAR_EXE=%JAVA_HOME%\bin\jar.exe"
if exist "C:\Program Files\Java\jdk-25\bin\jar.exe" set "JAR_EXE=C:\Program Files\Java\jdk-25\bin\jar.exe"
if exist "C:\Program Files\Java\jdk-21\bin\jar.exe" set "JAR_EXE=C:\Program Files\Java\jdk-21\bin\jar.exe"
"%JAR_EXE%" --create --file build\DateTimeChecker.jar --main-class datetimechecker.desktop.DateTimeCheckerApp -C build\classes .
