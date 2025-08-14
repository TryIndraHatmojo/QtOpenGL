#ifndef OPENGLRENDERER_H
#define OPENGLRENDERER_H

#include <QQuickItem>
#include <QOpenGLFunctions>
#include <QOpenGLShaderProgram>
#include <QOpenGLBuffer>
#include <QOpenGLVertexArrayObject>
#include <QMatrix4x4>
#include <QVector3D>
#include <QQuickWindow>
#include <QSGNode>

struct Vertex {
    QVector3D position;
    QVector3D color;
};

struct Object3D {
    QVector<Vertex> vertices;
    QVector<unsigned int> indices;
    QMatrix4x4 modelMatrix;
    QString name;
};

class OpenGLRenderer : public QQuickItem
{
    Q_OBJECT
    Q_PROPERTY(float rotationX READ rotationX WRITE setRotationX NOTIFY rotationXChanged)
    Q_PROPERTY(float rotationY READ rotationY WRITE setRotationY NOTIFY rotationYChanged)
    Q_PROPERTY(float rotationZ READ rotationZ WRITE setRotationZ NOTIFY rotationZChanged)
    Q_PROPERTY(float zoom READ zoom WRITE setZoom NOTIFY zoomChanged)
    Q_PROPERTY(float cameraX READ cameraX WRITE setCameraX NOTIFY cameraXChanged)
    Q_PROPERTY(float cameraY READ cameraY WRITE setCameraY NOTIFY cameraYChanged)
    Q_PROPERTY(float cameraZ READ cameraZ WRITE setCameraZ NOTIFY cameraZChanged)
    Q_PROPERTY(float cameraRotationX READ cameraRotationX WRITE setCameraRotationX NOTIFY cameraRotationXChanged)
    Q_PROPERTY(float cameraRotationY READ cameraRotationY WRITE setCameraRotationY NOTIFY cameraRotationYChanged)

public:
    explicit OpenGLRenderer(QQuickItem *parent = nullptr);
    ~OpenGLRenderer();

    float rotationX() const { return m_rotationX; }
    void setRotationX(float rotation);

    float rotationY() const { return m_rotationY; }
    void setRotationY(float rotation);

    float rotationZ() const { return m_rotationZ; }
    void setRotationZ(float rotation);

    float zoom() const { return m_zoom; }
    void setZoom(float zoom);

    float cameraX() const { return m_cameraX; }
    void setCameraX(float x);

    float cameraY() const { return m_cameraY; }
    void setCameraY(float y);

    float cameraZ() const { return m_cameraZ; }
    void setCameraZ(float z);

    float cameraRotationX() const { return m_cameraRotationX; }
    void setCameraRotationX(float rotation);

    float cameraRotationY() const { return m_cameraRotationY; }
    void setCameraRotationY(float rotation);

    // Functions to be called from QML
    Q_INVOKABLE void addCube(float x, float y, float z, float size, const QColor &color);
    Q_INVOKABLE void addSphere(float x, float y, float z, float radius, int segments, const QColor &color);
    Q_INVOKABLE void addVertices(const QVariantList &vertices, const QVariantList &indices, const QString &name);
    Q_INVOKABLE void clearObjects();
    Q_INVOKABLE bool loadObjFile(const QString &filePath);
    Q_INVOKABLE QStringList getObjectNames() const;
    Q_INVOKABLE void setObjectPosition(const QString &name, float x, float y, float z);
    Q_INVOKABLE void setObjectRotation(const QString &name, float x, float y, float z);

signals:
    void rotationXChanged();
    void rotationYChanged();
    void rotationZChanged();
    void zoomChanged();
    void cameraXChanged();
    void cameraYChanged();
    void cameraZChanged();
    void cameraRotationXChanged();
    void cameraRotationYChanged();

protected:
    QSGNode* updatePaintNode(QSGNode* oldNode, UpdatePaintNodeData* updatePaintNodeData) override;

private slots:
    void handleWindowChanged(QQuickWindow *win);

private:
    void initializeGL();
    void paintGL();
    void resizeGL(int w, int h);
    void createShaderProgram();
    void generateCubeVertices(float x, float y, float z, float size, const QColor &color, Object3D &object);
    void generateSphereVertices(float x, float y, float z, float radius, int segments, const QColor &color, Object3D &object);
    bool parseObjFile(const QString &filePath, Object3D &object);

    QOpenGLShaderProgram *m_program;
    QOpenGLBuffer m_vertexBuffer;
    QOpenGLBuffer m_indexBuffer;
    QOpenGLVertexArrayObject m_vao;

    QMatrix4x4 m_projectionMatrix;
    QMatrix4x4 m_viewMatrix;

    QVector<Object3D> m_objects;

    float m_rotationX;
    float m_rotationY;
    float m_rotationZ;
    float m_zoom;

    float m_cameraX;
    float m_cameraY;
    float m_cameraZ;
    float m_cameraRotationX;
    float m_cameraRotationY;

    bool m_initialized;
};

#endif // OPENGLRENDERER_H
