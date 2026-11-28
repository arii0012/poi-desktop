#pragma once

#include <QObject>
#include <QString>
#include <QByteArray>

class ShaderCompiler final : public QObject {
    Q_OBJECT
    Q_PROPERTY(QString status READ status NOTIFY statusChanged)
    Q_PROPERTY(bool compiled READ compiled NOTIFY statusChanged)
    Q_PROPERTY(bool hasAppliedShader READ hasAppliedShader NOTIFY statusChanged)
    Q_PROPERTY(QString appliedShaderUrl READ appliedShaderUrl NOTIFY statusChanged)
    Q_PROPERTY(bool statusIsError READ statusIsError NOTIFY statusChanged)
public:
    explicit ShaderCompiler(QObject *parent = nullptr);

    QString status() const;
    bool compiled() const;
    bool hasAppliedShader() const;
    QString appliedShaderUrl() const;
    bool statusIsError() const;
    Q_INVOKABLE QString defaultFragmentShader() const;
    Q_INVOKABLE bool compileFragment(const QString &source);
    Q_INVOKABLE bool exportCompiledShader();
    Q_INVOKABLE void clearAppliedShader();

signals:
    void statusChanged();

private:
    QString m_status;
    QByteArray m_compiledData;
    QString m_appliedShaderUrl;
    bool m_statusIsError = false;
};
