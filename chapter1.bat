@echo off
chcp 65001 >nul
setlocal
set /a slack=0, mattermost=0, rocketchat=0

echo === Выбор корпоративного мессенджера ===
echo.

echo 1. Как будет расти команда из 20 человек?
choice /c 12 /n /m "1 — состав почти не меняется, 2 — нужны новые команды и интеграции: "
if errorlevel 3 goto cancelled
if errorlevel 2 (
    set /a slack+=2, mattermost+=3, rocketchat+=4
) else (
    set /a slack+=3, mattermost+=2, rocketchat+=2
)

echo.
echo 2. Какой бюджет удобнее?
choice /c 12 /n /m "1 — есть свой сервер и администратор, 2 — удобнее платить за сервис: "
if errorlevel 3 goto cancelled
if errorlevel 2 (
    set /a slack+=4, mattermost+=1, rocketchat+=1
) else (
    set /a mattermost+=4, rocketchat+=4
)

echo.
echo 3. Сколько времени есть на запуск?
choice /c 12 /n /m "1 — нужно начать завтра, 2 — есть время на тестирование и настройку: "
if errorlevel 3 goto cancelled
if errorlevel 2 (
    set /a slack+=1, mattermost+=3, rocketchat+=3
) else (
    set /a slack+=5, mattermost+=1, rocketchat+=1
)

echo.
echo 4. С чем команда умеет работать?
choice /c 123 /n /m "1 — Linux и PostgreSQL, 2 — Docker и MongoDB, 3 — администрировать сервер некому: "
if errorlevel 4 goto cancelled
if errorlevel 3 (
    set /a slack+=5
) else if errorlevel 2 (
    set /a mattermost+=1, rocketchat+=5
) else (
    set /a mattermost+=5, rocketchat+=1
)

echo.
echo 5. Где можно хранить переписку?
choice /c 12 /n /m "1 — только на своей инфраструктуре, 2 — допустим облачный сервис: "
set "hosting=%errorlevel%"
if %hosting% lss 1 goto cancelled
if %hosting% gtr 2 goto cancelled
if "%hosting%"=="2" set /a slack+=3

set "recommendation=Mattermost"
set "best=%mattermost%"
if %rocketchat% gtr %best% (
    set "recommendation=Rocket.Chat"
    set "best=%rocketchat%"
)
if "%hosting%"=="2" if %slack% gtr %best% set "recommendation=Slack"
echo.
echo Баллы: Slack %slack%, Mattermost %mattermost%, Rocket.Chat %rocketchat%.
if "%hosting%"=="1" echo Slack исключён из выбора по условию о размещении переписки.
echo Рекомендация: %recommendation%
if not defined LAB_SYSTEM pause
endlocal & set "LAB_RECOMMENDATION=%recommendation%" & exit /b 0

:cancelled
endlocal & exit /b 1
