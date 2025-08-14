# 3D OpenGL Renderer dengan Qt QML

## Deskripsi Project

Project ini adalah aplikasi 3D renderer yang dibangun menggunakan Qt 6 dan QML dengan integrasi OpenGL. Aplikasi ini memungkinkan pengguna untuk:

- Menambahkan objek 3D (cube, sphere, custom vertices)
- Mengimpor file 3D dalam format OBJ
- Mengontrol kamera (rotasi dan zoom)
- Manipulasi objek 3D secara real-time
- Interface yang user-friendly dengan kontrol panel

## Struktur Project

```
QtOpenGLPart4/
├── CMakeLists.txt          # Konfigurasi build CMake
├── main.cpp                # Entry point aplikasi
├── openglrenderer.h        # Header file untuk renderer OpenGL
├── openglrenderer.cpp      # Implementasi renderer OpenGL
├── Main.qml                # Interface utama QML
└── build/                  # Directory build output
```

## Komponen Utama

### 1. OpenGLRenderer Class (C++)

#### Header File (`openglrenderer.h`)

```cpp
class OpenGLRenderer : public QQuickItem
{
    Q_OBJECT
    Q_PROPERTY(float rotationX READ rotationX WRITE setRotationX NOTIFY rotationXChanged)
    Q_PROPERTY(float rotationY READ rotationY WRITE setRotationY NOTIFY rotationYChanged)
    Q_PROPERTY(float rotationZ READ rotationZ WRITE setRotationZ NOTIFY rotationZChanged)
    Q_PROPERTY(float zoom READ zoom WRITE setZoom NOTIFY zoomChanged)
```

**Fitur Utama:**

- **Property Binding**: Rotasi X, Y, Z dan zoom yang dapat di-bind dengan QML
- **Q_INVOKABLE Functions**: Fungsi yang dapat dipanggil dari QML
- **3D Object Management**: Manajemen objek 3D dengan struktur data yang efisien

#### Struktur Data

```cpp
struct Vertex {
    QVector3D position;  // Posisi vertex (x, y, z)
    QVector3D color;     // Warna vertex (r, g, b)
};

struct Object3D {
    QVector<Vertex> vertices;        // Array vertex
    QVector<unsigned int> indices;   // Array indices untuk faces
    QMatrix4x4 modelMatrix;         // Matrix transformasi
    QString name;                   // Nama objek
};
```

#### Fungsi Utama yang Dapat Dipanggil dari QML

```cpp
// Menambah objek primitif
Q_INVOKABLE void addCube(float x, float y, float z, float size, const QColor &color);
Q_INVOKABLE void addSphere(float x, float y, float z, float radius, int segments, const QColor &color);

// Menambah custom vertices
Q_INVOKABLE void addVertices(const QVariantList &vertices, const QVariantList &indices, const QString &name);

// Manajemen objek
Q_INVOKABLE void clearObjects();
Q_INVOKABLE QStringList getObjectNames() const;

// Import file 3D
Q_INVOKABLE bool loadObjFile(const QString &filePath);

// Transformasi objek
Q_INVOKABLE void setObjectPosition(const QString &name, float x, float y, float z);
Q_INVOKABLE void setObjectRotation(const QString &name, float x, float y, float z);
```

### 2. Interface QML (`Main.qml`)

#### Struktur Interface

```qml
ApplicationWindow {
    RowLayout {
        // Control Panel (300px width)
        Rectangle {
            // Kontrol untuk menambah objek
            // Kontrol kamera
            // Custom vertices
            // Daftar objek
        }

        // 3D Renderer Area (flexible width)
        Rectangle {
            OpenGLRenderer {
                // Area rendering 3D
                // Mouse interaction
            }
        }
    }
}
```

#### Kontrol Panel

1. **Add Objects Section**

   - Button untuk menambah Cube
   - Button untuk menambah Sphere
   - Button untuk load OBJ file
   - Button untuk clear semua objek

2. **Camera Controls**

   - Slider untuk Rotation X (-360° to 360°)
   - Slider untuk Rotation Y (-360° to 360°)
   - Slider untuk Rotation Z (-360° to 360°)
   - Slider untuk Zoom (0.1x to 5.0x)

3. **Custom Vertices**

   - Button untuk menambah Triangle
   - Button untuk menambah Quad
   - Support untuk custom geometry

4. **Object List**
   - ListView menampilkan semua objek yang ada
   - Nama objek yang dapat diidentifikasi

### 3. Mouse Interaction

```qml
MouseArea {
    anchors.fill: parent

    onPressed: {
        // Menyimpan posisi mouse awal
    }

    onPositionChanged: {
        if (pressed) {
            // Mengkonversi gerakan mouse ke rotasi kamera
            renderer.rotationY += deltaX * 0.5
            renderer.rotationX += deltaY * 0.5
        }
    }

    onWheel: {
        // Mouse wheel untuk zoom
        renderer.zoom += delta * 0.1
    }
}
```

## Cara Menggunakan Aplikasi

### 1. Menambah Objek 3D

#### Menambah Cube

```qml
renderer.addCube(x, y, z, size, color)
```

- `x, y, z`: Posisi cube di ruang 3D
- `size`: Ukuran cube
- `color`: Warna cube (Qt.rgba format)

#### Menambah Sphere

```qml
renderer.addSphere(x, y, z, radius, segments, color)
```

- `radius`: Radius sphere
- `segments`: Jumlah segmen (detail sphere)

#### Menambah Custom Vertices

```qml
var vertices = [
    x1, y1, z1, r1, g1, b1,  // Vertex 1: posisi + warna
    x2, y2, z2, r2, g2, b2,  // Vertex 2: posisi + warna
    x3, y3, z3, r3, g3, b3   // Vertex 3: posisi + warna
];
var indices = [0, 1, 2];  // Triangle
renderer.addVertices(vertices, indices, "Custom Triangle");
```

### 2. Mengimpor File OBJ

```qml
FileDialog {
    nameFilters: ["OBJ files (*.obj)", "All files (*)"]
    onAccepted: {
        renderer.loadObjFile(selectedFile)
    }
}
```

### 3. Kontrol Kamera

- **Object Rotation Mode**: Mouse drag untuk rotasi objek, mouse wheel untuk zoom
- **Camera Control Mode**: Mouse drag untuk memindahkan posisi kamera (panning), mouse wheel untuk maju/mundur
- **Slider**: Kontrol presisi untuk posisi dan zoom kamera

### 4. Log Event

- Setiap aksi (add, clear, load file, dsb) akan tercatat di panel log event di bawah area renderer
- Log event menampilkan status berhasil/gagal dan info lain secara real-time

## Implementasi Teknis

### 1. Qt Scene Graph Integration

```cpp
QSGNode* OpenGLRenderer::updatePaintNode(QSGNode* oldNode, UpdatePaintNodeData*)
{
    // Membuat atau mengupdate scene graph nodes
    // Mengkonversi 3D objects ke 2D representation
    // Menerapkan transformasi kamera
}
```

### 2. 3D ke 2D Projection

```cpp
// Simple orthographic projection
float cosY = cos(qDegreesToRadians(m_rotationY));
float sinY = sin(qDegreesToRadians(m_rotationY));
float cosX = cos(qDegreesToRadians(m_rotationX));
float sinX = sin(qDegreesToRadians(m_rotationX));

float x = pos.x() * cosY - pos.z() * sinY;
float z = pos.x() * sinY + pos.z() * cosY;
float y = pos.y() * cosX - z * sinX;

// Scale dan translate ke screen coordinates
float screenX = x * 50 * m_zoom + width() / 2;
float screenY = y * 50 * m_zoom + height() / 2;
```

### 3. Geometric Generation

#### Cube Generation

```cpp
void generateCubeVertices(float x, float y, float z, float size, const QColor &color, Object3D &object)
{
    // Membuat 8 vertices untuk cube
    // Membuat 36 indices untuk 12 triangles (6 faces)
}
```

#### Sphere Generation

```cpp
void generateSphereVertices(float x, float y, float z, float radius, int segments, const QColor &color, Object3D &object)
{
    // Menggunakan spherical coordinates
    // phi: latitude (0 to π)
    // theta: longitude (0 to 2π)
}
```

### 4. OBJ File Parser

```cpp
bool parseObjFile(const QString &filePath, Object3D &object)
{
    // Parse "v" lines untuk vertices
    // Parse "f" lines untuk faces
    // Konversi 1-based indices ke 0-based
}
```

## Build Dependencies

### CMakeLists.txt

```cmake
find_package(Qt6 REQUIRED COMPONENTS Quick OpenGL QuickControls2)
find_package(OpenGL REQUIRED)

target_link_libraries(appQtOpenGLPart4
    PRIVATE Qt6::Quick Qt6::OpenGL Qt6::QuickControls2 OpenGL::GL
)
```

### Required Qt Modules

- **Qt6::Quick**: QML engine dan QuickItem
- **Qt6::OpenGL**: OpenGL integration
- **Qt6::QuickControls2**: UI controls (Button, Slider, dll)
- **OpenGL::GL**: OpenGL libraries

## Cara Build dan Run

### 1. Prerequisites

- Qt 6.9.1 atau versi yang compatible
- CMake 3.16+
- MinGW atau compiler C++ yang supported
- OpenGL drivers

### 2. Build Steps

```powershell
cd QtOpenGLPart4
mkdir build; cd build
cmake ..
cmake --build .
```

### 3. Run Application

```bash
./appQtOpenGLPart4
```

## Fitur Lanjutan

### 1. Real-time Parameter Updates

- Semua parameter (rotasi, zoom) menggunakan Qt property binding
- Perubahan langsung tercermin di UI dan rendering

### 2. Dynamic Object Management

- Objek dapat ditambah/dihapus secara real-time
- Setiap objek memiliki nama unik untuk identifikasi

### 3. File Import Support

- Support untuk format OBJ standard
- Parsing otomatis vertices dan faces
- Error handling untuk file yang tidak valid

### 4. Interactive Controls

- Mouse interaction yang smooth
- Keyboard shortcuts (jika diperlukan)
- Touch support (untuk device yang mendukung)

## Extensibility

### 1. Menambah Format File Baru

```cpp
// Contoh untuk format STL
Q_INVOKABLE bool loadStlFile(const QString &filePath);
bool parseStlFile(const QString &filePath, Object3D &object);
```

### 2. Menambah Primitive Baru

```cpp
// Contoh untuk cylinder
Q_INVOKABLE void addCylinder(float x, float y, float z, float radius, float height, const QColor &color);
void generateCylinderVertices(...);
```

### 3. Advanced Rendering

```cpp
// Menambah lighting, textures, shaders
void setupLighting();
void applyTexture(const QString &texturePath);
void loadShader(const QString &vertexShader, const QString &fragmentShader);
```

## Troubleshooting

### Common Issues

1. **Build Errors**

   - Pastikan Qt 6 terinstall dengan benar
   - Check CMake configuration
   - Verify OpenGL drivers

2. **Runtime Errors**

   - Check Qt modules di PATH
   - Verify QML import paths
   - Debug dengan Qt Creator

3. **Rendering Issues**
   - Check OpenGL context
   - Verify vertex data format
   - Debug scene graph updates

### Performance Optimization

1. **Memory Management**

   - Proper cleanup di destructor
   - Efficient vertex buffer management
   - Smart pointer usage

2. **Rendering Performance**
   - Batch similar objects
   - Use frustum culling
   - Implement level-of-detail (LOD)

## Kesimpulan

Project ini mendemonstrasikan integrasi antara Qt QML dan OpenGL untuk aplikasi 3D interaktif dengan fitur:

- Penambahan objek cube, sphere, custom geometry
- Import file OBJ
- Kontrol kamera (panning, zoom, rotasi objek)
- Panel log event interaktif

Arsitektur modular memudahkan pengembangan fitur lanjutan seperti lighting, texturing, animasi, dan simulasi fisika. Kombinasi C++ untuk rendering dan QML untuk UI memberikan performa dan produktivitas optimal.
