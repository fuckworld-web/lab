@echo off
chcp 65001 >nul
setlocal
set "LAB_SYSTEM=1"

:menu
cls
echo === Лабораторная № 2. Корпоративные мессенджеры ===
echo.
echo 1. Выбор технологии
echo 2. Инспекция кода
echo 3. Сравнение альтернатив
echo 4. Запустить все модули
echo 5. Выход
echo.
choice /c 12345 /n /m "Выбери пункт: "
set "selection=%errorlevel%"
if "%selection%"=="1" goto run_one
if "%selection%"=="2" goto run_one
if "%selection%"=="3" goto run_one
if "%selection%"=="4" goto run_all
endlocal & exit /b 0

:run_one
echo.
call "%~dp0chapter%selection%.bat"
if errorlevel 1 echo Модуль завершился до получения результата.
echo.
pause
goto menu

:run_all
set "LAB_RECOMMENDATION="
set "LAB_REVIEWER="
set "LAB_WINNER="
echo.
call "%~dp0chapter1.bat" || goto interrupted
echo.
call "%~dp0chapter2.bat" || goto interrupted
echo.
call "%~dp0chapter3.bat" || goto interrupted
if not defined LAB_RECOMMENDATION goto interrupted
if not defined LAB_REVIEWER goto interrupted
if not defined LAB_WINNER goto interrupted

echo.
call :report
(call :report) > "%~dp0report.txt" || goto report_error
echo.
echo Отчёт сохранён в report.txt.
pause
goto menu

:report
echo === Итоговый отчёт системы ===
echo Рекомендация: %LAB_RECOMMENDATION%
echo Уровень ревьюера: %LAB_REVIEWER%
echo Победитель сравнительного анализа: %LAB_WINNER%
exit /b 0

:interrupted
echo.
echo Некоторые модули не завершились. Отчёт не обновлён.
pause
goto menu

:report_error
echo.
echo Не удалось записать report.txt в папку программы.
pause
goto menu
