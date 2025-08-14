import QtQuick
import QtQuick.Controls
import QtQuick.Layouts
import QtQuick.Dialogs
import OpenGL 1.0

ApplicationWindow {
    id: window
    width: 1200
    height: 800
    visible: true
    title: qsTr("3D OpenGL Renderer")

    // Property untuk log events
    property var logMessages: []
    
    function addLogMessage(message, type) {
        var timestamp = new Date().toLocaleTimeString()
        var logEntry = timestamp + " - " + message
        logMessages.push({
            text: logEntry,
            type: type || "info"
        })
        // Batasi maksimal 100 log entries
        if (logMessages.length > 100) {
            logMessages.shift()
        }
        logListModel.clear()
        for (var i = 0; i < logMessages.length; i++) {
            logListModel.append(logMessages[i])
        }
    }

    ListModel {
        id: logListModel
    }

    RowLayout {
        anchors.fill: parent
        spacing: 10

        // Control Panel
        Rectangle {
            Layout.preferredWidth: 300
            Layout.fillHeight: true
            color: "#ffffff"
            border.color: "#555"

            ScrollView {
                anchors.fill: parent
                anchors.margins: 10

                ColumnLayout {
                    width: parent.width - 20
                    spacing: 15

                    Text {
                        text: "3D Object Controls"
                        color: "black"
                        font.bold: true
                        font.pixelSize: 16
                        Layout.fillWidth: true
                    }

                    GroupBox {
                        title: "Add Objects"
                        Layout.fillWidth: true
                        
                        ColumnLayout {
                            anchors.fill: parent

                            Button {
                                text: "Add Cube"
                                Layout.fillWidth: true
                                onClicked: {
                                    var x = Math.random() * 4 - 2
                                    var y = Math.random() * 4 - 2
                                    var z = Math.random() * 4 - 2
                                    renderer.addCube(x, y, z, 0.5,
                                        Qt.rgba(Math.random(), Math.random(), Math.random(), 1)
                                    )
                                    window.addLogMessage("Added cube at (" + x.toFixed(2) + ", " + y.toFixed(2) + ", " + z.toFixed(2) + ")", "success")
                                }
                            }

                            Button {
                                text: "Add Sphere"
                                Layout.fillWidth: true
                                onClicked: {
                                    var x = Math.random() * 4 - 2
                                    var y = Math.random() * 4 - 2
                                    var z = Math.random() * 4 - 2
                                    renderer.addSphere(x, y, z, 0.3, 20,
                                        Qt.rgba(Math.random(), Math.random(), Math.random(), 1)
                                    )
                                    window.addLogMessage("Added sphere at (" + x.toFixed(2) + ", " + y.toFixed(2) + ", " + z.toFixed(2) + ")", "success")
                                }
                            }

                            Button {
                                text: "Load OBJ File"
                                Layout.fillWidth: true
                                onClicked: {
                                    fileDialog.open()
                                    window.addLogMessage("Opening file dialog...", "info")
                                }
                            }

                            Button {
                                text: "Clear All"
                                Layout.fillWidth: true
                                onClicked: {
                                    renderer.clearObjects()
                                    window.addLogMessage("Cleared all objects", "warning")
                                }
                            }
                        }
                    }

                    GroupBox {
                        title: "Camera Controls"
                        Layout.fillWidth: true

                        ColumnLayout {
                            anchors.fill: parent

                            RowLayout {
                                Layout.fillWidth: true
                                
                                Text {
                                    text: "Control Mode:"
                                    color: "black"
                                }
                                
                                ComboBox {
                                    id: controlModeCombo
                                    model: ["Object Rotation", "Camera Control"]
                                    currentIndex: 0
                                    Layout.fillWidth: true
                                }
                            }

                            Text {
                                text: controlModeCombo.currentIndex === 0 ? 
                                      "Object Rotation X: " + Math.round(rotationXSlider.value) :
                                      "Camera Position X: " + cameraXSlider.value.toFixed(2)
                                color: "black"
                            }
                            Slider {
                                id: rotationXSlider
                                Layout.fillWidth: true
                                from: -360
                                to: 360
                                value: renderer.rotationX
                                onValueChanged: renderer.rotationX = value
                                visible: controlModeCombo.currentIndex === 0
                            }
                            Slider {
                                id: cameraXSlider
                                Layout.fillWidth: true
                                from: -10
                                to: 10
                                value: renderer.cameraX
                                onValueChanged: renderer.cameraX = value
                                visible: controlModeCombo.currentIndex === 1
                            }

                            Text {
                                text: controlModeCombo.currentIndex === 0 ? 
                                      "Object Rotation Y: " + Math.round(rotationYSlider.value) :
                                      "Camera Position Y: " + cameraYSlider.value.toFixed(2)
                                color: "black"
                            }
                            Slider {
                                id: rotationYSlider
                                Layout.fillWidth: true
                                from: -360
                                to: 360
                                value: renderer.rotationY
                                onValueChanged: renderer.rotationY = value
                                visible: controlModeCombo.currentIndex === 0
                            }
                            Slider {
                                id: cameraYSlider
                                Layout.fillWidth: true
                                from: -10
                                to: 10
                                value: renderer.cameraY
                                onValueChanged: renderer.cameraY = value
                                visible: controlModeCombo.currentIndex === 1
                            }

                            Text {
                                text: controlModeCombo.currentIndex === 0 ? 
                                      "Object Rotation Z: " + Math.round(rotationZSlider.value) :
                                      "Camera Position Z: " + cameraZSlider.value.toFixed(2)
                                color: "black"
                            }
                            Slider {
                                id: rotationZSlider
                                Layout.fillWidth: true
                                from: -360
                                to: 360
                                value: renderer.rotationZ
                                onValueChanged: renderer.rotationZ = value
                                visible: controlModeCombo.currentIndex === 0
                            }
                            Slider {
                                id: cameraZSlider
                                Layout.fillWidth: true
                                from: 1
                                to: 20
                                value: renderer.cameraZ
                                onValueChanged: renderer.cameraZ = value
                                visible: controlModeCombo.currentIndex === 1
                            }



                            Text {
                                text: "Zoom: " + zoomSlider.value.toFixed(2)
                                color: "black"
                            }
                            Slider {
                                id: zoomSlider
                                Layout.fillWidth: true
                                from: 0.1
                                to: 5.0
                                value: renderer.zoom
                                onValueChanged: renderer.zoom = value
                            }
                        }
                    }

                    GroupBox {
                        title: "Add Custom Vertices"
                        Layout.fillWidth: true

                        ColumnLayout {
                            anchors.fill: parent

                            Button {
                                text: "Add Triangle"
                                Layout.fillWidth: true
                                onClicked: {
                                    // Example triangle vertices: [x,y,z,r,g,b] format
                                    var vertices = [
                                        0, 1, 0, 1, 0, 0,     // Top vertex (red)
                                        -1, -1, 0, 0, 1, 0,   // Bottom left (green)
                                        1, -1, 0, 0, 0, 1     // Bottom right (blue)
                                    ];
                                    var indices = [0, 1, 2];
                                    renderer.addVertices(vertices, indices, "Custom Triangle");
                                    window.addLogMessage("Added custom triangle", "success")
                                }
                            }

                            Button {
                                text: "Add Quad"
                                Layout.fillWidth: true
                                onClicked: {
                                    var vertices = [
                                        -0.5, 0.5, 0, 1, 1, 0,   // Top left (yellow)
                                        0.5, 0.5, 0, 1, 0, 1,    // Top right (magenta)
                                        0.5, -0.5, 0, 0, 1, 1,   // Bottom right (cyan)
                                        -0.5, -0.5, 0, 1, 0.5, 0 // Bottom left (orange)
                                    ];
                                    var indices = [0, 1, 2, 2, 3, 0];
                                    renderer.addVertices(vertices, indices, "Custom Quad");
                                    window.addLogMessage("Added custom quad", "success")
                                }
                            }
                        }
                    }

                    GroupBox {
                        title: "Object List"
                        Layout.fillWidth: true

                        ColumnLayout {
                            anchors.fill: parent

                            ListView {
                                Layout.fillWidth: true
                                Layout.preferredHeight: 150
                                model: renderer.getObjectNames()
                                
                                delegate: Rectangle {
                                    width: ListView.view.width
                                    height: 30
                                    color: index % 2 ? "#3a3a3a" : "#2a2a2a"
                                    
                                    Text {
                                        anchors.left: parent.left
                                        anchors.leftMargin: 10
                                        anchors.verticalCenter: parent.verticalCenter
                                        text: modelData
                                        color: "black"
                                    }
                                }
                            }
                        }
                    }
                }
            }
        }

        // 3D Renderer and Log Area
        ColumnLayout {
            Layout.fillWidth: true
            Layout.fillHeight: true
            spacing: 5

            // 3D Renderer
            Rectangle {
                Layout.fillWidth: true
                Layout.fillHeight: true
                Layout.minimumHeight: 400
                color: "#DBDBDB"
                border.color: "#555"

                OpenGLRenderer {
                    id: renderer
                    anchors.fill: parent
                    anchors.margins: 5

                    Component.onCompleted: {
                        // Add some default objects
                        addCube(0, 0, 0, 1, Qt.rgba(1, 0, 0, 1));
                        addSphere(2, 0, 0, 0.5, 20, Qt.rgba(0, 1, 0, 1));
                        addCube(-2, 0, 0, 0.8, Qt.rgba(0, 0, 1, 1));
                        
                        // Log initial objects
                        window.addLogMessage("Application started", "info")
                        window.addLogMessage("Added default cube (red) at (0,0,0)", "success")
                        window.addLogMessage("Added default sphere (green) at (2,0,0)", "success")
                        window.addLogMessage("Added default cube (blue) at (-2,0,0)", "success")
                    }

                MouseArea {
                    anchors.fill: parent
                    property real lastX: 0
                    property real lastY: 0
                    property bool rightPressed: false
                    
                    acceptedButtons: Qt.LeftButton | Qt.RightButton

                    onPressed: {
                        lastX = mouse.x
                        lastY = mouse.y
                        
                        if (mouse.button === Qt.RightButton) {
                            rightPressed = true
                        }
                    }
                    
                    onReleased: {
                        if (mouse.button === Qt.RightButton) {
                            rightPressed = false
                        }
                    }

                    onPositionChanged: {
                        if (pressed) {
                            var deltaX = mouse.x - lastX
                            var deltaY = mouse.y - lastY
                            
                            if (controlModeCombo.currentIndex === 0) {
                                // Object rotation mode (existing behavior)
                                renderer.rotationY += deltaX * 0.5
                                renderer.rotationX += deltaY * 0.5
                            } else {
                                // Camera control mode - only position control
                                if (rightPressed) {
                                    // Right click + drag: Camera Z position (forward/backward)
                                    renderer.cameraZ += deltaY * 0.05
                                } else {
                                    // Left click + drag: Camera X/Y position (panning)
                                    renderer.cameraX += deltaX * 0.01
                                    renderer.cameraY -= deltaY * 0.01
                                }
                            }
                            
                            lastX = mouse.x
                            lastY = mouse.y
                        }
                    }

                    onWheel: {
                        var delta = wheel.angleDelta.y / 120
                        if (controlModeCombo.currentIndex === 0) {
                            // Object mode: zoom
                            renderer.zoom += delta * 0.1
                        } else {
                            // Camera mode: move forward/backward
                            renderer.cameraZ -= delta * 0.5
                        }
                    }
                }
            }

                Column {
                    anchors.top: parent.top
                    anchors.left: parent.left
                    anchors.margins: 10
                    spacing: 2
                    
                    Text {
                        text: controlModeCombo.currentIndex === 0 ? 
                              "Object Mode - Left Drag: Rotate | Wheel: Zoom" :
                              "Camera Mode - Left Drag: Pan X/Y | Right Drag: Move Z"
                        color: "#888"
                        font.pixelSize: 12
                    }
                    
                    Text {
                        text: controlModeCombo.currentIndex === 1 ? 
                              "Wheel: Move Forward/Back" : ""
                        color: "#888"
                        font.pixelSize: 12
                        visible: controlModeCombo.currentIndex === 1
                    }
                }
            }

            // Log Area
            Rectangle {
                Layout.fillWidth: true
                Layout.preferredHeight: 150
                Layout.minimumHeight: 100
                color: "#2b2b2b"
                border.color: "#555"

                ColumnLayout {
                    anchors.fill: parent
                    anchors.margins: 5
                    spacing: 5

                    RowLayout {
                        Layout.fillWidth: true
                        
                        Text {
                            text: "Event Log"
                            color: "white"
                            font.bold: true
                            font.pixelSize: 14
                        }
                        
                        Item {
                            Layout.fillWidth: true
                        }
                        
                        Button {
                            text: "Clear Log"
                            implicitHeight: 25
                            onClicked: {
                                logMessages = []
                                logListModel.clear()
                                window.addLogMessage("Log cleared", "info")
                            }
                        }
                    }

                    ScrollView {
                        Layout.fillWidth: true
                        Layout.fillHeight: true
                        
                        ListView {
                            id: logListView
                            model: logListModel
                            
                            delegate: Rectangle {
                                width: logListView.width
                                height: 20
                                color: index % 2 ? "#3a3a3a" : "#2a2a2a"
                                
                                Row {
                                    anchors.left: parent.left
                                    anchors.leftMargin: 5
                                    anchors.verticalCenter: parent.verticalCenter
                                    spacing: 5
                                    
                                    Rectangle {
                                        width: 8
                                        height: 8
                                        radius: 4
                                        anchors.verticalCenter: parent.verticalCenter
                                        color: {
                                            switch(model.type) {
                                                case "success": return "#4CAF50"
                                                case "error": return "#F44336"
                                                case "warning": return "#FF9800"
                                                default: return "#2196F3"
                                            }
                                        }
                                    }
                                    
                                    Text {
                                        text: model.text
                                        color: "white"
                                        font.pixelSize: 11
                                        anchors.verticalCenter: parent.verticalCenter
                                    }
                                }
                            }
                        }
                    }
                }
            }
        }
    }

    FileDialog {
        id: fileDialog
        title: "Select OBJ File"
        nameFilters: ["OBJ files (*.obj)", "All files (*)"]
        onAccepted: {
            if (renderer.loadObjFile(selectedFile)) {
                window.addLogMessage("Successfully loaded OBJ file: " + selectedFile, "success")
                console.log("Successfully loaded:", selectedFile)
            } else {
                window.addLogMessage("Failed to load OBJ file: " + selectedFile, "error")
                console.log("Failed to load:", selectedFile)
            }
        }
        onRejected: {
            window.addLogMessage("File dialog cancelled", "info")
        }
    }
}
