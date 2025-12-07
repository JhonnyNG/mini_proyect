#!/bin/bash

# Script de Setup para Blog App - Rails
# Uso: bash setup.sh

echo "=========================================="
echo "Blog App - Rails Setup Script"
echo "=========================================="
echo ""

# Colores para output
RED='\033[0;31m'
GREEN='\033[0;32m'
YELLOW='\033[1;33m'
NC='\033[0m' # No Color

# Verificar Ruby
echo "Verificando Ruby..."
if ! command -v ruby &> /dev/null; then
    echo -e "${RED}Error: Ruby no está instalado${NC}"
    echo "Descarga desde: https://rubyinstaller.org/"
    exit 1
fi
RUBY_VERSION=$(ruby -v)
echo -e "${GREEN}✓ Ruby instalado: ${RUBY_VERSION}${NC}"
echo ""

# Verificar Rails
echo "Verificando Rails..."
if ! command -v rails &> /dev/null; then
    echo -e "${YELLOW}Rails no está instalado, instalando...${NC}"
    gem install rails
fi
RAILS_VERSION=$(rails -v)
echo -e "${GREEN}✓ Rails instalado: ${RAILS_VERSION}${NC}"
echo ""

# Verificar Bundler
echo "Verificando Bundler..."
if ! command -v bundle &> /dev/null; then
    echo -e "${YELLOW}Bundler no está instalado, instalando...${NC}"
    gem install bundler
fi
BUNDLER_VERSION=$(bundler -v)
echo -e "${GREEN}✓ Bundler instalado: ${BUNDLER_VERSION}${NC}"
echo ""

# Verificar PostgreSQL
echo "Verificando PostgreSQL..."
if ! command -v psql &> /dev/null; then
    echo -e "${RED}⚠ PostgreSQL no está instalado${NC}"
    echo "Descarga desde: https://www.postgresql.org/download/windows/"
    echo "Lee SETUP_POSTGRESQL.md para instrucciones detalladas"
    exit 1
fi
PG_VERSION=$(psql --version)
echo -e "${GREEN}✓ PostgreSQL instalado: ${PG_VERSION}${NC}"
echo ""

# Instalar gemas
echo "Instalando gemas con Bundler..."
bundle install
if [ $? -ne 0 ]; then
    echo -e "${RED}Error: No se pudieron instalar las gemas${NC}"
    exit 1
fi
echo -e "${GREEN}✓ Gemas instaladas${NC}"
echo ""

# Crear base de datos
echo "Creando base de datos..."
bundle exec rails db:create
if [ $? -ne 0 ]; then
    echo -e "${RED}Error: No se pudo crear la base de datos${NC}"
    echo "Verifica que PostgreSQL está ejecutándose"
    echo "Lee SETUP_POSTGRESQL.md para más detalles"
    exit 1
fi
echo -e "${GREEN}✓ Base de datos creada${NC}"
echo ""

# Ejecutar migraciones
echo "Ejecutando migraciones..."
bundle exec rails db:migrate
if [ $? -ne 0 ]; then
    echo -e "${RED}Error: Las migraciones fallaron${NC}"
    exit 1
fi
echo -e "${GREEN}✓ Migraciones completadas${NC}"
echo ""

# Cargar datos de prueba
echo "Cargando datos de prueba..."
bundle exec rails db:seed
if [ $? -ne 0 ]; then
    echo -e "${RED}Advertencia: Seeds no se pudieron cargar completamente${NC}"
fi
echo -e "${GREEN}✓ Datos de prueba cargados${NC}"
echo ""

echo "=========================================="
echo -e "${GREEN}¡Setup completado exitosamente!${NC}"
echo "=========================================="
echo ""
echo "Próximos pasos:"
echo "1. Inicia el servidor: bundle exec rails server"
echo "2. Abre http://localhost:3000"
echo "3. Usa las credenciales de prueba:"
echo "   - Email: admin@blog.com"
echo "   - Password: password123"
echo ""
echo "Para más información, lee README.md"
