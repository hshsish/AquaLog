# AquaLog

AquaLog — дневник аквариума для iPhone. Проект написан на Swift и SwiftUI.

## Что уже реализовано

- Первый запуск с Welcome Onboarding и интерактивной подводной иллюстрацией.
- Главный экран с обзором аквариума.
- Разделы: Home, Water, Life, Journal и Insights.
- Несколько аквариумов и выбор активного аквариума.
- Ручное добавление измерений воды, обитателей, растений и записей журнала.
- Экран аналитики и графики.
- Настройки, удаление аквариума и экспорт данных.
- Локальное хранение на SwiftData.

## Структура

- `App` — точка входа и сборка зависимостей.
- `Design` — общие стили и UI-компоненты.
- `Domain` — модели снимков экспорта, интерфейсы репозиториев и use cases.
- `Persistence` — SwiftData-модели и реализации репозиториев.
- `Features` — экраны и ViewModels по функциональным областям.

## Запуск

1. Открой `AquaLog.xcodeproj`.
2. Выбери схему `AquaLog`.
3. Укажи свой Team в Signing & Capabilities, если Xcode попросит.
4. Выбери iPhone Simulator или подключённый iPhone и нажми Run.

## Примечания по проекту

- Проектный файл `.pbxproj` взят из нового чистого проекта, созданного в Xcode. Старый `.pbxproj` не переносился.
- Исходники перенесены в новый проект без дублирующих `@main` и `ContentView`.
- Служебные `.gitkeep`, `xcuserdata`, `__MACOSX` и `.DS_Store` не включены в рабочую копию.
- `Assets.xcassets` нового проекта сохранён. В `AppIcon.appiconset` пока нет готового изображения иконки — его можно добавить отдельно.
- Архитектура уже разделена на основные слои, но отдельные экраны пока используют SwiftData напрямую. Это не законченный полный Clean Architecture-рефакторинг.

## Требования

Проект использует SwiftUI и SwiftData. Минимальную версию iOS и другие параметры сборки смотри в Build Settings текущего `AquaLog.xcodeproj`.
## Screenshots

<p align="center">
  <img src="screenshots/home.png" width="220" alt="Home Screen" />
  <img src="screenshots/water.png" width="220" alt="Water Parameters" />
  <img src="screenshots/life.png" width="220" alt="Aquatic Life" />
</p>

<p align="center">
  <img src="screenshots/events.png" width="220" alt="Events and Reminders" />
  <img src="screenshots/insights.png" width="220" alt="Analytics and Insights" />
</p>