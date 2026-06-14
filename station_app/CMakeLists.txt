cmake_minimum_required(VERSION 3.16)
project(station_app VERSION 1.0 LANGUAGES CXX)

set(CMAKE_CXX_STANDARD 17)
set(CMAKE_CXX_STANDARD_REQUIRED ON)

# Включаем автоматическую генерацию метаобъектов Qt (MOC, RCC, UIC)
set(CMAKE_AUTOMOC ON)
set(CMAKE_AUTORCC ON)
set(CMAKE_AUTOUIC ON)

# Ищем необходимые модули Qt6
find_package(Qt6 COMPONENTS Core Gui Qml Quick Network Mqtt REQUIRED)

# Перечисляем все наши файлы исходного кода
set(SOURCES
    src/main.cpp
    src/network/MqttClient.h
    src/network/MqttClient.cpp
    src/models/BatteryData.h
    src/models/BatteryData.cpp
    # Сюда будем добавлять файлы из core/, network/, models/ по мере написания
)

add_executable(station_app ${SOURCES} "src/network/MqttClient.h" "src/models/BatteryData.cpp")

# Регистрируем QML файлы в систему ресурсов Qt
qt_add_qml_module(station_app
    URI station_app
    VERSION 1.0
    QML_FILES
        src/ui/main.qml
)

# Связываем проект с библиотеками Qt6
target_link_libraries(station_app PRIVATE 
    Qt6::Core 
    Qt6::Gui 
    Qt6::Qml 
    Qt6::Quick 
    Qt6::Network
    Qt6::Mqtt
)
