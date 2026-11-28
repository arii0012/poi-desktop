#include "ShaderCompiler.h"

#include <QCoreApplication>
#include <QDir>
#include <QFile>
#include <QFileDialog>
#include <QRegularExpression>
#include <QSaveFile>
#include <QStandardPaths>
#include <QUrl>

ShaderCompiler::ShaderCompiler(QObject *parent) : QObject(parent) {}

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

QString ShaderCompiler::defaultFragmentShader() const {
    // Qt Quick 3D CustomMaterial shader snippets are not standalone GLSL
    // programs: the engine provides the shader entry point and material inputs.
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
        emit statusChanged();
        return false;
    }

    // CustomMaterial expects a Qt Quick 3D snippet with MAIN(), not a complete
    // Vulkan shader with #version, layout declarations, or void main().
    static const QRegularExpression entryPoint(
        QStringLiteral(R"(\bvoid\s+MAIN\s*\(\s*\))"));
    static const QRegularExpression standaloneMain(
        QStringLiteral(R"(\bvoid\s+main\s*\())"));
    if (!entryPoint.match(trimmed).hasMatch() ||
        trimmed.contains(QStringLiteral("#version")) ||
        standaloneMain.match(trimmed).hasMatch() ||
        trimmed.contains(QStringLiteral("layout("))) {
        m_status = tr("Use a Qt Quick 3D CustomMaterial snippet: define void MAIN() and do not add #version, layout, or a standalone main().");
        emit statusChanged();
        return false;
    }

    const QString appData = QStandardPaths::writableLocation(QStandardPaths::AppDataLocation);
    if (appData.isEmpty() || !QDir().mkpath(appData + QStringLiteral("/shaders"))) {
        m_status = tr("Could not create the application shader directory.");
        emit statusChanged();
        return false;
    }

    const QString shaderPath = QDir(appData).filePath(QStringLiteral("shaders/custom-material.frag"));
    QSaveFile file(shaderPath);
    if (!file.open(QIODevice::WriteOnly) || file.write(sourceBytes) != sourceBytes.size()) {
        file.cancelWriting();
        m_status = tr("Could not save the CustomMaterial shader source.");
        emit statusChanged();
        return false;
    }
    if (!file.commit()) {
        m_status = tr("Could not finish saving the CustomMaterial shader source.");
        emit statusChanged();
        return false;
    }

    m_compiledData = sourceBytes;
    m_appliedShaderUrl = QUrl::fromLocalFile(shaderPath).toString(QUrl::FullyEncoded);
    m_status = tr("Shader snippet saved and applied to the preview sphere. Qt Quick 3D compiles it for the active graphics backend.");
    emit statusChanged();
    return true;
}

bool ShaderCompiler::exportCompiledShader() {
    if (m_compiledData.isEmpty()) {
        m_status = tr("Apply a shader before exporting it.");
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
        emit statusChanged();
        return false;
    }
    if (!file.commit()) {
        m_status = tr("Could not finish writing the shader source file.");
        emit statusChanged();
        return false;
    }

    m_status = tr("Qt Quick 3D shader snippet exported.");
    emit statusChanged();
    return true;
}

void ShaderCompiler::clearAppliedShader() {
    m_compiledData.clear();
    m_appliedShaderUrl.clear();
    m_status = tr("Custom shader removed. The preview sphere uses its standard PBR material.");
    emit statusChanged();
}
