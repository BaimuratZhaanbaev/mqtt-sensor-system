import QtQuick
import QtQuick.Controls
import QtQuick.Layouts

Window {
    id: root
    width: 1024
    height: 768
    visible: true
    title: "BMS Predictive Analytics Station"
    color: "#121214"

    // Окно видимости графика: 300 секунд (300 точек данных)
    property int maxPoints: 300
    property var tempHistory: []
    property var voltHistory: []
    property var currHistory: []
                
    // Глобальные границы шкал
    property double minY_temp: 15.0
    property double maxY_temp: 80.0
    property double minY_volt: 0.0
    property double maxY_volt: 5.0  
    property double minY_curr: -5.0
    property double maxY_curr: 25.0 

    // Единый синхронный слушатель бэкенда
    Connections {
        target: battery
                    
        function onTemperatureChanged() {
            // 1. Пушим температуру синхронно
            tempHistory.push(battery.temperature)
            if (tempHistory.length > root.maxPoints) tempHistory.shift()
                        
            // Динамический масштаб для температурной шкалы
            if (battery.temperature > maxY_temp - 5) maxY_temp = battery.temperature + 10
            if (battery.temperature < minY_temp + 5) minY_temp = Math.max(0, battery.temperature - 10)

            // 2. Пушим напряжение синхронно в глобальный массив
            voltHistory.push(battery.voltage)
            if (voltHistory.length > root.maxPoints) voltHistory.shift()

            // 3. Пушим ток синхронно в глобальный массив
            currHistory.push(battery.current)
            if (currHistory.length > root.maxPoints) currHistory.shift()

            // КРИТИЧЕСКИ ВАЖНО: Переприсваиваем массивы, чтобы QML оповестил Canvas об изменениях!
            root.tempHistory = tempHistory
            root.voltHistory = voltHistory
            root.currHistory = currHistory

            // Обновляем холст графика
            tempCanvas.requestPaint()
        }
    }

    ColumnLayout {
        anchors.fill: parent
        anchors.margins: 15
        spacing: 15

        // Верхняя панель статуса
        RowLayout {
            Layout.fillWidth: true
            
            Text { 
                text: "СТАНЦИЯ МОНИТОРИНГА БАТАРЕИ"
                color: "#FFFFFF"
                font.pixelSize: 18
                font.bold: true 
            }
            
            Item { 
                Layout.fillWidth: true 
            }
            
            Text { 
                text: "ID: " + battery.batteryId
                color: "#8A8A93"
                font.pixelSize: 16 
            }
            
            Rectangle {
                width: 12
                height: 12
                radius: 6
                color: battery.status === "NORMAL_CHARGE" ? "#4CD964" : battery.status === "THERMAL_RUNAWAY" ? "#FF3B30" : "#FFCC00"
            }
            
            Text {
                text: battery.status
                color: battery.status === "NORMAL_CHARGE" ? "#4CD964" : battery.status === "THERMAL_RUNAWAY" ? "#FF3B30" : "#FFCC00"
                font.pixelSize: 16
                font.bold: true
            }
        }

        Rectangle { 
            Layout.fillWidth: true
            height: 1
            color: "#2A2A30" 
        }

        // Основная рабочая зона
        RowLayout {
            Layout.fillWidth: true
            Layout.fillHeight: true
            spacing: 15

            // ЛЕВАЯ ПАНЕЛЬ: Цифровые индикаторы и пульт управления
            ColumnLayout {
                Layout.preferredWidth: 300
                Layout.fillHeight: true
                spacing: 15

                // 1. Карточка: ТЕМПЕРАТУРА
                Rectangle {
                    Layout.fillWidth: true
                    Layout.preferredHeight: 100
                    color: "#1E1E22"
                    radius: 8
                    border.color: "#2A2A30"
                    
                    Column {
                        anchors.centerIn: parent
                        spacing: 5
                        Text { 
                            text: "ТЕМПЕРАТУРА"
                            color: "#8A8A93"
                            font.pixelSize: 12
                            anchors.horizontalCenter: parent.horizontalCenter 
                        }
                        Text { 
                            text: battery.temperature.toFixed(2) + " °C"
                            color: "#FF9500"
                            font.pixelSize: 28
                            font.bold: true
                            anchors.horizontalCenter: parent.horizontalCenter 
                        }
                    }
                }

                // 2. Карточка: НАПРЯЖЕНИЕ
                Rectangle {
                    Layout.fillWidth: true
                    Layout.preferredHeight: 100
                    color: "#1E1E22"
                    radius: 8
                    border.color: "#2A2A30"
                    
                    Column {
                        anchors.centerIn: parent
                        spacing: 5
                        Text { 
                            text: "НАПРЯЖЕНИЕ"
                            color: "#8A8A93"
                            font.pixelSize: 12
                            anchors.horizontalCenter: parent.horizontalCenter 
                        }
                        Text { 
                            text: battery.voltage.toFixed(3) + " V"
                            color: "#007AFF"
                            font.pixelSize: 28
                            font.bold: true
                            anchors.horizontalCenter: parent.horizontalCenter 
                        }
                    }
                }

                // 3. Карточка: ТОК ЗАРЯДА
                Rectangle {
                    Layout.fillWidth: true
                    Layout.preferredHeight: 100
                    color: "#1E1E22"
                    radius: 8
                    border.color: "#2A2A30"
                    
                    Column {
                        anchors.centerIn: parent
                        spacing: 5
                        Text { 
                            text: "ТОК ЗАРЯДА"
                            color: "#8A8A93"
                            font.pixelSize: 12
                            anchors.horizontalCenter: parent.horizontalCenter 
                        }
                        Text { 
                            text: battery.current.toFixed(1) + " A"
                            color: "#4CD964"
                            font.pixelSize: 28
                            font.bold: true
                            anchors.horizontalCenter: parent.horizontalCenter 
                        }
                    }
                }

                // Пульт управления симулятором
                Rectangle {
                    Layout.fillWidth: true
                    Layout.preferredHeight: 220
                    color: "#1E1E22"
                    radius: 8
                    border.color: "#3A3A40"
                    
                    ColumnLayout {
                        anchors.fill: parent
                        anchors.margins: 15
                        spacing: 12

                        Text {
                            text: "УПРАВЛЕНИЕ СИМУЛЯТОРОМ"
                            color: "#FFFFFF"
                            font.pixelSize: 12
                            font.bold: true
                            Layout.alignment: Qt.AlignLeft
                        }

                        RowLayout {
                            Layout.fillWidth: true
                            spacing: 10
                            
                            Button {
                                id: startBtn
                                Layout.fillWidth: true
                                Layout.preferredHeight: 35
                                text: "СТАРТ"
                                
                                contentItem: Text {
                                    text: startBtn.text
                                    color: "#FFFFFF"
                                    font.bold: true
                                    horizontalAlignment: Text.AlignHCenter
                                    verticalAlignment: Text.AlignVCenter
                                }
                                background: Rectangle {
                                    color: startBtn.down ? "#2E7D32" : "#4CD964"
                                    radius: 6
                                }
                                onClicked: backend.sendControlCommand("start")
                            }
                            
                            Button {
                                id: stopBtn
                                Layout.fillWidth: true
                                Layout.preferredHeight: 35
                                text: "СТОП"
                                
                                contentItem: Text {
                                    text: stopBtn.text
                                    color: "#FFFFFF"
                                    font.bold: true
                                    horizontalAlignment: Text.AlignHCenter
                                    verticalAlignment: Text.AlignVCenter
                                }
                                background: Rectangle {
                                    color: stopBtn.down ? "#C62828" : "#FF3B30"
                                    radius: 6
                                }
                                onClicked: backend.sendControlCommand("stop")
                            }
                        }

                        Rectangle { 
                            Layout.fillWidth: true
                            height: 1
                            color: "#2A2A30" 
                        }

                        Text {
                            text: "ИМИТАЦИЯ РЕЖИМА BMS:"
                            color: "#8A8A93"
                            font.pixelSize: 11
                        }

                        ComboBox {
                            id: modeSelector
                            Layout.fillWidth: true
                            Layout.preferredHeight: 35
                            model: ["NORMAL_CHARGE", "THERMAL_RUNAWAY", "SHORT_CIRCUIT", "DISCHARGE", "IDLE"]
                            
                            contentItem: Text {
                                text: modeSelector.currentText
                                color: "#FFFFFF"
                                font.pixelSize: 13
                                verticalAlignment: Text.AlignVCenter
                                leftPadding: 10
                            }
                            
                            background: Rectangle {
                                color: "#2A2A30"
                                border.color: "#44444A"
                                radius: 6
                            }

                            onActivated: {
                                backend.sendControlCommand("set_mode", currentText)
                            }
                        }
                    }
                }

                Item { 
                    Layout.fillHeight: true 
                }
            }

            // ПРАВАЯ ПАНЕЛЬ: Многоканальный синхронный график
            Rectangle {
                Layout.fillWidth: true
                Layout.fillHeight: true
                Layout.preferredWidth: 650
                color: "#1E1E22"
                radius: 8
                border.color: "#2A2A30"

                // Индивидуальные границы шкал для расчета координат Y (локальные)
                property double minY_volt_local: 2.5
                property double maxY_volt_local: 4.5
                property double minY_curr_local: -10.0
                property double maxY_curr_local: 50.0

                // Легенда графика
                Row {
                    id: chartLegend
                    anchors.top: parent.top
                    anchors.left: parent.left
                    anchors.margins: 15
                    spacing: 20
                
                    Text { 
                        text: "Осциллограмма BMS:"
                        color: "#FFFFFF"
                        font.bold: true
                        font.pixelSize: 14 
                    }
                
                    Row { 
                        spacing: 5
                        Rectangle { 
                            width: 12
                            height: 4
                            color: "#FF9500"
                            anchors.verticalCenter: parent.verticalCenter 
                        }
                        Text { 
                            text: "Температура"
                            color: "#8A8A93"
                            font.pixelSize: 12 
                        } 
                    }
                
                    Row { 
                        spacing: 5
                        Rectangle { 
                            width: 12
                            height: 4
                            color: "#007AFF"
                            anchors.verticalCenter: parent.verticalCenter 
                        }
                        Text { 
                            text: "Напряжение"
                            color: "#8A8A93"
                            font.pixelSize: 12 
                        } 
                    }
                
                    Row { 
                        spacing: 5
                        Rectangle { 
                            width: 12
                            height: 4
                            color: "#4CD964"
                            anchors.verticalCenter: parent.verticalCenter 
                        }
                        Text { 
                            text: "Ток заряда"
                            color: "#8A8A93"
                            font.pixelSize: 12 
                        } 
                    }
                }

                Canvas {
                    id: tempCanvas
                    anchors.left: parent.left
                    anchors.right: parent.right
                    anchors.bottom: parent.bottom
                    anchors.top: chartLegend.bottom
                    anchors.margins: 35

                    onPaint: {
                        var ctx = getContext("2d")
                        ctx.clearRect(0, 0, width, height)

                        var paddingLeft = 50
                        var paddingBottom = 30
                        var graphWidth = width - paddingLeft
                        var graphHeight = height - paddingBottom

                        // --- 1. РИСУЕМ СЕТКУ И ОСЬ X ---
                        ctx.strokeStyle = "#2A2A30"
                        ctx.lineWidth = 1
                        ctx.fillStyle = "#8A8A93"
                        ctx.font = "10px sans-serif"

                        var gridLines = 5
                        for (var g = 0; g <= gridLines; g++) {
                            var ratio = g / gridLines
                            var gridY = graphHeight - (ratio * graphHeight)
                            
                            ctx.beginPath()
                            ctx.moveTo(paddingLeft, gridY)
                            ctx.lineTo(width, gridY)
                            ctx.stroke()

                            // Температурные метки слева (динамические)
                            var valY = root.minY_temp + (ratio * (root.maxY_temp - root.minY_temp))
                            ctx.fillText(valY.toFixed(0) + "°C", 0, gridY + 4)
                        }

                        // Нижняя черта оси X
                        ctx.strokeStyle = "#44444A"
                        ctx.lineWidth = 2
                        ctx.beginPath()
                        ctx.moveTo(paddingLeft, graphHeight)
                        ctx.lineTo(width, graphHeight)
                        ctx.stroke()

                        // Подписи времени на оси X (от -300с до 0с с шагом в 60 секунд)
                        for (var t = 0; t <= 5; t++) {
                            var xRatio = t / 5
                            var gridX = paddingLeft + (xRatio * (graphWidth - 10))
                            var sec = -300 + (t * 60)
                            ctx.fillText(sec + "с", gridX - 10, height - 10)
                        }

                        // Шаг X жестко привязан к максимальному окну видимости (maxPoints)
                        var stepX = (graphWidth - 10) / (root.maxPoints - 1)
                        ctx.lineWidth = 3
                        ctx.lineJoin = "round"
                        ctx.lineCap = "round"

                        // --- 2. РИСУЕМ ЛИНИЮ 1: ТЕМПЕРАТУРА (Оранжевая) ---
                        if (root.tempHistory.length >= 2) {
                            ctx.strokeStyle = "#FF9500"
                            ctx.beginPath()
                            for (var i = 0; i < root.tempHistory.length; i++) {
                                var tY = graphHeight - ((root.tempHistory[i] - root.minY_temp) / (root.maxY_temp - root.minY_temp)) * graphHeight
                                var tX = paddingLeft + (i * stepX)
                                if (i === 0) ctx.moveTo(tX, tY); else ctx.lineTo(tX, tY)
                            }
                            ctx.stroke()
                        }

                        // --- 3. РИСУЕМ ЛИНИЮ 2: НАПРЯЖЕНИЕ (Синяя) ---
                        if (root.voltHistory.length >= 2) {
                            ctx.strokeStyle = "#007AFF"
                            ctx.beginPath()
                            for (var j = 0; j < root.voltHistory.length; j++) {
                                // ИСПРАВЛЕНО: используются root.minY_volt и root.maxY_volt
                                var vY = graphHeight - ((root.voltHistory[j] - root.minY_volt) / (root.maxY_volt - root.minY_volt)) * graphHeight
                                var vX = paddingLeft + (j * stepX)
                                if (j === 0) ctx.moveTo(vX, vY);
                                else ctx.lineTo(vX, vY)
                            }
                            ctx.stroke()
                        }

                        // --- 4. РИСУЕМ ЛИНИЮ 3: ТОК ЗАРЯДА (Зеленая) ---
                        if (root.currHistory.length >= 2) {
                            ctx.strokeStyle = "#4CD964"
                            ctx.beginPath()
                            for (var k = 0; k < root.currHistory.length; k++) {
                                // ИСПРАВЛЕНО: используются root.minY_curr и root.maxY_curr
                                var cY = graphHeight - ((root.currHistory[k] - root.minY_curr) / (root.maxY_curr - root.minY_curr)) * graphHeight
                                var cX = paddingLeft + (k * stepX)
                                if (k === 0) ctx.moveTo(cX, cY);
                                else ctx.lineTo(cX, cY)
                            }
                            ctx.stroke()
                        }
                    }
                }
            }            
        }
    }
}