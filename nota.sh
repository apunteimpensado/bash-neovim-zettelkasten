#!/bin/bash

# Script de Bash para crear notas rápido usando Neovim
# Versión mejorada - No destructiva

readonly PROJECT_DIR="${HOME}/notas"
readonly TIMESTAMP=$(date '+%d-%m-%Y %H:%M')

# Colores para output
readonly RED='\033[0;31m'
readonly GREEN='\033[0;32m'
readonly YELLOW='\033[1;33m'
readonly NC='\033[0m' # No Color

log_error() {
    echo -e "${RED}[ERROR]${NC} $1" >&2 
}

log_info() {
    echo -e "${GREEN}[INFO]${NC} $1" >&2
}

log_warning() {
    echo -e "${YELLOW}[ADVERTENCIA]${NC} $1" >&2
}

validar_entorno() {
    # Solo verificaciones, sin crear nada
    if [[ ! -d "$PROJECT_DIR" ]]; then
        log_error "El directorio $PROJECT_DIR no existe"
        log_info "Por favor, crea el directorio manualmente: mkdir -p $PROJECT_DIR"
        return 1
    fi
    
    if ! command -v nvim &> /dev/null; then
        log_error "Neovim no está instalado o no está en el PATH"
        return 1
    fi
    
    # Verificar que tenemos permisos de escritura
    if [[ ! -w "$PROJECT_DIR" ]]; then
        log_error "No tienes permisos de escritura en $PROJECT_DIR"
        return 1
    fi
    
    return 0
}

validar_nombre_archivo() {
    local nombre="$1"
    
    if [[ -z "$nombre" ]]; then
        log_error "El nombre del archivo no puede estar vacío"
        return 1
    fi
    
    if [[ "$nombre" =~ [^a-zA-Z0-9_\-] ]]; then
        log_error "El nombre '$nombre' contiene caracteres inválidos"
        log_info "Use solo letras, números, guiones y guiones bajos"
        return 1
    fi
    
    if [[ "${#nombre}" -gt 100 ]]; then
        log_error "El nombre es demasiado largo (máximo 100 caracteres)"
        return 1
    fi
    
    return 0
}

obtener_nombre() {
    while true; do
        read -p "Nombre del archivo (sin extension): " filename
        if validar_nombre_archivo "$filename"; then
            echo "$filename"
            return 0
        fi
    done
}

mostrar_ayuda() {
    cat << EOF
Uso: nota [NOMBRE_ARCHIVO]

Crear notas utilizando el método Zettelkasten con Neovim.

Ejemplos:
  nota                    # Modo interactivo
  nota mi_idea           # Crear nota con nombre específico
  nota --help            # Mostrar esta ayuda

El directorio de notas debe existir previamente en: $PROJECT_DIR
EOF
}

# Función para crear y abrir la nota
abrir_archivo() {
    local filename="$1"
    local i=""
    
    if [ ! -e "${PROJECT_DIR}/${filename}.mkd" ]; then
        # Si el nombre del archivo no existe, lo creamos
        touch "${PROJECT_DIR}/${filename}.mkd"
        log_info "Creando nueva nota: ${filename}.mkd"
    else
        # Si el nombre existe, usamos expansión aritmética para agregarle un número
        i=1
        while [ -e "${PROJECT_DIR}/${filename}${i}.mkd" ]; do
            ((i++))
            # Prevenir bucles infinitos
            if [[ $i -gt 1000 ]]; then
                log_error "Demasiados archivos con el mismo nombre base"
                exit 1
            fi
        done
        # Creamos el nuevo archivo
        touch "${PROJECT_DIR}/${filename}${i}.mkd"
        log_info "Creando nota: ${filename}${i}.mkd (el nombre original ya existía)"
    fi

    # Entramos al directorio con cd
    cd "${PROJECT_DIR}" || {
        log_error "No se pudo acceder al directorio $PROJECT_DIR"
        exit 1
    }

    # Conseguir el código de tiempo
    timestamp="$(date '+%d-%m-%Y %H:%M')"

    # Darle formato al archivo
    {
        echo -e "\n"
        echo "Nombre: ${filename}${i}"
        echo "Fecha: $timestamp"
        echo "ID: $(date '+%Y%m%d%H%M%S')"
        echo -e "\n"
        echo "Tags: "
        echo -e "\n\n"
        echo "Nota:"
        echo -e "\n\n\n"
        echo "Links:"
        echo -e "\n\n"
        echo "Referencias:"
        echo -e "\n\n"
        echo "---"
    } >>"${PROJECT_DIR}/${filename}${i}.mkd"

    # Abrir el archivo en Neovim
    NVIM_BINARY=$(which nvim)

    if [ -z "$NVIM_BINARY" ] || [ ! -x "$NVIM_BINARY" ]; then
        log_error "Neovim no fue encontrado en el sistema."
        exit 1
    else
        log_info "Abriendo nota en Neovim..."
        # env NVIM_APPNAME="nvim-escribir" "$NVIM_BINARY" "${PROJECT_DIR}/${filename}${i}.mkd" 
        # Desmarcar la linea anterior en caso de usar una configuración diferente a la default.  
        "$NVIM_BINARY" "${PROJECT_DIR}/${filename}${i}.mkd"
    fi
}

# --- Programa Principal ---

# Mostrar ayuda si se solicita
if [[ $# -eq 1 ]] && [[ "$1" == "--help" || "$1" == "-h" ]]; then
    mostrar_ayuda
    exit 0
fi

# Validar entorno primero
if ! validar_entorno; then
    exit 1
fi

# Si el nombre del archivo no fue asignado, pedirlo
if [[ $# -eq 0 ]]; then
    filename=$(obtener_nombre)
fi

# Si se asignaron más de un argumento, interrumpir el programa.
if [[ $# -gt 1 ]]; then
    log_error "Demasiados argumentos"
    echo "Ejemplo de uso: nota nombre_apunte"
    echo "Usa 'nota --help' para más información"
    exit 1
fi

# Si se asignó un argumento, revisar si es válido
if [[ $# -eq 1 ]]; then
    filename=$1
    if ! validar_nombre_archivo "$filename"; then
        exit 1
    fi
fi

abrir_archivo "$filename"