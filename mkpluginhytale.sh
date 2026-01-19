#!/bin/bash


# === Colors ===
BLACK="$(tput setaf 0)"
RED="$(tput setaf 1)"
GREEN="$(tput setaf 2)"
YELLOW="$(tput setaf 3)"
BLUE="$(tput setaf 4)"
MAGENTA="$(tput setaf 5)"
CYAN="$(tput setaf 6)"
WHITE="$(tput setaf 7)"
RESET="$(tput sgr 0)"
# === Text styles ===
BOLD="$(tput bold)"
UNDERLINE="$(tput smul)"
ITALIC="$(tput sitm)"
INVERT="$(tput smso)"
# === Background colors ===
BBLACK="$(tput setab 0)"
BRED="$(tput setab 1)"
BGREEN="$(tput setab 2)"
BYELLOW="$(tput setab 3)"
BBLUE="$(tput setab 4)"
BMAGENTA="$(tput setab 5)"
BCYAN="$(tput setab 6)"
BWHITE="$(tput setab 7)"
BRESET="$(tput sgr 0)"

function select_option {
    local selected=0
    local options=("$@")
    local num_options=${#options[@]}

    # Ocultar cursor y configurar trap para restaurar
    tput civis
    trap 'tput cnorm; exit' INT TERM

    while true; do
        # Limpiar pantalla y mostrar opciones
        clear
        echo "${YELLOW}Use ↑/↓ para navegar, Enter para seleccionar:${RESET}"
        echo
        for i in "${!options[@]}"; do
            if [[ $i -eq $selected ]]; then
                echo "${GREEN}▶ ${options[$i]}${RESET}"
            else
                echo "  ${options[$i]}"
            fi
        done
        echo

        # Leer entrada del teclado
        read -rsn3 key 2>/dev/null

        case "$key" in
            $'\x1b[A')  # Flecha arriba
                ((selected--))
                ;;
            $'\x1b[B')  # Flecha abajo
                ((selected++))
                ;;
            "")  # Enter
                break
                ;;
        esac

        # Mantener selección dentro de límites
        if [[ $selected -lt 0 ]]; then selected=$((num_options - 1)); fi
        if [[ $selected -ge $num_options ]]; then selected=0; fi
    done

    # Restaurar cursor
    tput cnorm
    return $selected
}


printf "

$BLUE ███╗   ███╗██╗  ██╗██████╗ ██╗     ██╗   ██╗ ██████╗ ██╗███╗   ██╗
$BLUE ████╗ ████║██║ ██╔╝██╔══██╗██║     ██║   ██║██╔════╝ ██║████╗  ██║
$BLUE ██╔████╔██║█████╔╝ ██████╔╝██║     ██║   ██║██║  ███╗██║██╔██╗ ██║
$BLUE ██║╚██╔╝██║██╔═██╗ ██╔═══╝ ██║     ██║   ██║██║   ██║██║██║╚██╗██║
$BLUE ██║ ╚═╝ ██║██║  ██╗██║     ███████╗╚██████╔╝╚██████╔╝██║██║ ╚████║
$BLUE ╚═╝     ╚═╝╚═╝  ╚═╝╚═╝     ╚══════╝ ╚═════╝  ╚═════╝ ╚═╝╚═╝  ╚═══╝

$MAGENTA Hytale $WHITE Version
$WHITE Developed by $RED Spectrasonic
$GREEN v1.0.0

"

# === Versions Variables ===


# Lombok
lombok_content=$(curl -s "https://central.sonatype.com/artifact/org.projectlombok/lombok")
LOMBOK_VERSION=$(echo "$lombok_content" | grep -oE 'pkg:maven/org\.projectlombok/lombok@([0-9]+\.[0-9]+\.[0-9]+)' | sed 's/.*@//' | head -n 1)

# Shadow-Gradle-Plugin
shadow_gradle_content=$(curl -s "https://central.sonatype.com/artifact/com.gradleup.shadow/shadow-gradle-plugin")
GRADLE_SHADOW_VERSION=$(echo "$shadow_gradle_content" | grep -oE 'pkg:maven/com.gradleup.shadow/shadow-gradle-plugin@([0-9]+\.[0-9]+\.[0-9]+(-[a-zA-Z0-9]+)?)' | sed 's/.*@//' | head -n 1)


# PAPERAPI_VERSION will be selected
# API_VERSION will be determined based on version
JAVA_VERSION="25"
PLUGIN_VERSION="1.0.0"

AUTHOR="spectrasonic"

# === Directories ===

BASE_DIR="src/main"
RESOURCES_DIR="${BASE_DIR}/resources"
JAVA_DIR="${BASE_DIR}/java/com/${AUTHOR}/${PROJECT_NAME}"
TEMPLATES_DIR="/opt/mkpluginhytale/templates"

# Parse arguments
if [ $# -eq 0 ]; then
    # No args, prompt for both
    :
elif [ $# -eq 1 ]; then
    # Only project name, prompt for compiler
    PROJECT_NAME="$1"
fi

if [ -z "$PROJECT_NAME" ]; then
    read -p "${BMAGENTA}${BLACK} Plugin Project:${RESET} " PROJECT_NAME
elif [ -d "$PROJECT_NAME" ]; then
    echo "${RED}El proyecto ya existe, ${WHITE}Usa otro nombre!"
    exit 1
fi

# === Project Setup ===

mkdir -p "$PROJECT_NAME"
echo "${WHITE}Using: ${CYAN}Gradle${RESET}"
# git clone git@github.com:spectrasonic117/mkplugin.git -q "$PWD/$PROJECT_NAME" --depth=1 --branch gradle
cd "$PWD/$PROJECT_NAME"

# Build.gradle file
Lombok=$LOMBOK_VERSION
cp "$TEMPLATES_DIR/build-template.gradle" build.gradle

# Settings.gradle
cp "$TEMPLATES_DIR/settings-template.gradle" settings.gradle
sed -i '' "s|\${PROJECT_NAME}|$PROJECT_NAME|g" settings.gradle

# gradle.properties
printf "org.gradle.jvmargs=-Xmx1G
org.gradle.caching=false
org.gradle.parallel=false
org.gradle.configuration-cache=false

# Vars

version=1.0.0
group=com.spectrasonic
projectName=$PROJECT_NAME
javaVersion=25

# Dependencies Vars
Lombok=$LOMBOK_VERSION
GradleShadow=$GRADLE_SHADOW_VERSION

# Manifest
plugin_group=\$projectName
plugin_description=A Plugin for Hytale
plugin_author=Spectrasonic
plugin_website=spectrasonic.xyz
plugin_main_entrypoint=com.spectrasonic.\$projectName.Main
server_version=*

" > gradle.properties

# Download Hytale Plugin Agent
command curl https://gitlab.com/Spectrasonic/agents/-/raw/master/Hytale_PluginDev_Agent.md -o ${PWD}/AGENTS.md

# Save Files
mkdir -p "$PWD/src/main/resources"
mkdir -p "$PWD/src/main/java/com/${AUTHOR}/${PROJECT_NAME}"/{managers,commands,events,listeners,enums}

# Hytale Manifest Json

printf '{"Group":"%s","Name":"%s","Version":"%s","Description":"A Plugin for Hytale","Authors":[{"Name":"%s"}],"Website":"spectrasonic.xyz","ServerVersion":"*","Dependencies":{},"OptionalDependencies":{},"DisabledByDefault":false,"IncludesAssetPack":true,"Main":"com.%s.%s.Main"}' "$AUTHOR" "$PROJECT_NAME" "$PLUGIN_VERSION" "$AUTHOR" "$AUTHOR" "$PROJECT_NAME" > "$PWD/src/main/resources/manifest.json"


# Copy Main Class Template
cp "$TEMPLATES_DIR/Main-template.java" "${PWD}/src/main/java/com/${AUTHOR}/${PROJECT_NAME}/Main.java"
sed -i '' "s|\${AUTHOR}|$AUTHOR|g" "${PWD}/src/main/java/com/${AUTHOR}/${PROJECT_NAME}/Main.java"
sed -i '' "s|\${PROJECT_NAME}|$PROJECT_NAME|g" "${PWD}/src/main/java/com/${AUTHOR}/${PROJECT_NAME}/Main.java"

# Copy Command Manager Template
cp "$TEMPLATES_DIR/CommandManager-template.java" "${PWD}/src/main/java/com/${AUTHOR}/${PROJECT_NAME}/managers/CommandManager.java"
sed -i '' "s|\${AUTHOR}|$AUTHOR|g" "${PWD}/src/main/java/com/${AUTHOR}/${PROJECT_NAME}/managers/CommandManager.java"
sed -i '' "s|\${PROJECT_NAME}|$PROJECT_NAME|g" "${PWD}/src/main/java/com/${AUTHOR}/${PROJECT_NAME}/managers/CommandManager.java"

# Copy Event Manager Template
cp "$TEMPLATES_DIR/EventManager-template.java" "${PWD}/src/main/java/com/${AUTHOR}/${PROJECT_NAME}/managers/EventManager.java"
sed -i '' "s|\${AUTHOR}|$AUTHOR|g" "${PWD}/src/main/java/com/${AUTHOR}/${PROJECT_NAME}/managers/EventManager.java"
sed -i '' "s|\${PROJECT_NAME}|$PROJECT_NAME|g" "${PWD}/src/main/java/com/${AUTHOR}/${PROJECT_NAME}/managers/EventManager.java"

# Copy Config Manager Template
cp "$TEMPLATES_DIR/ConfigManager-template.java" "${PWD}/src/main/java/com/${AUTHOR}/${PROJECT_NAME}/managers/ConfigManager.java"
sed -i '' "s|\${AUTHOR}|$AUTHOR|g" "${PWD}/src/main/java/com/${AUTHOR}/${PROJECT_NAME}/managers/ConfigManager.java"
sed -i '' "s|\${PROJECT_NAME}|$PROJECT_NAME|g" "${PWD}/src/main/java/com/${AUTHOR}/${PROJECT_NAME}/managers/ConfigManager.java"

# Remove .git if exists and reinitialize
if [ -d .git ]; then
    command rm -rf .git/
fi
command git init -q

# Git Commands
command git add .
command git commit -m "🌱 - Initial Plugin Commit"
command git checkout -b dev

echo ""
# Print Project Info
echo "Project: ${MAGENTA}${PROJECT_NAME}${RESET} created successfully.${RESET}"
echo "Compiler: ${CYAN}Gradle${RESET}"
echo "Hytale Version: ${MAGENTA}*${RESET}"
