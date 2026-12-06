@echo off
chcp 65001 >nul
setlocal EnableDelayedExpansion
echo === Сравнение корпоративных мессенджеров ===
echo.

:weights
echo Введи три целых веса от 0 до 100. Сумма должна быть 100.
call :weight w1 "Контроль данных" || goto cancelled
call :weight w2 "Удобство команды" || goto cancelled
call :weight w3 "Обслуживание" || goto cancelled
set /a sum=w1+w2+w3
if !sum! neq 100 (
    echo Сумма весов равна !sum!. Нужно ввести их заново.
    echo.
    goto weights
)

echo.
echo Оцени каждый мессенджер от 1 до 5.
call :rate s "Slack" || goto cancelled
call :rate m "Mattermost" || goto cancelled
call :rate r "Rocket.Chat" || goto cancelled

set /a slack=w1*s1+w2*s2+w3*s3
set /a mattermost=w1*m1+w2*m2+w3*m3
set /a rocketchat=w1*r1+w2*r2+w3*r3
set "best=!slack!"
if !mattermost! gtr !best! set "best=!mattermost!"
if !rocketchat! gtr !best! set "best=!rocketchat!"
set "winner="
if !slack! equ !best! call :leader Slack
if !mattermost! equ !best! call :leader Mattermost
if !rocketchat! equ !best! call :leader Rocket.Chat

echo.
echo === Матрица решений ===
echo Критерий           ^| Вес ^| Slack ^| Mattermost ^| Rocket.Chat
echo Контроль данных    ^| !w1! ^| !s1! ^| !m1! ^| !r1!
echo Удобство команды   ^| !w2! ^| !s2! ^| !m2! ^| !r2!
echo Обслуживание       ^| !w3! ^| !s3! ^| !m3! ^| !r3!
echo Баллы из 500       ^| 100 ^| !slack! ^| !mattermost! ^| !rocketchat!
echo Победитель: !winner!
if not defined LAB_SYSTEM pause
endlocal & set "LAB_WINNER=%winner%" & exit /b 0

:weight
set "value="
echo %~2:
set /p "value=> "
if errorlevel 1 exit /b 1
if not defined value goto invalid_weight
set "invalid=!value!"
for %%D in (0 1 2 3 4 5 6 7 8 9) do if defined invalid set "invalid=!invalid:%%D=!"
if defined invalid goto invalid_weight
if not "!value:~3,1!"=="" goto invalid_weight
set "padded=00!value!"
set /a "parsed=1!padded:~-3!-1000"
if !parsed! gtr 100 goto invalid_weight
set "%~1=!parsed!"
exit /b 0

:invalid_weight
echo Введи целое число от 0 до 100.
goto weight

:rate
echo.
echo %~2
call :rating %~11 "Контроль данных" || exit /b 1
call :rating %~12 "Удобство команды" || exit /b 1
call :rating %~13 "Обслуживание" || exit /b 1
exit /b 0

:rating
choice /c 12345 /n /m "%~2: "
set "answer=%errorlevel%"
if !answer! lss 1 exit /b 1
if !answer! gtr 5 exit /b 1
set "%~1=!answer!"
exit /b 0

:leader
if defined winner (
    set "winner=!winner! / %~1"
) else (
    set "winner=%~1"
)
exit /b 0

:cancelled
endlocal & exit /b 1
