#pragma once
#include <QObject>
#include <QPointer>
class QQuickWindow;
class WindowController final : public QObject {
    Q_OBJECT
    Q_PROPERTY(bool maximized READ maximized NOTIFY maximizedChanged)
public:
    explicit WindowController(QObject *parent = nullptr);
    void setWindow(QQuickWindow *window);
    bool maximized() const;
    Q_INVOKABLE void minimize();
    Q_INVOKABLE void toggleMaximize();
    Q_INVOKABLE void close();
    Q_INVOKABLE void startSystemMove();
signals:
    void maximizedChanged();
private:
    QPointer<QQuickWindow> m_window;
};
