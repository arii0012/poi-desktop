#pragma once

#include <QObject>
#include <QString>
#include <QByteArray>

class ShaderCompiler final : public QObject {
    Q_OBJECT
    Q_PROPERTY(QString status READ status NOTIFY statusChanged)
    Q_PROPERTY(bool compiled READ compiled NOTIFY statusChanged)
public:
    explicit ShaderCompiler(QObject *parent = nullptr);

    QString status() const;
    bool compiled() const;
    Q_INVOKABLE QString defaultFragmentShader() const;
    Q_INVOKABLE bool compileFragment(const QString &source);
    Q_INVOKABLE bool exportCompiledShader();

signals:
    void statusChanged();

private:
    QString m_status;
    QByteArray m_compiledData;
};
