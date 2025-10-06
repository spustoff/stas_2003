#!/bin/bash

# TaskRoad Master Build Check Script
# Автоматически проверяет сборку и выводит ошибки если они есть

echo "🚀 Проверка сборки TaskRoad Master..."
echo "=================================="

# Очистка предыдущей сборки
echo "🧹 Очистка предыдущей сборки..."
xcodebuild clean -scheme "stas_2003" > /dev/null 2>&1

# Сборка проекта
echo "🔨 Сборка проекта..."
BUILD_OUTPUT=$(xcodebuild build -scheme "stas_2003" -destination 'platform=iOS Simulator,name=iPhone 15,OS=17.5' 2>&1)
BUILD_EXIT_CODE=$?

if [ $BUILD_EXIT_CODE -eq 0 ]; then
    echo "✅ Сборка успешна!"
    echo ""
    echo "📱 Приложение готово к запуску"
    echo "🎯 TaskRoad Master - Gamified Task & Team Management"
    echo ""
    echo "Основные функции:"
    echo "• Геймифицированное управление задачами"
    echo "• Командная работа и совместные проекты"
    echo "• Визуальные временные шкалы проектов"
    echo "• Система достижений и наград"
    echo "• Современный UI в стиле Apple"
else
    echo "❌ Сборка не удалась!"
    echo ""
    echo "Ошибки компиляции:"
    echo "$BUILD_OUTPUT" | grep -A 5 -B 5 "error:"
    echo ""
    echo "Для исправления ошибок запустите:"
    echo "xcodebuild build -scheme \"stas_2003\" -destination 'platform=iOS Simulator,name=iPhone 15,OS=17.5'"
fi

echo ""
echo "=================================="
echo "Скрипт завершен с кодом: $BUILD_EXIT_CODE"
