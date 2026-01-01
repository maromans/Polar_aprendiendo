#!/usr/bin/env bash
set -e

# ==============================
# Configuración
# ==============================
PYTHON_VERSION="3.14.0"
ENV_NAME="polar-314"
PROJECT_NAME="$1"

if [ -z "$PROJECT_NAME" ]; then
  echo "Uso: ./init_polars_project.sh <nombre_proyecto>"
  exit 1
fi

# ==============================
# Crear proyecto
# ==============================
mkdir -p "$PROJECT_NAME"
cd "$PROJECT_NAME"

echo "▶ Proyecto: $PROJECT_NAME"

# ==============================
# Crear virtualenv
# ==============================
echo "▶ Creando virtualenv $ENV_NAME con Python $PYTHON_VERSION"
pyenv virtualenv "$PYTHON_VERSION" "$ENV_NAME" || true

pyenv local "$ENV_NAME"

# ==============================
# Verificación
# ==============================
echo "▶ Python activo:"
python --version
echo "▶ Ejecutable:"
python -c "import sys; print(sys.executable)"

# ==============================
# Dependencias base
# ==============================
echo "▶ Instalando dependencias base"
pip install --upgrade pip
pip install \
  polars \
  notebook \
  ipykernel \
  pyarrow

# ==============================
# Registrar kernel
# ==============================
echo "▶ Registrando kernel Jupyter"
python -m ipykernel install \
  --user \
  --name "$ENV_NAME" \
  --display-name "Python $PYTHON_VERSION ($ENV_NAME)"

# ==============================
# Estructura de proyecto
# ==============================
echo "▶ Creando estructura de carpetas"

mkdir -p data notebooks

cat << EOF > notebooks/00_setup.ipynb
{
 "cells": [],
 "metadata": {
  "kernelspec": {
   "display_name": "Python $PYTHON_VERSION ($ENV_NAME)",
   "language": "python",
   "name": "$ENV_NAME"
  },
  "language_info": {
   "name": "python"
  }
 },
 "nbformat": 4,
 "nbformat_minor": 5
}
EOF

# ==============================
# Congelar requirements
# ==============================
pip freeze > requirements.txt

echo "✅ Proyecto listo."
echo "▶ Ejecuta: jupyter notebook"
