#pragma once
#include <QObject>
#include <QSettings>
#include <QVariantList>
class ProductivityManager final : public QObject {
    Q_OBJECT
    Q_PROPERTY(QString notes READ notes WRITE setNotes NOTIFY notesChanged)
    Q_PROPERTY(QVariantList tasks READ tasks NOTIFY tasksChanged)
    Q_PROPERTY(QString workspace READ workspace NOTIFY workspaceChanged)
    Q_PROPERTY(bool minimalMode READ minimalMode NOTIFY minimalModeChanged)
    Q_PROPERTY(bool quietMode READ quietMode NOTIFY quietModeChanged)
public:
    explicit ProductivityManager(QObject *parent = nullptr);
    QString notes() const;
    void setNotes(const QString &value);
    QVariantList tasks() const;
    QString workspace() const;
    bool minimalMode() const;
    bool quietMode() const;
    Q_INVOKABLE void addTask(const QString &title);
    Q_INVOKABLE void setTaskDone(int index, bool done);
    Q_INVOKABLE void removeTask(int index);
    Q_INVOKABLE void setWorkspace(const QString &name);
    Q_INVOKABLE void toggleMinimalMode();
    Q_INVOKABLE void toggleQuietMode();
signals:
    void notesChanged();
    void tasksChanged();
    void workspaceChanged();
    void minimalModeChanged();
    void quietModeChanged();
private:
    QSettings m_settings;
};
