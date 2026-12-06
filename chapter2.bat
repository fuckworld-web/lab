@echo off
chcp 65001 >nul
setlocal
set /a total=5, correct=0, points=0
echo === Инспекция кода мессенджера ===

echo.
echo Фрагмент 1 из 5
echo     def channel_label(channel):
echo         if channel.private:
echo             label = "private"
echo         return label
call :ask 1 "Для открытого канала переменная label не получит значение."
if errorlevel 1 goto cancelled

echo.
echo Фрагмент 2 из 5
echo     def title(channel):
echo         title = channel.name
echo         title = channel.display_name
echo         return title
call :ask 2 "Первое значение title перезаписывается до чтения."
if errorlevel 1 goto cancelled

echo.
echo Фрагмент 3 из 5
echo     def save_export(text):
echo         stream = open("messages.txt", "w", encoding="utf-8")
echo         stream.write(text)
call :ask 3 "У файла нет явного закрытия, здесь подходит with open."
if errorlevel 1 goto cancelled

echo.
echo Фрагмент 4 из 5
echo     def keep_message(age_days):
echo         return age_days ^< 90
call :ask 4 "Срок хранения 90 дней лучше задать именованной константой."
if errorlevel 1 goto cancelled

echo.
echo Фрагмент 5 из 5
echo     def deliver(sdk, message):
echo         sdk.send(message)
echo         print("Message delivered")
call :ask 5 "Сбой отправки нужно обработать и передать понятный статус."
if errorlevel 1 goto cancelled

set /a accuracy=correct*100/total
set "reviewer=Junior"
if %accuracy% geq 50 set "reviewer=Middle"
if %accuracy% geq 80 set "reviewer=Senior"
echo.
echo === Итог инспекции ===
echo Просмотрено фрагментов: %total%
echo Правильных ответов: %correct% из %total%
echo Точность: %accuracy%%%
echo Очки: %points%
echo Уровень ревьюера: %reviewer%
if not defined LAB_SYSTEM pause
endlocal & set "LAB_REVIEWER=%reviewer%" & exit /b 0

:ask
echo   1 — неинициализированная переменная
echo   2 — мёртвое присваивание
echo   3 — утечка ресурса
echo   4 — магическое число
echo   5 — отсутствие обработки ошибок
choice /c 12345 /n /m "Тип дефекта: "
set "answer=%errorlevel%"
if %answer% lss 1 exit /b 1
if %answer% gtr 5 exit /b 1
if "%answer%"=="%~1" (
    set /a correct+=1, points+=2
    echo Верно. %~2
) else (
    set /a points-=1
    echo Неверно. Правильный вариант — %~1. %~2
)
exit /b 0

:cancelled
endlocal & exit /b 1
