#include "openglrenderer.h"
#include <QQuickWindow>
#include <QSGSimpleRectNode>
#include <QSGGeometryNode>
#include <QSGGeometry>
#include <QSGFlatColorMaterial>
#include <QFile>
#include <QFileInfo>
#include <QTextStream>
#include <QDebug>
#include <QtMath>
#include <QSGSimpleTextureNode>
#include <QUrl>

// Simplified rendering using basic rectangles for now
class Simple3DNode : public QSGGeometryNode
{
public:
    Simple3DNode() : m_geometry(QSGGeometry::defaultAttributes_Point2D(), 0)
    {
        setGeometry(&m_geometry);
        setFlag(QSGNode::OwnsGeometry, false);
        
        m_material = new QSGFlatColorMaterial;
        setMaterial(m_material);
        setFlag(QSGNode::OwnsMaterial);
    }

    void updateGeometry(const QVector<Vertex> &vertices)
    {
        if (vertices.isEmpty()) return;
        
        // Convert 3D vertices to 2D projection for simple rendering
        m_geometry.allocate(vertices.size());
        
        QSGGeometry::Point2D *geometryVertices = m_geometry.vertexDataAsPoint2D();
        for (int i = 0; i < vertices.size(); ++i) {
            // Simple orthographic projection
            float x = vertices[i].position.x() * 50 + 200;  // Scale and offset
            float y = vertices[i].position.y() * 50 + 200;
            geometryVertices[i].set(x, y);
        }
        
        m_geometry.setDrawingMode(QSGGeometry::DrawTriangles);
        markDirty(QSGNode::DirtyGeometry);
    }

    void setColor(const QColor &color)
    {
        m_material->setColor(color);
        markDirty(QSGNode::DirtyMaterial);
    }

private:
    QSGGeometry m_geometry;
    QSGFlatColorMaterial *m_material;
};

OpenGLRenderer::OpenGLRenderer(QQuickItem *parent)
    : QQuickItem(parent)
    , m_program(nullptr)
    , m_rotationX(0.0f)
    , m_rotationY(0.0f)
    , m_rotationZ(0.0f)
    , m_zoom(1.0f)
    , m_cameraX(0.0f)
    , m_cameraY(0.0f)
    , m_cameraZ(5.0f)
    , m_cameraRotationX(0.0f)
    , m_cameraRotationY(0.0f)
    , m_initialized(false)
{
    setFlag(ItemHasContents, true);
    connect(this, &QQuickItem::windowChanged, this, &OpenGLRenderer::handleWindowChanged);
}

OpenGLRenderer::~OpenGLRenderer()
{
    delete m_program;
}

void OpenGLRenderer::setRotationX(float rotation)
{
    if (qFuzzyCompare(m_rotationX, rotation))
        return;
    
    m_rotationX = rotation;
    update();
    emit rotationXChanged();
}

void OpenGLRenderer::setRotationY(float rotation)
{
    if (qFuzzyCompare(m_rotationY, rotation))
        return;
    
    m_rotationY = rotation;
    update();
    emit rotationYChanged();
}

void OpenGLRenderer::setRotationZ(float rotation)
{
    if (qFuzzyCompare(m_rotationZ, rotation))
        return;
    
    m_rotationZ = rotation;
    update();
    emit rotationZChanged();
}

void OpenGLRenderer::setZoom(float zoom)
{
    if (qFuzzyCompare(m_zoom, zoom))
        return;
    
    m_zoom = qMax(0.1f, zoom);
    update();
    emit zoomChanged();
}

void OpenGLRenderer::setCameraX(float x)
{
    if (qFuzzyCompare(m_cameraX, x))
        return;
    
    m_cameraX = x;
    update();
    emit cameraXChanged();
}

void OpenGLRenderer::setCameraY(float y)
{
    if (qFuzzyCompare(m_cameraY, y))
        return;
    
    m_cameraY = y;
    update();
    emit cameraYChanged();
}

void OpenGLRenderer::setCameraZ(float z)
{
    if (qFuzzyCompare(m_cameraZ, z))
        return;
    
    m_cameraZ = z;
    update();
    emit cameraZChanged();
}

void OpenGLRenderer::setCameraRotationX(float rotation)
{
    if (qFuzzyCompare(m_cameraRotationX, rotation))
        return;
    
    m_cameraRotationX = rotation;
    update();
    emit cameraRotationXChanged();
}

void OpenGLRenderer::setCameraRotationY(float rotation)
{
    if (qFuzzyCompare(m_cameraRotationY, rotation))
        return;
    
    m_cameraRotationY = rotation;
    update();
    emit cameraRotationYChanged();
}

void OpenGLRenderer::addCube(float x, float y, float z, float size, const QColor &color)
{
    Object3D object;
    object.name = QString("Cube_%1").arg(m_objects.size());
    generateCubeVertices(x, y, z, size, color, object);
    m_objects.append(object);
    update();
}

void OpenGLRenderer::addSphere(float x, float y, float z, float radius, int segments, const QColor &color)
{
    Object3D object;
    object.name = QString("Sphere_%1").arg(m_objects.size());
    generateSphereVertices(x, y, z, radius, segments, color, object);
    m_objects.append(object);
    update();
}

void OpenGLRenderer::addVertices(const QVariantList &vertices, const QVariantList &indices, const QString &name)
{
    Object3D object;
    object.name = name.isEmpty() ? QString("Custom_%1").arg(m_objects.size()) : name;
    
    // Parse vertices (expect format: [x, y, z, r, g, b, x, y, z, r, g, b, ...])
    for (int i = 0; i < vertices.size(); i += 6) {
        if (i + 5 < vertices.size()) {
            Vertex vertex;
            vertex.position = QVector3D(vertices[i].toFloat(), 
                                      vertices[i+1].toFloat(), 
                                      vertices[i+2].toFloat());
            vertex.color = QVector3D(vertices[i+3].toFloat(), 
                                   vertices[i+4].toFloat(), 
                                   vertices[i+5].toFloat());
            object.vertices.append(vertex);
        }
    }
    
    // Parse indices
    for (const QVariant &index : indices) {
        object.indices.append(index.toUInt());
    }
    
    m_objects.append(object);
    update();
}

void OpenGLRenderer::clearObjects()
{
    m_objects.clear();
    update();
}

bool OpenGLRenderer::loadObjFile(const QString &filePath)
{
    // Convert URL to local file path if necessary
    QString localPath = filePath;
    if (filePath.startsWith("file://")) {
        QUrl url(filePath);
        localPath = url.toLocalFile();
    }
    
    Object3D object;
    if (parseObjFile(localPath, object)) {
        QFileInfo fileInfo(localPath);
        object.name = fileInfo.baseName();
        m_objects.append(object);
        update();
        return true;
    }
    return false;
}

QStringList OpenGLRenderer::getObjectNames() const
{
    QStringList names;
    for (const Object3D &object : m_objects) {
        names.append(object.name);
    }
    return names;
}

void OpenGLRenderer::setObjectPosition(const QString &name, float x, float y, float z)
{
    for (Object3D &object : m_objects) {
        if (object.name == name) {
            object.modelMatrix.setToIdentity();
            object.modelMatrix.translate(x, y, z);
            update();
            break;
        }
    }
}

void OpenGLRenderer::setObjectRotation(const QString &name, float x, float y, float z)
{
    for (Object3D &object : m_objects) {
        if (object.name == name) {
            QMatrix4x4 rotation;
            rotation.rotate(x, 1, 0, 0);
            rotation.rotate(y, 0, 1, 0);
            rotation.rotate(z, 0, 0, 1);
            object.modelMatrix = rotation * object.modelMatrix;
            update();
            break;
        }
    }
}

QSGNode* OpenGLRenderer::updatePaintNode(QSGNode* oldNode, UpdatePaintNodeData*)
{
    QSGNode *rootNode = oldNode;
    if (!rootNode) {
        rootNode = new QSGNode();
    }
    
    // Clear old children
    rootNode->removeAllChildNodes();
    
    // Create geometry nodes for each object
    for (int i = 0; i < m_objects.size(); ++i) {
        const Object3D &object = m_objects[i];
        if (!object.vertices.isEmpty()) {
            
            // Create geometry node for proper 3D rendering
            QSGGeometryNode *geometryNode = new QSGGeometryNode();
            
            // Create geometry based on indices
            int triangleCount = object.indices.size() / 3;
            if (triangleCount == 0 && object.vertices.size() >= 3) {
                // If no indices, assume it's a simple triangle
                triangleCount = object.vertices.size() / 3;
            }
            
            if (triangleCount > 0) {
                QSGGeometry *geometry = new QSGGeometry(QSGGeometry::defaultAttributes_Point2D(), triangleCount * 3);
                geometry->setDrawingMode(QSGGeometry::DrawTriangles);
                
                QSGGeometry::Point2D *vertices = geometry->vertexDataAsPoint2D();
                
                // Process triangles
                for (int t = 0; t < triangleCount; ++t) {
                    for (int v = 0; v < 3; ++v) {
                        int vertexIndex;
                        
                        if (!object.indices.isEmpty()) {
                            int indexPos = t * 3 + v;
                            if (indexPos < object.indices.size()) {
                                vertexIndex = object.indices[indexPos];
                            } else {
                                vertexIndex = 0;
                            }
                        } else {
                            vertexIndex = t * 3 + v;
                        }
                        
                        if (vertexIndex < object.vertices.size()) {
                            QVector3D pos = object.vertices[vertexIndex].position;
                            
                            // Apply camera transformations
                            pos -= QVector3D(m_cameraX, m_cameraY, m_cameraZ);
                            
                            // Apply camera rotations
                            float cosCamY = cos(qDegreesToRadians(m_cameraRotationY));
                            float sinCamY = sin(qDegreesToRadians(m_cameraRotationY));
                            float cosCamX = cos(qDegreesToRadians(m_cameraRotationX));
                            float sinCamX = sin(qDegreesToRadians(m_cameraRotationX));
                            
                            // Rotate around Y axis
                            float tempX = pos.x() * cosCamY + pos.z() * sinCamY;
                            float tempZ = -pos.x() * sinCamY + pos.z() * cosCamY;
                            pos.setX(tempX);
                            pos.setZ(tempZ);
                            
                            // Rotate around X axis
                            float tempY = pos.y() * cosCamX - pos.z() * sinCamX;
                            tempZ = pos.y() * sinCamX + pos.z() * cosCamX;
                            pos.setY(tempY);
                            pos.setZ(tempZ);
                            
                            // Apply object rotations
                            float cosY = cos(qDegreesToRadians(m_rotationY));
                            float sinY = sin(qDegreesToRadians(m_rotationY));
                            float cosX = cos(qDegreesToRadians(m_rotationX));
                            float sinX = sin(qDegreesToRadians(m_rotationX));
                            
                            float x = pos.x() * cosY - pos.z() * sinY;
                            float z = pos.x() * sinY + pos.z() * cosY;
                            float y = pos.y() * cosX - z * sinX;
                            
                            // Apply perspective division (simple)
                            float perspective = 1.0f / (1.0f + z * 0.001f);
                            
                            // Scale and translate to screen coordinates
                            float screenX = x * 50 * m_zoom * perspective + width() / 2;
                            float screenY = y * 50 * m_zoom * perspective + height() / 2;
                            
                            vertices[t * 3 + v].set(screenX, screenY);
                        }
                    }
                }
                
                geometryNode->setGeometry(geometry);
                geometryNode->setFlag(QSGNode::OwnsGeometry);
                
                // Create material
                QSGFlatColorMaterial *material = new QSGFlatColorMaterial();
                QColor color = QColor::fromRgbF(object.vertices.first().color.x(),
                                              object.vertices.first().color.y(),
                                              object.vertices.first().color.z());
                material->setColor(color);
                geometryNode->setMaterial(material);
                geometryNode->setFlag(QSGNode::OwnsMaterial);
                
                rootNode->appendChildNode(geometryNode);
            } else {
                // Fallback: create a simple rectangle if no proper geometry
                QSGSimpleRectNode *rectNode = new QSGSimpleRectNode();
                
                QVector3D pos = object.vertices.first().position;
                
                // Apply transformations
                pos -= QVector3D(m_cameraX, m_cameraY, m_cameraZ);
                
                float cosY = cos(qDegreesToRadians(m_rotationY));
                float sinY = sin(qDegreesToRadians(m_rotationY));
                float cosX = cos(qDegreesToRadians(m_rotationX));
                float sinX = sin(qDegreesToRadians(m_rotationX));
                
                float x = pos.x() * cosY - pos.z() * sinY;
                float z = pos.x() * sinY + pos.z() * cosY;
                float y = pos.y() * cosX - z * sinX;
                
                float screenX = x * 50 * m_zoom + width() / 2;
                float screenY = y * 50 * m_zoom + height() / 2;
                
                QRectF rect(screenX - 10, screenY - 10, 20, 20);
                rectNode->setRect(rect);
                
                QColor color = QColor::fromRgbF(object.vertices.first().color.x(),
                                              object.vertices.first().color.y(),
                                              object.vertices.first().color.z());
                rectNode->setColor(color);
                
                rootNode->appendChildNode(rectNode);
            }
        }
    }
    
    return rootNode;
}

void OpenGLRenderer::handleWindowChanged(QQuickWindow *win)
{
    if (win) {
        connect(win, &QQuickWindow::beforeSynchronizing, this, &OpenGLRenderer::update, Qt::DirectConnection);
        connect(win, &QQuickWindow::sceneGraphInvalidated, this, [this]() {
            m_initialized = false;
        }, Qt::DirectConnection);
        win->setColor(QColor(30, 30, 30));
    }
}

void OpenGLRenderer::generateCubeVertices(float x, float y, float z, float size, const QColor &color, Object3D &object)
{
    float half = size / 2.0f;
    QVector3D colorVec(color.redF(), color.greenF(), color.blueF());
    
    // Cube vertices
    QVector<QVector3D> positions = {
        // Front face
        QVector3D(x - half, y - half, z + half),
        QVector3D(x + half, y - half, z + half),
        QVector3D(x + half, y + half, z + half),
        QVector3D(x - half, y + half, z + half),
        
        // Back face
        QVector3D(x - half, y - half, z - half),
        QVector3D(x + half, y - half, z - half),
        QVector3D(x + half, y + half, z - half),
        QVector3D(x - half, y + half, z - half)
    };
    
    for (const QVector3D &pos : positions) {
        Vertex vertex;
        vertex.position = pos;
        vertex.color = colorVec;
        object.vertices.append(vertex);
    }
    
    // Cube indices
    QVector<unsigned int> indices = {
        // Front face
        0, 1, 2, 2, 3, 0,
        // Back face
        4, 5, 6, 6, 7, 4,
        // Left face
        7, 3, 0, 0, 4, 7,
        // Right face
        1, 5, 6, 6, 2, 1,
        // Top face
        3, 2, 6, 6, 7, 3,
        // Bottom face
        0, 1, 5, 5, 4, 0
    };
    
    object.indices = indices;
}

void OpenGLRenderer::generateSphereVertices(float x, float y, float z, float radius, int segments, const QColor &color, Object3D &object)
{
    QVector3D colorVec(color.redF(), color.greenF(), color.blueF());
    
    // Generate sphere vertices
    for (int i = 0; i <= segments; ++i) {
        float phi = M_PI * i / segments;
        for (int j = 0; j <= segments; ++j) {
            float theta = 2 * M_PI * j / segments;
            
            float px = x + radius * sin(phi) * cos(theta);
            float py = y + radius * cos(phi);
            float pz = z + radius * sin(phi) * sin(theta);
            
            Vertex vertex;
            vertex.position = QVector3D(px, py, pz);
            vertex.color = colorVec;
            object.vertices.append(vertex);
        }
    }
    
    // Generate sphere indices
    for (int i = 0; i < segments; ++i) {
        for (int j = 0; j < segments; ++j) {
            int first = i * (segments + 1) + j;
            int second = first + segments + 1;
            
            object.indices.append(first);
            object.indices.append(second);
            object.indices.append(first + 1);
            
            object.indices.append(second);
            object.indices.append(second + 1);
            object.indices.append(first + 1);
        }
    }
}

bool OpenGLRenderer::parseObjFile(const QString &filePath, Object3D &object)
{
    qDebug() << "Attempting to open OBJ file:" << filePath;
    
    QFile file(filePath);
    if (!file.open(QIODevice::ReadOnly | QIODevice::Text)) {
        qWarning() << "Cannot open OBJ file:" << filePath;
        qWarning() << "File exists:" << QFileInfo(filePath).exists();
        qWarning() << "File readable:" << QFileInfo(filePath).isReadable();
        return false;
    }
    
    qDebug() << "Successfully opened OBJ file, file size:" << file.size() << "bytes";
    
    QTextStream in(&file);
    QVector<QVector3D> positions;
    QVector3D defaultColor(0.7f, 0.7f, 0.7f);
    
    int vertexCount = 0;
    int faceCount = 0;
    
    while (!in.atEnd()) {
        QString line = in.readLine().trimmed();
        QStringList parts = line.split(' ', Qt::SkipEmptyParts);
        
        if (parts.isEmpty()) continue;
        
        if (parts[0] == "v" && parts.size() >= 4) {
            // Vertex position
            float x = parts[1].toFloat();
            float y = parts[2].toFloat();
            float z = parts[3].toFloat();
            positions.append(QVector3D(x, y, z));
            vertexCount++;
        } else if (parts[0] == "f" && parts.size() >= 4) {
            // Face (assuming triangular faces)
            faceCount++;
            for (int i = 1; i <= 3; ++i) {
                QStringList vertexData = parts[i].split('/');
                int vertexIndex = vertexData[0].toInt() - 1; // OBJ indices are 1-based
                
                if (vertexIndex >= 0 && vertexIndex < positions.size()) {
                    object.indices.append(object.vertices.size());
                    
                    Vertex vertex;
                    vertex.position = positions[vertexIndex];
                    vertex.color = defaultColor;
                    object.vertices.append(vertex);
                }
            }
        }
    }
    
    qDebug() << "OBJ file parsing complete:";
    qDebug() << "- Vertices read from file:" << vertexCount;
    qDebug() << "- Faces read from file:" << faceCount;
    qDebug() << "- Final vertex count:" << object.vertices.size();
    qDebug() << "- Final index count:" << object.indices.size();
    
    bool success = !object.vertices.isEmpty();
    if (success) {
        qDebug() << "OBJ file loaded successfully!";
    } else {
        qWarning() << "OBJ file loading failed - no vertices found";
    }
    
    return success;
}
