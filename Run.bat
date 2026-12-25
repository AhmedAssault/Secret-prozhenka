@echo off
chcp 65001 > nul
setlocal EnableDelayedExpansion

set "APP_VER=2.0.0b2"
set "APP_NAME=Secret prozhenka !APP_VER!"
title !APP_NAME!

:: Проверка прав администратора
if /i "%~1"=="admin" (
    echo Запущено с правами администратора
) else (
    echo Запрос прав администратора...
    set "SELF_PATH=%~f0"
    powershell -NoProfile -Command "Start-Process -FilePath $env:SELF_PATH -ArgumentList 'admin' -Verb RunAs"
    exit /b
)

cd /d "%~dp0"

for /F %%a in ('echo prompt $E ^| cmd') do set "ESC=%%a"
set "M_GREEN=!ESC![32m"
set "M_RED=!ESC![31m"
set "M_YELLOW=!ESC![33m"
set "M_RESET=!ESC![0m"

:: Проверка новой версии
echo Проверка наличия обновлений программы...
set "UPDATE_STATUS=!M_GREEN!Актуальная!M_RESET!"
set "LATEST_VER="
for /f "usebackq tokens=1" %%i in (`curl -s -L -f --max-time 2 "https://raw.githubusercontent.com/AhmedAssault/Secret-prozhenka/refs/heads/main/version.txt"`) do set "LATEST_VER=%%i"

if not defined LATEST_VER (
    set "UPDATE_STATUS=!M_YELLOW!Не удалось проверить!M_RESET!"
) else if not "!LATEST_VER!"=="!APP_VER!" (
    set "UPDATE_STATUS=!M_YELLOW!Доступна v!LATEST_VER! https://github.com/AhmedAssault/Secret-prozhenka/releases !M_RESET!"
)

:menu1
cls
set "menu_choice="
set "CURRENT_STRATEGY=!M_RED!Отключена!M_RESET!"

sc query "zapret" 2>nul | findstr /i "RUNNING" >nul
if !errorlevel!==0 (
    tasklist /FI "IMAGENAME eq winws2.exe" /NH 2>nul | find /I "winws2.exe" >nul
    if !errorlevel!==0 (
        set "CURRENT_STRATEGY=!M_GREEN!Включена!M_RESET!"
        if defined ZAPRET_ACTIVE_VAR set "CURRENT_STRATEGY=!M_GREEN!Вариант №!ZAPRET_ACTIVE_VAR!!M_RESET!"
    )
)

echo.
echo   !APP_NAME!
echo   Выбранная стратегия: !CURRENT_STRATEGY!
echo   Версия программы:    !UPDATE_STATUS!
echo ------------------------------------------------------------------------------------------------------------------
echo      Помните, что ни один способ не вечен — провайдеры меняют настройки, и рабочая стратегия может сломаться.
echo    Кроме того, та или иная стратегия может запускать Discord или Youtube, но ломать другие сайты или приложения.
echo                        Discord: если завис или не грузит, попробуйте очистить кэш приложения.
echo           Вносите Youtube в исключения блокировщиков рекламы. Настоятельно рекомендуется настройка DoH.
echo                             Экспериментируйте с вариантами, пока не найдёте стабильный.
echo ------------------------------------------------------------------------------------------------------------------
echo             ::СТРАТЕГИИ
echo             1. Установить обход блокировки YouTube+Discord на автозапуск (Вариант 1)
echo             2. Установить обход блокировки YouTube+Discord на автозапуск (Вариант 2)
echo             3. Установить обход блокировки YouTube+Discord на автозапуск (Вариант 3)
echo             4. Установить обход блокировки YouTube+Discord на автозапуск (Вариант 4)
echo             5. Установить обход блокировки YouTube+Discord на автозапуск (Вариант 5)
echo.
echo             ::СЕРВИСНЫЕ КОМАНДЫ
echo             6. Очистить кэш Discord
echo             7. Проверить состояние служб zapret и WinDivert
echo             8. Запустить диагностику
echo             9. Остановить и удалить службы zapret и WinDivert
echo             ------------------------------------------------------------------------
echo             0. Выход
echo.

set /p "menu_choice=Введите нужную цифру и нажмите Enter (0-9): "

if "!menu_choice!"=="1" goto :1
if "!menu_choice!"=="2" goto :2
if "!menu_choice!"=="3" goto :3
if "!menu_choice!"=="4" goto :4
if "!menu_choice!"=="5" goto :5
if "!menu_choice!"=="6" goto :clear_discord
if "!menu_choice!"=="7" goto :check_services
if "!menu_choice!"=="8" goto :diagnostics
if "!menu_choice!"=="9" goto :remove
if "!menu_choice!"=="0" exit /b

goto :menu1

:: Сервисная команда 9: Удаление служб
:remove
cls
set "SRVCNAME=zapret"
echo ===================================================
echo Остановка и удаление компонентов обхода...
echo ===================================================
echo.

set "has_anything=0"
sc query "!SRVCNAME!" >nul 2>&1 && set "has_anything=1"
sc query "WinDivert" >nul 2>&1 && set "has_anything=1"
sc query "WinDivert14" >nul 2>&1 && set "has_anything=1"
tasklist /NH 2>nul | findstr /I /L /C:"winws.exe" /C:"winws2.exe" >nul && set "has_anything=1"

if !has_anything!==0 (
    echo !M_GREEN!Компоненты обхода отсутствуют в системе, удаление не требуется.!M_RESET!
    goto :remove_clean_env
)

sc query "!SRVCNAME!" >nul 2>&1
if !errorlevel!==0 (
    echo !M_YELLOW![1/3] Останавливаем службу !SRVCNAME!...!M_RESET!
    net stop "!SRVCNAME!" >nul 2>&1
    timeout /t 1 /nobreak >nul 2>&1
    sc delete "!SRVCNAME!" >nul 2>&1
    echo !M_GREEN! Служба !SRVCNAME! успешно удалена.!M_RESET!
) else (
    echo [1/3] Служба !SRVCNAME! не была установлена.
)
echo.

echo !M_YELLOW![2/3] Закрываем активные процессы winws.exe / winws2.exe...!M_RESET!
tasklist /NH 2>nul | findstr /I /L /C:"winws.exe" /C:"winws2.exe" >nul
if !errorlevel!==0 (
    taskkill /IM winws.exe /IM winws2.exe /F >nul 2>&1
    timeout /t 1 /nobreak >nul 2>&1
    echo !M_GREEN! Все процессы обхода успешно закрыты.!M_RESET!
) else (
    echo Процессы winws.exe и winws2.exe отсутствуют в системе.
)
echo.

set "drv_found=0"
for %%D in (WinDivert WinDivert14) do (
    sc query "%%D" >nul 2>&1
    if !errorlevel!==0 (
        set "drv_found=1"
        echo !M_YELLOW![3/3] Останавливаем драйвер %%D...!M_RESET!
        net stop "%%D" >nul 2>&1
        timeout /t 1 /nobreak >nul 2>&1
        sc delete "%%D" >nul 2>&1
        echo !M_GREEN! Драйвер %%D успешно удален.!M_RESET!
    )
)
if !drv_found!==0 (
    echo [3/3] Драйверы WinDivert не были запущены.
)

echo.
echo !M_GREEN!===================================================!M_RESET!
echo !M_GREEN! Все службы и процессы очищены!M_RESET!
echo !M_GREEN!===================================================!M_RESET!

:remove_clean_env
REG DELETE "HKCU\Environment" /V ZAPRET_ACTIVE_VAR /F >nul 2>&1
set "ZAPRET_ACTIVE_VAR="

:remove_end
echo.
echo Нажмите любую клавишу для возврата в главное меню...
pause > nul
goto :menu1

:: Сервисная команда 8: Диагностика
:diagnostics
cls
echo ===================================================
echo Запуск встроенной диагностики конфликтов...
echo ===================================================
echo.

:: Проверка Base Filtering Engine (BFE)
set "RES_BFE=!M_GREEN!Base Filtering Engine проверка пройдена.!M_RESET!"
sc query BFE 2>nul | findstr /I "RUNNING" >nul
if !errorlevel! neq 0 set "RES_BFE=!M_RED![X] Служба Base Filtering Engine не запущена. Она необходима для работы zapret.!M_RESET!"
echo !RES_BFE!
echo.

:: Проверка кириллицы в пути
set "RES_CYR=!M_GREEN!Кириллица в пути: проверка пройдена.!M_RESET!"
echo(%~dp0| findstr /r "[а-яА-ЯёЁ]" >nul
if !errorlevel!==0 set "RES_CYR=!M_YELLOW![?] В пути установки есть кириллица. При проблемах перенесите папку, например в C:\zapret.!M_RESET!"
echo !RES_CYR!
echo.

:: Проверка Adguard
set "RES_ADGUARD=!M_GREEN!Adguard проверка пройдена.!M_RESET!"
tasklist /FI "IMAGENAME eq AdguardSvc.exe" /NH 2>nul | find /I "AdguardSvc.exe" >nul
if !errorlevel!==0 set "RES_ADGUARD=!M_RED![X] Найден процесс Adguard. Adguard может вызывать проблемы с Discord.!M_RESET!"
echo !RES_ADGUARD!
echo.

:: Проверка служб Killer
set "RES_KILLER=!M_GREEN!Killer проверка пройдена.!M_RESET!"
sc query 2>nul | findstr /I "Killer" >nul
if !errorlevel!==0 set "RES_KILLER=!M_RED![X] Найдены службы Killer Network. Они конфликтуют с zapret.!M_RESET!"
echo !RES_KILLER!
echo.

:: Проверка Intel Connectivity Network Service
set "RES_INTEL=!M_GREEN!Intel Connectivity проверка пройдена.!M_RESET!"
sc query 2>nul | findstr /I "Intel" | findstr /I "Connectivity" | findstr /I "Network" >nul
if !errorlevel!==0 set "RES_INTEL=!M_RED![X] Найдена служба Intel Connectivity Network. Конфликтует с zapret.!M_RESET!"
echo !RES_INTEL!
echo.

:: Проверка Check Point
set "RES_CHECKPOINT=!M_GREEN!Check Point проверка пройдена.!M_RESET!"
sc query 2>nul | findstr /I "TracSrvWrapper EPWD" >nul
if !errorlevel!==0 set "RES_CHECKPOINT=!M_RED![X] Найдены службы Check Point VPN. Конфликт с zapret. Рекомендуется удалить.!M_RESET!"
echo !RES_CHECKPOINT!
echo.

:: Проверка SmartByte
set "RES_SMARTBYTE=!M_GREEN!SmartByte проверка пройдена.!M_RESET!"
sc query 2>nul | findstr /I "SmartByte" >nul
if !errorlevel!==0 set "RES_SMARTBYTE=!M_RED![X] Найдена служба SmartByte. Она блокирует работу zapret. Удалите её.!M_RESET!"
echo !RES_SMARTBYTE!
echo.

:: Проверка VPN служб и программ обхода
set "VPN_SEV=0"
set "RES_VPN=!M_GREEN!VPN проверка пройдена.!M_RESET!"

tasklist /NH 2>nul | findstr /I "goodbyedpi.exe" >nul
if !errorlevel!==0 (
    set "VPN_SEV=2"
    set "RES_VPN=!M_RED![X] Запущен GoodbyeDPI. Он будет полностью блокировать работу zapret. Закройте его.!M_RESET!"
)

if !VPN_SEV! lss 1 (
    tasklist /NH 2>nul | find /I "AmneziaVPN.exe" >nul
    if !errorlevel!==0 (
        set "VPN_SEV=1"
        set "RES_VPN=!M_YELLOW![?] Запущена Amnezia VPN. Отключите её перед использованием zapret.!M_RESET!"
    )
)
if !VPN_SEV! lss 1 (
    tasklist /NH 2>nul | find /I "Outline.exe" >nul
    if !errorlevel!==0 (
        set "VPN_SEV=1"
        set "RES_VPN=!M_YELLOW![?] Запущен Outline VPN. Отключите его перед использованием zapret.!M_RESET!"
    )
)
if !VPN_SEV! lss 1 (
    tasklist /NH 2>nul | find /I "WireGuard.exe" >nul
    if !errorlevel!==0 (
        set "VPN_SEV=1"
        set "RES_VPN=!M_YELLOW![?] Запущен WireGuard. Он может перехватывать трафик у zapret.!M_RESET!"
    )
)
if !VPN_SEV! lss 1 (
    tasklist /NH 2>nul | findstr /I "v2ray.exe xray.exe" >nul
    if !errorlevel!==0 (
        set "VPN_SEV=1"
        set "RES_VPN=!M_YELLOW![?] Запущен движок V2Ray/Xray (NekoBox/v2rayN). Возможен конфликт.!M_RESET!"
    )
)
if !VPN_SEV! equ 0 (
    sc query 2>nul | findstr /I "VPN WireGuard Windscribe NordVPN Proton HappService" >nul
    if not errorlevel 1 set "RES_VPN=!M_YELLOW![?] Найдены запущенные службы VPN. Убедитесь, что ваш VPN полностью отключен.!M_RESET!"
)
echo !RES_VPN!
echo.

:: Проверка DNS / DoH
set "RES_DNS=!M_GREEN!DNS проверка пройдена (DoH включён).!M_RESET!"
reg query "HKLM\System\CurrentControlSet\Services\Dnscache\InterfaceSpecificParameters" /s 2>nul | findstr /I /C:"DohFlags" | findstr /V /C:"0x0" >nul
if !errorlevel! neq 0 (
    set "RES_DNS=!M_YELLOW![?] DoH в Windows не обнаружен. Рекомендуется настроить сторонние DNS и DoH. Если DNS настроены на роутере, можно игнорировать данное сообщение.!M_RESET!"
)
echo !RES_DNS!

echo.
echo ===================================================
echo Диагностика системы завершена.
echo ===================================================
echo.
echo Нажмите любую клавишу для возврата в главное меню...
pause > nul
goto :menu1

:: Сервисная команда 7: Проверка состояния
:check_services
cls
set "SRVCNAME=zapret"
echo ===================================================
echo Проверка состояния компонентов обхода...
echo ===================================================
echo.

:: 1. Проверка службы zapret
sc query "!SRVCNAME!" 2>nul | findstr /I "STATE" | findstr /I "RUNNING" >nul
if !errorlevel!==0 (
    echo [1/3] Служба !SRVCNAME!: !M_GREEN!АКТИВНА!M_RESET!
) else (
    sc query "!SRVCNAME!" >nul 2>&1
    if !errorlevel!==0 (
        echo [1/3] Служба !SRVCNAME!: !M_YELLOW!УСТАНОВЛЕНА, НО ОСТАНОВЛЕНА!M_RESET!
    ) else (
        echo [1/3] Служба !SRVCNAME!: не установлена
    )
)

:: 2. Проверка процессов winws / winws2
set "proc_found=0"
for %%P in (winws.exe winws2.exe) do (
    tasklist /NH /FI "IMAGENAME eq %%P" 2>nul | findstr /I "%%P" >nul
    if !errorlevel!==0 (
        set "proc_found=1"
        echo [2/3] Процесс %%P: !M_GREEN!ЗАПУЩЕН!M_RESET!
    )
)
if !proc_found!==0 (
    echo [2/3] Процессы winws.exe и winws2.exe: не запущены
)

:: 3. Проверка драйверов WinDivert и WinDivert14
set "drv_found=0"
for %%D in (WinDivert WinDivert14) do (
    sc query "%%D" 2>nul | findstr /I "STATE" | findstr /I "RUNNING" >nul
    if !errorlevel!==0 (
        set "drv_found=1"
        echo [3/3] Драйвер %%D: !M_GREEN!ЗАГРУЖЕН!M_RESET!
    ) else (
        sc query "%%D" >nul 2>&1
        if !errorlevel!==0 (
            set "drv_found=1"
            echo [3/3] Драйвер %%D: !M_YELLOW!зарегистрирован, но остановлен!M_RESET!
        )
    )
)
if !drv_found!==0 (
    echo [3/3] Драйверы WinDivert: не загружены
)

echo.
echo ===================================================
echo.
echo Нажмите любую клавишу для возврата в главное меню...
pause > nul
goto :menu1

:: Сервисная команда 6: Очистка кэша Discord
:clear_discord
cls
echo ===================================================
echo Очистка кэша приложения Discord...
echo ===================================================

tasklist /FI "IMAGENAME eq Discord.exe" /NH 2>nul | find /I "Discord.exe" >nul
if !errorlevel!==0 (
    echo !M_YELLOW!Discord запущен, закрываем процесс...!M_RESET!
    taskkill /IM Discord.exe /F >nul 2>&1
    timeout /t 1 >nul 2>&1
)

set "discordCacheDir=%APPDATA%\discord"
set "deleted_count=0"
set "failed_count=0"

for %%d in (Cache "Code Cache" GPUCache) do (
    set "folder=%%~d"
    set "dirPath=!discordCacheDir!\!folder!"
    if exist "!dirPath!\" (
        rd /s /q "!dirPath!" 2>nul
        if not exist "!dirPath!\" (
            echo !M_GREEN!Успешно удалено: %%~d!M_RESET!
            set /a deleted_count+=1
        ) else (
            echo !M_RED!Не удалось удалить: %%~d!M_RESET!
            set /a failed_count+=1
        )
    )
)

echo.
if !failed_count! gtr 0 (
    echo !M_RED!Часть папок кэша не удалось удалить.!M_RESET!
) else if !deleted_count! gtr 0 (
    echo !M_GREEN!===================================================!M_RESET!
    echo !M_GREEN! Кэш Discord успешно очищен!M_RESET!
    echo !M_GREEN!===================================================!M_RESET!
) else (
    echo !M_GREEN!Кэш Discord уже пуст, удаление не требуется.!M_RESET!
)

echo.
echo Нажмите любую клавишу для возврата в главное меню...
pause > nul
goto :menu1

:: Стратегия 5
:5
set "VAR_NUM=5"
set "BIN=%~dp0bin"
set "LISTS=%~dp0list"
set "LUA=%~dp0lua"
set ARGS=--wf-tcp-out=80,443,2053,2083,2087,2096,8443 --wf-udp-out=443,19294-19344,50000-50100 ^
--blob=zero4:0x00000000 ^
--lua-init=@"%LUA%\blobs.lua" ^
--lua-init=@"%LUA%\zapret-lib.lua" ^
--lua-init=@"%LUA%\zapret-antidpi.lua" ^
--template=i ^
--ipset-exclude="%LISTS%\ipset-exclude.txt" --ipset-exclude="%LISTS%\ipset-exclude-user.txt" ^
--new ^
--template=h ^
--hostlist-exclude="%LISTS%\list-exclude.txt" --hostlist-exclude="%LISTS%\list-exclude-user.txt" ^
--import=i ^
--new ^
--name="Domain Quic" ^
--filter-udp=443 ^
--hostlist="%LISTS%\list.txt" --hostlist="%LISTS%\list-user.txt" ^
--import=h ^
--payload=quic_initial ^
--lua-desync=fake:blob=quic_google2:repeats=4:ip_id=zero ^
--lua-desync=fake:blob=quic_google3:repeats=1:ip_id=zero ^
--lua-desync=send:repeats=1:dir=out:ip_id=zero ^
--new ^
--name="Discord Voice" ^
--filter-udp=19294-19344,50000-50100 ^
--filter-l7=discord,stun ^
--payload=discord_ip_discovery,stun ^
--lua-desync=fake:blob=quic_steamcomm:repeats=6 ^
--new ^
--name="Discord Media" ^
--filter-tcp=2053,2083,2087,2096,8443 ^
--hostlist-domains=discord.media ^
--payload=tls_client_hello ^
--lua-desync=hostfakesplit:host=www.google.com:tcp_ts=-600000:repeats=4 ^
--new ^
--name="Googlevideo" ^
--filter-tcp=443 ^
--hostlist-domains=googlevideo.com ^
--payload=tls_client_hello ^
--lua-desync=fake:blob=zero4:tcp_ts=-600000:ip_id=zero:repeats=11 ^
--lua-desync=multidisorder:pos=1,sld+2,midsld+2,endhost-3:ip_id=zero ^
--new ^
--name="Youtube" ^
--filter-tcp=443 ^
--hostlist="%LISTS%\list-google.txt" ^
--payload=tls_client_hello ^
--lua-desync=hostfakesplit:host=www.google.com:tcp_ts=-600000:ip_id=zero:repeats=4 ^
--new ^
--name="Domain TLS" ^
--filter-tcp=80,443 ^
--hostlist="%LISTS%\list.txt" --hostlist="%LISTS%\list-user.txt" ^
--import=h ^
--payload=tls_client_hello,http_req ^
--lua-desync=hostfakesplit:host=ozon.ru:tcp_ts=-600000:tcp_md5:repeats=4 ^
--new ^
--name="IP Quic" ^
--filter-udp=443 ^
--ipset="%LISTS%\ipset.txt" ^
--import=h ^
--payload=quic_initial ^
--lua-desync=fake:blob=quic_google:repeats=6 ^
--new ^
--name="IP TLS" ^
--filter-tcp=80,443,8443 ^
--ipset="%LISTS%\ipset.txt" ^
--import=h ^
--payload=tls_client_hello,http_req ^
--lua-desync=hostfakesplit:host=ozon.ru:tcp_ts=-600000:repeats=4
goto :run_strategy

:: Стратегия 4
:4
set "VAR_NUM=4"
set "BIN=%~dp0bin"
set "LISTS=%~dp0list"
set "LUA=%~dp0lua"
set ARGS=--wf-tcp-out=80,443,2053,2083,2087,2096,8443 --wf-udp-out=443,19294-19344,50000-50100 ^
--blob=zero4:0x00000000 ^
--lua-init=@"%LUA%\blobs.lua" ^
--lua-init=@"%LUA%\zapret-lib.lua" ^
--lua-init=@"%LUA%\zapret-antidpi.lua" ^
--template=i ^
--ipset-exclude="%LISTS%\ipset-exclude.txt" --ipset-exclude="%LISTS%\ipset-exclude-user.txt" ^
--new ^
--template=h ^
--hostlist-exclude="%LISTS%\list-exclude.txt" --hostlist-exclude="%LISTS%\list-exclude-user.txt" ^
--import=i ^
--new ^
--name="Domain Quic" ^
--filter-udp=443 ^
--hostlist="%LISTS%\list.txt" --hostlist="%LISTS%\list-user.txt" ^
--import=h ^
--payload=quic_initial ^
--lua-desync=fake:blob=quic_google2:repeats=4:ip_id=zero ^
--lua-desync=fake:blob=quic_google3:repeats=1:ip_id=zero ^
--lua-desync=send:repeats=1:dir=out:ip_id=zero ^
--new ^
--name="Discord Voice" ^
--filter-udp=19294-19344,50000-50100 ^
--filter-l7=discord,stun ^
--payload=discord_ip_discovery,stun ^
--lua-desync=fake:blob=quic_steamcomm:repeats=6 ^
--new ^
--name="Discord Media" ^
--filter-tcp=2053,2083,2087,2096,8443 ^
--hostlist-domains=discord.media ^
--payload=tls_client_hello ^
--lua-desync=fake:blob=tls_google:repeats=6:badsum ^
--lua-desync=multisplit:pos=1,midsld ^
--new ^
--name="Googlevideo" ^
--filter-tcp=443 ^
--hostlist-domains=googlevideo.com ^
--payload=tls_client_hello ^
--lua-desync=fake:blob=zero4:badsum:repeats=11 ^
--lua-desync=multisplit:pos=1,midsld:seqovl=681:seqovl_pattern=tls_google ^
--new ^
--name="Youtube" ^
--filter-tcp=443 ^
--hostlist="%LISTS%\list-google.txt" ^
--payload=tls_client_hello ^
--lua-desync=fake:blob=tls_google3:badsum:repeats=6 ^
--lua-desync=multisplit:pos=1,midsld:seqovl=681:seqovl_pattern=tls_google3 ^
--new ^
--name="Domain TLS" ^
--filter-tcp=80,443 ^
--hostlist="%LISTS%\list.txt" --hostlist="%LISTS%\list-user.txt" ^
--import=h ^
--payload=tls_client_hello,http_req ^
--lua-desync=fake:blob=stun:repeats=6:badsum ^
--lua-desync=fake:blob=tls_google:repeats=6:badsum ^
--lua-desync=multisplit:pos=1,midsld:seqovl=664:seqovl_pattern=tls_sferum ^
--new ^
--name="IP Quic" ^
--filter-udp=443 ^
--ipset="%LISTS%\ipset.txt" ^
--import=h ^
--payload=quic_initial ^
--lua-desync=fake:blob=quic_google:repeats=6 ^
--new ^
--name="IP TLS" ^
--filter-tcp=80,443,8443 ^
--ipset="%LISTS%\ipset.txt" ^
--import=h ^
--payload=tls_client_hello,http_req ^
--lua-desync=fake:blob=stun:repeats=6:badsum ^
--lua-desync=fake:blob=tls_google:repeats=6:badsum ^
--lua-desync=multisplit:pos=1,midsld:seqovl=664:seqovl_pattern=tls_sferum
goto :run_strategy

:: Стратегия 3
:3
set "VAR_NUM=3"
set "BIN=%~dp0bin"
set "LISTS=%~dp0list"
set "LUA=%~dp0lua"
set ARGS=--wf-tcp-out=80,443,2053,2083,2087,2096,8443 --wf-udp-out=443,19294-19344,50000-50100 ^
--lua-init=@"%LUA%\blobs.lua" ^
--lua-init=@"%LUA%\zapret-lib.lua" ^
--lua-init=@"%LUA%\zapret-antidpi.lua" ^
--template=i ^
--ipset-exclude="%LISTS%\ipset-exclude.txt" --ipset-exclude="%LISTS%\ipset-exclude-user.txt" ^
--new ^
--template=h ^
--hostlist-exclude="%LISTS%\list-exclude.txt" --hostlist-exclude="%LISTS%\list-exclude-user.txt" ^
--import=i ^
--new ^
--name="Domain Quic" ^
--filter-udp=443 ^
--hostlist="%LISTS%\list.txt" --hostlist="%LISTS%\list-user.txt" ^
--import=h ^
--payload=quic_initial ^
--lua-desync=fake:blob=quic_google:repeats=6 ^
--new ^
--name="Discord Voice" ^
--filter-udp=19294-19344,50000-50100 ^
--filter-l7=discord,stun ^
--payload=discord_ip_discovery,stun ^
--lua-desync=fake:blob=quic_steamcomm:repeats=6 ^
--new ^
--name="Discord Media" ^
--filter-tcp=2053,2083,2087,2096,8443 ^
--hostlist-domains=discord.media ^
--payload=tls_client_hello ^
--lua-desync=fake:blob=tls_google:repeats=6:tcp_ts=-600000 ^
--new ^
--name="Youtube" ^
--filter-tcp=443 ^
--hostlist="%LISTS%\list-google.txt" ^
--payload=tls_client_hello ^
--lua-desync=fake:blob=tls_google:repeats=6:tcp_ts=-600000:ip_id=zero ^
--new ^
--name="Domain TLS" ^
--filter-tcp=80,443 ^
--hostlist="%LISTS%\list.txt" --hostlist="%LISTS%\list-user.txt" ^
--import=h ^
--payload=tls_client_hello,http_req ^
--lua-desync=fake:blob=stun2:repeats=6:tcp_ts=-600000 ^
--lua-desync=fake:blob=tls_google:repeats=6:tcp_ts=-600000 ^
--lua-desync=fake:blob=tls_sferum:repeats=6:tcp_ts=-600000 ^
--new ^
--name="IP Quic" ^
--filter-udp=443 ^
--ipset="%LISTS%\ipset.txt" ^
--import=h ^
--payload=quic_initial ^
--lua-desync=fake:blob=quic_google:repeats=6 ^
--new ^
--name="IP TLS" ^
--filter-tcp=80,443,8443 ^
--ipset="%LISTS%\ipset.txt" ^
--import=h ^
--payload=tls_client_hello,http_req ^
--lua-desync=fake:blob=stun2:repeats=6:tcp_ts=-600000 ^
--lua-desync=fake:blob=tls_google:repeats=6:tcp_ts=-600000 ^
--lua-desync=fake:blob=tls_sferum:repeats=6:tcp_ts=-600000
goto :run_strategy

:: Стратегия 2
:2
set "VAR_NUM=2"
set "BIN=%~dp0bin"
set "LISTS=%~dp0list"
set "LUA=%~dp0lua"
set ARGS=--wf-tcp-out=80,443,2053,2083,2087,2096,8443 --wf-udp-out=443,19294-19344,50000-50100 ^
--blob=zero4:0x00000000 ^
--lua-init=@"%LUA%\blobs.lua" ^
--lua-init=@"%LUA%\zapret-lib.lua" ^
--lua-init=@"%LUA%\zapret-antidpi.lua" ^
--template=i ^
--ipset-exclude="%LISTS%\ipset-exclude.txt" --ipset-exclude="%LISTS%\ipset-exclude-user.txt" ^
--new ^
--template=h ^
--hostlist-exclude="%LISTS%\list-exclude.txt" --hostlist-exclude="%LISTS%\list-exclude-user.txt" ^
--import=i ^
--new ^
--name="Domain Quic" ^
--filter-udp=443 ^
--hostlist="%LISTS%\list.txt" --hostlist="%LISTS%\list-user.txt" ^
--import=h ^
--payload=quic_initial ^
--lua-desync=fake:blob=quic_google2:repeats=4:ip_id=zero ^
--lua-desync=fake:blob=quic_google3:repeats=1:ip_id=zero ^
--lua-desync=send:repeats=1:dir=out:ip_id=zero ^
--new ^
--name="Discord Voice" ^
--filter-udp=19294-19344,50000-50100 ^
--filter-l7=discord,stun ^
--payload=discord_ip_discovery,stun ^
--lua-desync=fake:blob=quic_steamcomm:repeats=6 ^
--new ^
--name="Discord Media" ^
--filter-tcp=2053,2083,2087,2096,8443 ^
--hostlist-domains=discord.media ^
--payload=tls_client_hello ^
--lua-desync=hostfakesplit:host=www.google.com:tcp_ts=-600000:repeats=4 ^
--new ^
--name="Googlevideo" ^
--filter-tcp=443 ^
--hostlist-domains=googlevideo.com ^
--payload=tls_client_hello ^
--lua-desync=fake:blob=zero4:tcp_ts=-600000:ip_id=zero:repeats=11 ^
--lua-desync=multidisorder:pos=1,sld+2,midsld+2,endhost-3:ip_id=zero ^
--new ^
--name="Youtube" ^
--filter-tcp=443 ^
--hostlist="%LISTS%\list-google.txt" ^
--payload=tls_client_hello ^
--lua-desync=hostfakesplit:host=www.google.com:tcp_ts=-600000:ip_id=zero:repeats=4 ^
--new ^
--name="Domain TLS" ^
--filter-tcp=80,443 ^
--hostlist="%LISTS%\list.txt" --hostlist="%LISTS%\list-user.txt" ^
--import=h ^
--payload=tls_client_hello,http_req ^
--lua-desync=hostfakesplit:host=ozon.ru:tcp_ts=-600000:tcp_md5:repeats=4 ^
--new ^
--name="IP Quic" ^
--filter-udp=443 ^
--ipset="%LISTS%\ipset.txt" ^
--import=h ^
--payload=quic_initial ^
--lua-desync=fake:blob=quic_google:repeats=6 ^
--new ^
--name="IP TLS" ^
--filter-tcp=80,443,8443 ^
--ipset="%LISTS%\ipset.txt" ^
--import=h ^
--payload=tls_client_hello,http_req ^
--lua-desync=hostfakesplit:host=ozon.ru:tcp_ts=-600000:repeats=4
goto :run_strategy

:: Стратегия 1
:1
set "VAR_NUM=1"
set "BIN=%~dp0bin"
set "LISTS=%~dp0list"
set "LUA=%~dp0lua"
set ARGS=--wf-tcp-out=80,443,2053,2083,2087,2096,8443 --wf-udp-out=443,19294-19344,50000-50100 ^
--blob=zero4:0x00000000 ^
--lua-init=@"%LUA%\blobs.lua" ^
--lua-init=@"%LUA%\zapret-lib.lua" ^
--lua-init=@"%LUA%\zapret-antidpi.lua" ^
--lua-init=@"%LUA%\quic-upgrade.lua" ^
--template=i ^
--ipset-exclude="%LISTS%\ipset-exclude.txt" --ipset-exclude="%LISTS%\ipset-exclude-user.txt" ^
--new ^
--template=h ^
--hostlist-exclude="%LISTS%\list-exclude.txt" --hostlist-exclude="%LISTS%\list-exclude-user.txt" ^
--import=i ^
--new ^
--name="Domain Quic" ^
--filter-udp=443 ^
--hostlist="%LISTS%\list.txt" --hostlist="%LISTS%\list-user.txt" ^
--import=h ^
--payload=quic_initial ^
--lua-desync=fake:blob=quic_google:repeats=5 ^
--lua-desync=quic_upgrade ^
--new ^
--name="Discord Voice" ^
--filter-udp=19294-19344,50000-50100 ^
--filter-l7=discord,stun ^
--payload=discord_ip_discovery,stun ^
--lua-desync=fake:blob=quic_steamcomm:repeats=5 ^
--new ^
--name="Discord Media" ^
--filter-tcp=2053,2083,2087,2096,8443 ^
--hostlist-domains=discord.media ^
--payload=tls_client_hello ^
--lua-desync=fake:blob=tls_google:tcp_ts=-600000:repeats=7 ^
--lua-desync=multisplit:pos=1:seqovl=681:seqovl_pattern=tls_google ^
--new ^
--name="Googlevideo" ^
--filter-tcp=443 ^
--hostlist-domains=googlevideo.com ^
--payload=tls_client_hello ^
--lua-desync=fake:blob=zero4:tcp_ts=-600000:ip_id=zero:repeats=11 ^
--lua-desync=fake:blob=tls_sochi_park:tls_mod=rnd,dupsid,sni=www.google.com:tcp_ts=-600000:repeats=4 ^
--lua-desync=multisplit:pos=1,sld+2,midsld+2,endhost-3:seqovl=717:seqovl_pattern=tls_google2:ip_id=zero ^
--new ^
--name="Youtube" ^
--filter-tcp=443 ^
--hostlist="%LISTS%\list-google.txt" ^
--payload=tls_client_hello ^
--lua-desync=hostfakesplit:host=www.google.com:midhost=midsld-1:tcp_ts=-600000:ip_id=zero:repeats=4 ^
--new ^
--name="Domain TLS" ^
--filter-tcp=80,443 ^
--hostlist="%LISTS%\list.txt" --hostlist="%LISTS%\list-user.txt" ^
--import=h ^
--payload=tls_client_hello ^
--lua-desync=fake:blob=tls_sochi_park:tcp_ts=-600000:repeats=5 ^
--lua-desync=fake:blob=stun2:tcp_ts=-600000:repeats=5 ^
--lua-desync=hostfakesplit:host=mail.ru:tcp_ts=-600000:repeats=5 ^
--payload=http_req ^
--lua-desync=fake:blob=tls_sochi_park:tcp_ts=-600000:repeats=5 ^
--lua-desync=hostfakesplit:host=mail.ru:tcp_ts=-600000:repeats=5 ^
--new ^
--name="IP Quic" ^
--filter-udp=443 ^
--ipset="%LISTS%\ipset.txt" ^
--import=h ^
--payload=quic_initial ^
--lua-desync=fake:blob=quic_google:repeats=11 ^
--new ^
--name="IP TLS" ^
--filter-tcp=80,443,8443 ^
--ipset="%LISTS%\ipset.txt" ^
--import=h ^
--payload=tls_client_hello ^
--lua-desync=fake:blob=tls_sochi_park:tcp_ts=-600000:repeats=5 ^
--lua-desync=fake:blob=stun2:tcp_ts=-600000:repeats=5 ^
--lua-desync=hostfakesplit:host=mail.ru:tcp_ts=-600000:repeats=5 ^
--payload=http_req ^
--lua-desync=fake:blob=tls_sochi_park:tcp_ts=-600000:repeats=5 ^
--lua-desync=hostfakesplit:host=mail.ru:tcp_ts=-600000:repeats=5
goto :run_strategy

:: Запуск службы
:run_strategy
cls
call :tcp_enable

set "SRVCNAME=zapret"
for /F %%a in ('echo prompt $E ^| cmd') do set "ESC=%%a"
set "GREEN=!ESC![32m"
set "RED=!ESC![31m"
set "RESET=!ESC![0m"

echo ===================================================
echo Удаление предыдущей стратегии...
echo ===================================================
net stop "%SRVCNAME%" >nul 2>&1
timeout /t 1 >nul 2>&1
sc delete "%SRVCNAME%" >nul 2>&1
net stop "WinDivert" >nul 2>&1
timeout /t 1 >nul 2>&1
sc delete "WinDivert" >nul 2>&1
net stop "WinDivert14" >nul 2>&1
sc delete "WinDivert14" >nul 2>&1
timeout /t 1 >nul

cls
echo ===================================================
echo Настройка автозапуска стратегии...
echo ===================================================

chcp 1251 >nul

set "SC_ARGS=!ARGS:"=\"!"

sc create "%SRVCNAME%" binPath= "\"%~dp0bin\winws2.exe\" !SC_ARGS!" DisplayName= "zapret DPI bypass : winws2" start= auto >nul
sc description "%SRVCNAME%" "zapret DPI bypass software" >nul

chcp 65001 >nul

reg add "HKCU\Environment" /v ZAPRET_ACTIVE_VAR /t REG_SZ /d "%VAR_NUM%" /f >nul 2>&1
set "ZAPRET_ACTIVE_VAR=%VAR_NUM%"

echo СТАТУС ЗАПУСКА СЛУЖБЫ Windows:
echo ------------------------------------------------===
sc start "%SRVCNAME%"
echo ------------------------------------------------===

timeout /t 2 >nul

sc query "%SRVCNAME%" | findstr /i "RUNNING" >nul
if !errorlevel!==0 (
    echo.
    echo !GREEN!===================================================!RESET!
    echo !GREEN! Вариант №%VAR_NUM% успешно добавлен в автозапуск!!RESET!
    echo !GREEN!===================================================!RESET!
) else (
    echo.
    echo !RED!===================================================!RESET!
    echo !RED![ОШИБКА] Не удалось запустить службу стратегии.!RESET!
    echo !RED!===================================================!RESET!
)

echo.
echo Нажмите любую клавишу для возврата в главное меню...
pause > nul
goto menu1

:: Таймштамп
:tcp_enable
netsh interface tcp show global | findstr /i "timestamps" | findstr /i "enabled" > nul || netsh interface tcp set global timestamps=enabled > nul 2>&1
exit /b
