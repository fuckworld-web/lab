# Лабораторная работа № 2. Моделирование процессов разработки ПО

**Орлов Леонид Алексеевич, группа 3525П1ИН3**

**Вариант 3. Выбор корпоративного мессенджера**

По условию есть распределённая команда из 20 человек с требованиями к безопасности. Сравниваются Slack, Mattermost и Rocket.Chat.

[Репозиторий GitHub](https://github.com/fuckworld-web/lab)

## Как запустить

1. Скачай архив репозитория и распакуй его в папку с правом записи.
2. Запусти двойным щелчком файл **lab_system.bat** в Windows. Для выбора пункта нажимай цифру. При вводе веса нажимай Enter.
3. Выбери пункт 4, чтобы пройти все три модуля и получить **report.txt** в той же папке. Файлы chapter1.bat, chapter2.bat и chapter3.bat можно запускать по одному.

## Что делают модули

| Файл | Результат |
| --- | --- |
| [chapter1.bat](chapter1.bat) | Учитывает рост команды, бюджет, сроки, навыки администрирования и требования к размещению переписки. Если данные должны оставаться на своей инфраструктуре, Slack исключается. При равенстве баллов приоритет у Mattermost, затем Rocket.Chat и Slack. |
| [chapter2.bat](chapter2.bat) | Предлагает пять фрагментов кода. Верный ответ даёт 2 очка, неверный снимает 1. Уровень Senior начинается с 80% точности, Middle — с 50%. |
| [chapter3.bat](chapter3.bat) | Проверяет веса от 0 до 100 и их сумму. Каждая оценка от 1 до 5 умножается на вес, затем произведения складываются. При равенстве отображаются все лидеры. |
| [lab_system.bat](lab_system.bat) | Вызывает модули через CALL, собирает результаты и записывает их в report.txt после успешного общего запуска. |

## Пример общего прогона

В первом модуле задано, что команда будет расти, у неё есть своя инфраструктура и специалист по Linux и PostgreSQL. На настройку есть время, переписка должна храниться на своём сервере. По этим ответам подходит Mattermost. Во втором модуле верно распознаны все пять дефектов. Результат составляет 10 очков, точность 100%, уровень Senior.

В третьем модуле веса распределены между контролем данных, удобством команды и обслуживанием. Для примера выбраны 50, 30 и 20. При оценках из таблицы результат Mattermost составляет 50 × 5 + 30 × 4 + 20 × 3 = 430 баллов.

| Критерий | Вес | Slack | Mattermost | Rocket.Chat |
| --- | ---: | ---: | ---: | ---: |
| Контроль данных | 50 | 2 | 5 | 5 |
| Удобство команды | 30 | 5 | 4 | 3 |
| Обслуживание | 20 | 5 | 3 | 3 |
| Итог | 100 | 350 | 430 | 400 |

Итоговый файл report.txt содержит три строки с результатами. В этом сценарии это рекомендация **Mattermost**, уровень **Senior** и победитель сравнения **Mattermost**. Первый модуль учитывает обязательные условия, а матрица помогает увидеть, какое место занял каждый критерий при сравнении.

[Файл report.txt из прогона](screenshots/report.txt)

## Скриншоты

Снимки сделаны по выводу интерактивного прогона CMD на Windows.

[Прогон в GitHub Actions](https://github.com/fuckworld-web/lab/actions/runs/47686794806)

### Выбор технологии

![Выбор технологии](screenshots/chapter1.png)

### Инспекция кода

![Инспекция кода](screenshots/chapter2.png)

### Матрица решений

![Матрица решений](screenshots/chapter3.png)

### Главное меню

![Главное меню](screenshots/menu.png)

### Отчёт после запуска всех модулей

![Отчёт после запуска всех модулей](screenshots/combined.png)

## Листинги

<details>
<summary>chapter1.bat</summary>

```bat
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
```

</details>

<details>
<summary>chapter2.bat</summary>

```bat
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
```

</details>

<details>
<summary>chapter3.bat</summary>

```bat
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
```

</details>

<details>
<summary>lab_system.bat</summary>

```bat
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
```

</details>

## Источники

- Ограничения бесплатного тарифа и возможности облачного сервиса. [Slack](https://slack.com/help/articles/115003205446-Slack-plans-and-features)
- Развёртывание мессенджера на собственной инфраструктуре. [Mattermost](https://docs.mattermost.com/deployment-guide/server/linux/deploy-tar)
- Варианты размещения и требования к развёртыванию. [Rocket.Chat](https://docs.rocket.chat/docs/choose-your-deployment-model)
