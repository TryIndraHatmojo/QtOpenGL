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

    RowLayout {
        anchors.fill: parent
        spacing: 10

        // Control Panel
        Rectangle {
            Layout.preferredWidth: 300
            Layout.fillHeight: true
            color: "#2b2b2b"
            border.color: "#555"

            ScrollView {
                anchors.fill: parent
                anchors.margins: 10

                ColumnLayout {
                    width: parent.width - 20
                    spacing: 15

                    Text {
                        text: "3D Object Controls"
                        color: "white"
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
                                    renderer.addCube(
                                        Math.random() * 4 - 2,
                                        Math.random() * 4 - 2,
                                        Math.random() * 4 - 2,
                                        0.5,
                                        Qt.rgba(Math.random(), Math.random(), Math.random(), 1)
                                    )
                                }
                            }

                            Button {
                                text: "Add Sphere"
                                Layout.fillWidth: true
                                onClicked: {
                                    renderer.addSphere(
                                        Math.random() * 4 - 2,
                                        Math.random() * 4 - 2,
                                        Math.random() * 4 - 2,
                                        0.3,
                                        20,
                                        Qt.rgba(Math.random(), Math.random(), Math.random(), 1)
                                    )
                                }
                            }

                            Button {
                                text: "Load OBJ File"
                                Layout.fillWidth: true
                                onClicked: fileDialog.open()
                            }

                            Button {
                                text: "Clear All"
                                Layout.fillWidth: true
                                onClicked: renderer.clearObjects()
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
                                    color: "white"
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
                                color: "white"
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
                                color: "white"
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
                                color: "white"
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
                                text: controlModeCombo.currentIndex === 1 ? 
                                      "Camera Rotation X: " + Math.round(cameraRotXSlider.value) : ""
                                color: "white"
                                visible: controlModeCombo.currentIndex === 1
                            }
                            Slider {
                                id: cameraRotXSlider
                                Layout.fillWidth: true
                                from: -90
                                to: 90
                                value: renderer.cameraRotationX
                                onValueChanged: renderer.cameraRotationX = value
                                visible: controlModeCombo.currentIndex === 1
                            }

                            Text {
                                text: controlModeCombo.currentIndex === 1 ? 
                                      "Camera Rotation Y: " + Math.round(cameraRotYSlider.value) : ""
                                color: "white"
                                visible: controlModeCombo.currentIndex === 1
                            }
                            Slider {
                                id: cameraRotYSlider
                                Layout.fillWidth: true
                                from: -180
                                to: 180
                                value: renderer.cameraRotationY
                                onValueChanged: renderer.cameraRotationY = value
                                visible: controlModeCombo.currentIndex === 1
                            }

                            Text {
                                text: "Zoom: " + zoomSlider.value.toFixed(2)
                                color: "white"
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
                                        color: "white"
                                    }
                                }
                            }
                        }
                    }
                }
            }
        }

        // 3D Renderer
        Rectangle {
            Layout.fillWidth: true
            Layout.fillHeight: true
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
                }

                MouseArea {
                    anchors.fill: parent
                    property real lastX: 0
                    property real lastY: 0
                    property bool rightPressed: false
                    property bool middlePressed: false
                    
                    acceptedButtons: Qt.LeftButton | Qt.RightButton | Qt.MiddleButton

                    onPressed: {
                        lastX = mouse.x
                        lastY = mouse.y
                        
                        if (mouse.button === Qt.RightButton) {
                            rightPressed = true
                        } else if (mouse.button === Qt.MiddleButton) {
                            middlePressed = true
                        }
                    }
                    
                    onReleased: {
                        if (mouse.button === Qt.RightButton) {
                            rightPressed = false
                        } else if (mouse.button === Qt.MiddleButton) {
                            middlePressed = false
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
                                // Camera control mode
                                if (rightPressed) {
                                    // Right click + drag: Camera position (panning)
                                    renderer.cameraX += deltaX * 0.01
                                    renderer.cameraY -= deltaY * 0.01
                                } else if (middlePressed) {
                                    // Middle click + drag: Camera Z position (forward/backward)
                                    renderer.cameraZ += deltaY * 0.05
                                } else {
                                    // Left click + drag: Camera rotation (look around)
                                    renderer.cameraRotationY += deltaX * 0.5
                                    renderer.cameraRotationX += deltaY * 0.5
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
                          "Camera Mode - Left Drag: Look Around"
                    color: "#888"
                    font.pixelSize: 12
                }
                
                Text {
                    text: controlModeCombo.currentIndex === 1 ? 
                          "Right Drag: Pan | Middle Drag: Forward/Back | Wheel: Move" : ""
                    color: "#888"
                    font.pixelSize: 12
                    visible: controlModeCombo.currentIndex === 1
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
                console.log("Successfully loaded:", selectedFile)
            } else {
                console.log("Failed to load:", selectedFile)
            }
        }
    }
}
