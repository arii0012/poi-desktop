#include "ProductivityManager.h"
#include <QJsonArray>
#include <QJsonDocument>
#include <QJsonObject>
ProductivityManager::ProductivityManager(QObject *parent)
    : QObject(parent), m_settings(QStringLiteral("CodeWall"), QStringLiteral("CodeWall3D")) {}
QString ProductivityManager::notes() const {
    return m_settings.value(QStringLiteral("productivity/notes")).toString();
}
void ProductivityManager::setNotes(const QString &value) {
    if (value == notes()) return;
    m_settings.setValue(QStringLiteral("productivity/notes"), value.left(20000));
    emit notesChanged();
}
QVariantList ProductivityManager::tasks() const {
    const auto doc = QJsonDocument::fromJson(m_settings.value(QStringLiteral("productivity/tasks")).toByteArray());
    QVariantList result;
    for (const auto &item : doc.array()) {
        if (!item.isObject()) continue;
        const auto obj = item.toObject();
        result.append(QVariantMap{{QStringLiteral("title"), obj.value(QStringLiteral("title")).toString()},
                                  {QStringLiteral("done"), obj.value(QStringLiteral("done")).toBool()}});
    }
    return result;
}
QString ProductivityManager::workspace() const {
    return m_settings.value(QStringLiteral("productivity/workspace"), QStringLiteral("Работа")).toString();
}
bool ProductivityManager::minimalMode() const {
    return m_settings.value(QStringLiteral("productivity/minimalMode"), false).toBool();
}
bool ProductivityManager::quietMode() const {
    return m_settings.value(QStringLiteral("productivity/quietMode"), false).toBool();
}
void ProductivityManager::addTask(const QString &title) {
    const QString clean = title.simplified().left(160);
    if (clean.isEmpty()) return;
    QJsonArray array = QJsonDocument::fromJson(m_settings.value(QStringLiteral("productivity/tasks")).toByteArray()).array();
    if (array.size() >= 100) return;
    array.append(QJsonObject{{QStringLiteral("title"), clean}, {QStringLiteral("done"), false}});
    m_settings.setValue(QStringLiteral("productivity/tasks"), QJsonDocument(array).toJson(QJsonDocument::Compact));
    emit tasksChanged();
}
void ProductivityManager::setTaskDone(int index, bool done) {
    QJsonArray array = QJsonDocument::fromJson(m_settings.value(QStringLiteral("productivity/tasks")).toByteArray()).array();
    if (index < 0 || index >= array.size()) return;
    QJsonObject item = array.at(index).toObject();
    item.insert(QStringLiteral("done"), done);
    array.replace(index, item);
    m_settings.setValue(QStringLiteral("productivity/tasks"), QJsonDocument(array).toJson(QJsonDocument::Compact));
    emit tasksChanged();
}
void ProductivityManager::removeTask(int index) {
    QJsonArray array = QJsonDocument::fromJson(m_settings.value(QStringLiteral("productivity/tasks")).toByteArray()).array();
    if (index < 0 || index >= array.size()) return;
    array.removeAt(index);
    m_settings.setValue(QStringLiteral("productivity/tasks"), QJsonDocument(array).toJson(QJsonDocument::Compact));
    emit tasksChanged();
}
void ProductivityManager::setWorkspace(const QString &name) {
    static const QStringList allowed{QStringLiteral("Игры"), QStringLiteral("Учёба"), QStringLiteral("Работа"), QStringLiteral("Отдых")};
    if (!allowed.contains(name) || name == workspace()) return;
    m_settings.setValue(QStringLiteral("productivity/workspace"), name);
    emit workspaceChanged();
}
void ProductivityManager::toggleMinimalMode() {
    m_settings.setValue(QStringLiteral("productivity/minimalMode"), !minimalMode());
    emit minimalModeChanged();
}
void ProductivityManager::toggleQuietMode() {
    m_settings.setValue(QStringLiteral("productivity/quietMode"), !quietMode());
    emit quietModeChanged();
}
