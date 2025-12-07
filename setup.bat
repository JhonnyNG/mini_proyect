@echo off
REM Script de Setup para Blog App - Rails (Windows)
REM Uso: setup.bat

setlocal enabledelayedexpansion

echo ==========================================
echo Blog App - Rails Setup Script (Windows)
echo ==========================================
echo.

REM Verificar Ruby
echo Verificando Ruby...
where ruby >nul 2>nul
if %ERRORLEVEL% NEQ 0 (
    echo Error: Ruby no esta instalado
    echo Descarga desde: https://rubyinstaller.org/
    exit /b 1
)
for /f "tokens=*" %%i in ('ruby -v') do set RUBY_VERSION=%%i
echo [OK] Ruby instalado: %RUBY_VERSION%
echo.

REM Verificar Rails
echo Verificando Rails...
where rails >nul 2>nul
if %ERRORLEVEL% NEQ 0 (
    echo Rails no esta instalado, instalando...
    call gem install rails
)
for /f "tokens=*" %%i in ('rails -v') do set RAILS_VERSION=%%i
echo [OK] Rails instalado: %RAILS_VERSION%
echo.

REM Verificar Bundler
echo Verificando Bundler...
where bundler >nul 2>nul
if %ERRORLEVEL% NEQ 0 (
    echo Bundler no esta instalado, instalando...
    call gem install bundler
)
for /f "tokens=*" %%i in ('bundler -v') do set BUNDLER_VERSION=%%i
echo [OK] Bundler instalado: %BUNDLER_VERSION%
echo.

REM Verificar PostgreSQL
echo Verificando PostgreSQL...
where psql >nul 2>nul
if %ERRORLEVEL% NEQ 0 (
    echo [ADVERTENCIA] PostgreSQL no esta instalado
    echo Descarga desde: https://www.postgresql.org/download/windows/
    echo Lee SETUP_POSTGRESQL.md para instrucciones detalladas
    exit /b 1
)
for /f "tokens=*" %%i in ('psql --version') do set PG_VERSION=%%i
echo [OK] PostgreSQL instalado: %PG_VERSION%
echo.

REM Instalar gemas
echo Instalando gemas con Bundler...
call bundle install
if %ERRORLEVEL% NEQ 0 (
    echo Error: No se pudieron instalar las gemas
    exit /b 1
)
echo [OK] Gemas instaladas
echo.

REM Crear base de datos
echo Creando base de datos...
call bundle exec rails db:create
if %ERRORLEVEL% NEQ 0 (
    echo Error: No se pudo crear la base de datos
    echo Verifica que PostgreSQL esta ejecutandose
    echo Lee SETUP_POSTGRESQL.md para mas detalles
    exit /b 1
)
echo [OK] Base de datos creada
echo.

REM Ejecutar migraciones
echo Ejecutando migraciones...
call bundle exec rails db:migrate
if %ERRORLEVEL% NEQ 0 (
    echo Error: Las migraciones fallaron
    exit /b 1
)
echo [OK] Migraciones completadas
echo.

REM Cargar datos de prueba
echo Cargando datos de prueba...
call bundle exec rails db:seed
if %ERRORLEVEL% NEQ 0 (
    echo [ADVERTENCIA] Seeds no se pudieron cargar completamente
)
echo [OK] Datos de prueba cargados
echo.

echo ==========================================
echo [COMPLETADO] Setup exitoso!
echo ==========================================
echo.
echo Proximos pasos:
echo 1. Inicia el servidor: bundle exec rails server
echo 2. Abre http://localhost:3000
echo 3. Usa las credenciales de prueba:
echo    - Email: admin@blog.com
echo    - Password: password123
echo.
echo Para mas informacion, lee README.md
echo.
pause
