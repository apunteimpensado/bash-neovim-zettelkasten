# EXPLICACIÓN DEL SCRIPT DE BASH PARA NOTAS ZETTELKASTEN

## DESCRIPCIÓN GENERAL:

Este script automatiza la creación de notas utilizando el método Zettelkasten,
combinando la terminal con Neovim para una captura rápida de ideas.

Inspirado por el post de este blog: https://mischavandenburg.com/zet/neovim-zettelkasten/

Se puede encontrar mi apunte sobre el tema en: https://apunteimpensado.com/tomar-notas-con-el-metodo-zettelkasten-usando-bash-neovim-markdown/

FUNCIONAMIENTO PRINCIPAL:

1. VALIDACIÓN DEL ENTORNO:

   - Verifica que exista el directorio ~/notas/ (NO lo crea automáticamente, tenemos que crearlo antes)
   - Comprueba que Neovim esté instalado y disponible
   - Confirma permisos de escritura en el directorio

2. CAPTURA DEL NOMBRE:
   Opción 1: Modo interactivo (sin argumentos)
   $ ./nota

   Solicita nombre del archivo

   Opción 2: Con argumento
   $ ./nota mi_idea

3. VALIDACIÓN DEL NOMBRE:

   - Solo permite letras, números, guiones y guiones bajos
   - Rechaza espacios, caracteres especiales y extensiones
   - Máximo 100 caracteres de longitud

4. CREACIÓN DEL ARCHIVO:

   - Si el nombre existe: agrega número secuencial (mi_idea1.mkd, mi_idea2.mkd)
   - Límite de 1000 archivos con mismo nombre para evitar bucles infinitos
   - Crea estructura predefinida con secciones:
     - Nombre y fecha
     - Tags/etiquetas
     - Contenido principal
     - Enlaces internos
     - Referencias

5. APERTURA EN NEOVIM:
   - Cambia al directorio de notas
   - Abre automáticamente el archivo creado en Neovim
   - Permite edición inmediata

## CARACTERÍSTICAS DE SEGURIDAD:

- NO MODIFICA ARCHIVOS EXISTENTES: Solo crea nuevos archivos
- MENSAJES CLAROS: Informa errores y próximos pasos

## SECCIONES DEL ARCHIVO CREADO:

Nombre: [nombre del archivo]
Fecha: [fecha actual]
ID: [timestamp único]

Tags:
[área para etiquetas #como_esta]

Nota:
[área para contenido principal]

Links:
[enlaces a otras notas]

Referencias:
[fuentes externas o bibliografía]

---

## ESTRUCTURA DEL CÓDIGO:

1. Configuración inicial (variables y colores)
2. Funciones de logging (mensajes con colores)
3. validar_entorno() - verifica pre-requisitos
4. validar_nombre_archivo() - reglas de nomenclatura
5. obtener_nombre() - entrada interactiva
6. mostrar_ayuda() - documentación del script
7. abrir_archivo() - lógica principal de creación
8. Lógica de argumentos y flujo principal

## USO TÍPICO:

1. Crear directorio manualmente:
   mkdir -p ~/notas/

2. Hacer el script ejecutable:
   chmod +x nota

3. Usar normalmente:
   ./nota idea_brillante

4. O con alias en .bashrc:
   alias nota="/ruta/al/script/nota"

## VENTAJAS:

- Rápido: creación y edición en un comando
- Consistente: todas las notas siguen misma estructura
- Portable: solo depende de Bash y Neovim
- No intrusivo: no modifica el sistema
- Extensible: fácil de personalizar

## NOTAS:

- Los archivos se guardan como .mkd (Markdown)
- El ID único ayuda en búsquedas y referencias
- La estructura facilita el método Zettelkasten
- Los enlaces entre notas se hacen manualmente con Markdown
