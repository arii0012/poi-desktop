#include "ShaderCompiler.h"

#include <QCoreApplication>
#include <QDir>
#include <QFile>
#include <QFileInfo>
#include <QFileDialog>
#include <QRegularExpression>
#include <QSaveFile>
#include <QStandardPaths>
#include <QUrl>

namespace {
QString savedShaderPath() {
    return QDir(QStandardPaths::writableLocation(QStandardPaths::AppDataLocation))
        .filePath(QStringLiteral("shaders/custom-material.frag"));
}

bool isCustomMaterialSnippet(const QString &source) {
    static const QRegularExpression entryPoint(
        QStringLiteral(R"(\bvoid\s+MAIN\s*\(\s*\))"));
    static const QRegularExpression standaloneMain(
        QStringLiteral(R"(\bvoid\s+main\s*\())"));
    static const QRegularExpression layoutDeclaration(
        QStringLiteral(R"(\blayout\s*\())"));

    return entryPoint.match(source).hasMatch()
        && !source.contains(QStringLiteral("#version"))
        && !standaloneMain.match(source).hasMatch()
        && !layoutDeclaration.match(source).hasMatch();
}
}

ShaderCompiler::ShaderCompiler(QObject *parent) : QObject(parent) {
    const QString path = savedShaderPath();
    QFile file(path);
    if (!file.exists() || file.size() <= 0 || file.size() > 256 * 1024)
        return;

    if (!file.open(QIODevice::ReadOnly))
        return;

    const QByteArray source = file.readAll();
    const QString text = QString::fromUtf8(source);
    if (!isCustomMaterialSnippet(text))
        return;

    m_compiledData = source;
    m_appliedShaderUrl = QUrl::fromLocalFile(path).toString(QUrl::FullyEncoded);
    m_status = tr("Previously applied CustomMaterial shader restored.");
}

QString ShaderCompiler::status() const {
    return m_status;
}

bool ShaderCompiler::compiled() const {
    return !m_compiledData.isEmpty();
}

bool ShaderCompiler::hasAppliedShader() const {
    return !m_appliedShaderUrl.isEmpty();
}

QString ShaderCompiler::appliedShaderUrl() const {
    return m_appliedShaderUrl;
}

bool ShaderCompiler::statusIsError() const {
    return m_statusIsError;
}

QString ShaderCompiler::defaultFragmentShader() const {
    return QStringLiteral(R"(void MAIN()
{
    float pulse = 0.5 + 0.5 * sin(UV0.x * 18.0 + UV0.y * 12.0);
    vec3 base = mix(vec3(0.08, 0.18, 0.42), vec3(0.35, 0.12, 0.62), pulse);
    BASE_COLOR = vec4(base, 1.0);
    EMISSIVE_COLOR = base * 0.18;
}
)");
}

bool ShaderCompiler::compileFragment(const QString &source) {
    const QByteArray sourceBytes = source.toUtf8();
    const QString trimmed = source.trimmed();

    if (sourceBytes.isEmpty() || sourceBytes.size() > 256 * 1024) {
        m_status = tr("Shader source is empty or exceeds the 256 KiB limit.");
        m_statusIsError = true;
        emit statusChanged();
        return false;
    }

    if (!isCustomMaterialSnippet(trimmed)) {
        m_status = tr("Use a Qt Quick 3D CustomMaterial snippet: define void MAIN() and do not add #version, layout, or a standalone main().");
        m_statusIsError = true;
        emit statusChanged();
        return false;
    }

    const QString path = savedShaderPath();
    if (!QDir().mkpath(QFileInfo(path).absolutePath())) {
        m_status = tr("Could not create the application shader directory.");
        m_statusIsError = true;
        emit statusChanged();
        return false;
    }

    QSaveFile file(path);
    if (!file.open(QIODevice::WriteOnly) || file.write(sourceBytes) != sourceBytes.size()) {
        file.cancelWriting();
        m_status = tr("Could not save the CustomMaterial shader source.");
        m_statusIsError = true;
        emit statusChanged();
        return false;
    }
    if (!file.commit()) {
        m_status = tr("Could not finish saving the CustomMaterial shader source.");
        m_statusIsError = true;
        emit statusChanged();
        return false;
    }

    m_compiledData = sourceBytes;
    m_appliedShaderUrl = QUrl::fromLocalFile(path).toString(QUrl::FullyEncoded);
    m_status = tr("Shader snippet saved and applied to the preview sphere. Qt Quick 3D compiles it for the active graphics backend.");
    m_statusIsError = false;
    emit statusChanged();
    return true;
}

bool ShaderCompiler::exportCompiledShader() {
    if (m_compiledData.isEmpty()) {
        m_status = tr("Apply a shader before exporting it.");
        m_statusIsError = true;
        emit statusChanged();
        return false;
    }

    const QString fileName = QFileDialog::getSaveFileName(
        nullptr, tr("Export Qt Quick 3D shader snippet"),
        QStringLiteral("custom-material.frag"),
        tr("Qt Quick 3D fragment snippets (*.frag);;All files (*)")
    );
    if (fileName.isEmpty())
        return false;

    QSaveFile file(fileName);
    if (!file.open(QIODevice::WriteOnly) || file.write(m_compiledData) != m_compiledData.size()) {
        file.cancelWriting();
        m_status = tr("Could not write the shader source file.");
        m_statusIsError = true;
        emit statusChanged();
        return false;
    }
    if (!file.commit()) {
        m_status = tr("Could not finish writing the shader source file.");
        m_statusIsError = true;
        emit statusChanged();
        return false;
    }

    m_status = tr("Qt Quick 3D shader snippet exported.");
    m_statusIsError = false;
    emit statusChanged();
    return true;
}

void ShaderCompiler::clearAppliedShader() {
    const QString path = savedShaderPath();
    if (QFileInfo::exists(path) && !QFile::remove(path)) {
        m_status = tr("Could not remove the saved CustomMaterial shader. The currently applied shader was kept.");
        m_statusIsError = true;
        emit statusChanged();
        return;
    }

    m_compiledData.clear();
    m_appliedShaderUrl.clear();
    m_status = tr("Custom shader removed. The preview sphere uses its standard PBR material.");
    m_statusIsError = false;
    emit statusChanged();
}
