#include "ShaderCompiler.h"

#include <QCoreApplication>
#include <QDir>
#include <QFile>
#include <QFileDialog>
#include <QProcess>
#include <QSaveFile>
#include <QStandardPaths>
#include <QTemporaryDir>

ShaderCompiler::ShaderCompiler(QObject *parent) : QObject(parent) {}

QString ShaderCompiler::status() const {
    return m_status;
}

bool ShaderCompiler::compiled() const {
    return !m_compiledData.isEmpty();
}

QString ShaderCompiler::defaultFragmentShader() const {
    return QStringLiteral(R"(#version 440

layout(location = 0) out vec4 fragColor;

void main()
{
    vec2 uv = gl_FragCoord.xy / vec2(1280.0, 720.0);
    float pulse = 0.5 + 0.5 * sin(uv.x * 18.0 + uv.y * 12.0);
    vec3 base = mix(vec3(0.08, 0.18, 0.42), vec3(0.35, 0.12, 0.62), pulse);
    fragColor = vec4(base, 1.0);
}
)");
}

bool ShaderCompiler::compileFragment(const QString &source) {
    const QByteArray sourceBytes = source.toUtf8();
    if (sourceBytes.trimmed().isEmpty() || sourceBytes.size() > 256 * 1024) {
        m_compiledData.clear();
        m_status = tr("Shader source is empty or exceeds the 256 KiB limit.");
        emit statusChanged();
        return false;
    }

    QTemporaryDir tempDir;
    if (!tempDir.isValid()) {
        m_compiledData.clear();
        m_status = tr("Could not create a temporary directory for shader compilation.");
        emit statusChanged();
        return false;
    }

    const QString inputPath = tempDir.filePath(QStringLiteral("user-fragment.frag"));
    const QString outputPath = tempDir.filePath(QStringLiteral("user-fragment.qsb"));
    QFile input(inputPath);
    if (!input.open(QIODevice::WriteOnly) || input.write(sourceBytes) != sourceBytes.size()) {
        m_compiledData.clear();
        m_status = tr("Could not write temporary shader source.");
        emit statusChanged();
        return false;
    }
    input.close();

    const QString bundledQsb = QDir(QCoreApplication::applicationDirPath())
                                   .filePath(QStringLiteral("qsb.exe"));
    QString executable = QFile::exists(bundledQsb)
        ? bundledQsb
        : QStandardPaths::findExecutable(QStringLiteral("qsb"));
#ifdef Q_OS_MACOS
    if (executable.isEmpty()) {
        const QString macBundled = QDir(QCoreApplication::applicationDirPath())
                                       .filePath(QStringLiteral("../MacOS/qsb"));
        if (QFile::exists(macBundled))
            executable = macBundled;
    }
#endif
    if (executable.isEmpty()) {
        m_compiledData.clear();
        m_status = tr("Qt shader baker (qsb) was not found. Reinstall the application package.");
        emit statusChanged();
        return false;
    }

    QProcess process;
    process.setProgram(executable);
    process.setArguments({QStringLiteral("-o"), outputPath, inputPath});
    process.setProcessChannelMode(QProcess::SeparateChannels);
    process.start();

    if (!process.waitForStarted(5000)) {
        m_compiledData.clear();
        m_status = tr("Could not start qsb: %1").arg(process.errorString());
        emit statusChanged();
        return false;
    }
    if (!process.waitForFinished(30000)) {
        process.kill();
        process.waitForFinished();
        m_compiledData.clear();
        m_status = tr("Shader compilation timed out after 30 seconds.");
        emit statusChanged();
        return false;
    }

    if (process.exitStatus() != QProcess::NormalExit || process.exitCode() != 0) {
        const QString details = QString::fromUtf8(process.readAllStandardError()).trimmed();
        m_compiledData.clear();
        m_status = details.isEmpty()
            ? tr("Shader compilation failed (qsb exit code %1).").arg(process.exitCode())
            : details.left(3000);
        emit statusChanged();
        return false;
    }

    QFile output(outputPath);
    if (!output.open(QIODevice::ReadOnly)) {
        m_compiledData.clear();
        m_status = tr("qsb completed but did not create an output package.");
        emit statusChanged();
        return false;
    }
    m_compiledData = output.readAll();
    if (m_compiledData.isEmpty()) {
        m_status = tr("The generated .qsb package is empty.");
        emit statusChanged();
        return false;
    }

    m_status = tr("Compiled successfully. The portable .qsb package is ready to export.");
    emit statusChanged();
    return true;
}

bool ShaderCompiler::exportCompiledShader() {
    if (m_compiledData.isEmpty()) {
        m_status = tr("Compile a shader before exporting it.");
        emit statusChanged();
        return false;
    }

    const QString fileName = QFileDialog::getSaveFileName(
        nullptr, tr("Export compiled shader"), QStringLiteral("custom-fragment.qsb"),
        tr("Qt shader packages (*.qsb)")
    );
    if (fileName.isEmpty())
        return false;

    QSaveFile file(fileName);
    if (!file.open(QIODevice::WriteOnly) || file.write(m_compiledData) != m_compiledData.size()) {
        file.cancelWriting();
        m_status = tr("Could not write the shader package.");
        emit statusChanged();
        return false;
    }
    if (!file.commit()) {
        m_status = tr("Could not finish writing the shader package.");
        emit statusChanged();
        return false;
    }

    m_status = tr("Shader package exported.");
    emit statusChanged();
    return true;
}
