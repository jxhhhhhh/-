@echo off
echo Downloading maven-wrapper.jar...

set WRAPPER_DIR=%~dp0.mvn\wrapper
set WRAPPER_JAR=%WRAPPER_DIR%\maven-wrapper.jar
set DOWNLOAD_URL=https://repo.maven.apache.org/maven2/io/takari/maven-wrapper/0.5.6/maven-wrapper-0.5.6.jar

if not exist "%WRAPPER_DIR%" mkdir "%WRAPPER_DIR%"

if exist "%WRAPPER_JAR%" (
    echo maven-wrapper.jar already exists.
) else (
    echo Downloading from %DOWNLOAD_URL%
    
    REM Try using certutil (built-in Windows tool)
    certutil -urlcache -split -f "%DOWNLOAD_URL%" "%WRAPPER_JAR%" >nul 2>&1
    
    if exist "%WRAPPER_JAR%" (
        echo Download successful!
    ) else (
        echo Failed to download using certutil.
        echo Please manually download from: %DOWNLOAD_URL%
        echo And save to: %WRAPPER_JAR%
        exit /b 1
    )
)

echo Maven Wrapper is ready!
echo You can now run: mvnw.cmd clean package -DskipTests
