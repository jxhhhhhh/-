@echo off
chcp 65001 >nul
rem ── 以下路径请根据本机环境修改 ──
set JAVA_HOME=D:\java
set MVN="D:\java\IntelliJ IDEA 2025.3.2\plugins\maven\lib\maven3\bin\mvn.cmd"
set TOMCAT=E:\apache-tomcat-9.0.118
set PROJECT=E:\project\uml\partner\校园学习搭子匹配系统

echo ============================================
echo   校园学习搭子匹配系统 - 一键部署脚本
echo ============================================
echo.

echo [1/4] 编译打包...
cd /d "%PROJECT%"
%MVN% compile war:war
if errorlevel 1 (
    echo [错误] 编译失败，请检查代码！
    pause
    exit /b 1
)
echo [1/4] 编译成功 ✓

echo.
echo [2/4] 停止 Tomcat...
call %TOMCAT%\bin\shutdown.bat 2>nul
timeout /t 3 /nobreak >nul
echo [2/4] Tomcat 已停止 ✓

echo.
echo [3/4] 部署 WAR 包...
copy /Y "%PROJECT%\target\studybuddy.war" "%TOMCAT%\webapps\studybuddy.war"
if exist "%TOMCAT%\webapps\studybuddy" rmdir /S /Q "%TOMCAT%\webapps\studybuddy"
echo [3/4] WAR 已部署 ✓

echo.
echo [4/4] 启动 Tomcat...
call %TOMCAT%\bin\startup.bat
echo [4/4] Tomcat 启动中...

echo.
echo ============================================
echo   部署完成！
echo   等待 5 秒后访问：
echo   http://localhost:8080/studybuddy/
echo ============================================
timeout /t 5 /nobreak >nul
start http://localhost:8080/studybuddy/
