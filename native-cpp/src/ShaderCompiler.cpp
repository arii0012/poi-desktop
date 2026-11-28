#include "ShaderCompiler.h"

#include <QFileDialog>
#include <QSaveFile>
#include <QShaderVersion>
#include <rhi/qshader.h>
#include <rhi/qshaderbaker.h>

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
    if (sourceBytes.isEmpty() || sourceBytes.size() > 256 * 1024) {
        m_compiledData.clear();
        m_status = tr("Shader source is empty or exceeds the 256 KiB limit.");
        emit statusChanged();
        return false;
    }

    QShaderBaker baker;
    baker.setSourceString(sourceBytes, QShader::FragmentStage, QStringLiteral("user-fragment.frag"));
    baker.setGeneratedShaderVariants({QShader::StandardShader});
    baker.setGeneratedShaders({
        {QShader::SpirvShader, QShaderVersion(100)},
        {QShader::GlslShader, QShaderVersion(120)},
        {QShader::HlslShader, QShaderVersion(50)},
        {QShader::MslShader, QShaderVersion(12)}
    });

    const QShader shader = baker.bake();
    if (!shader.isValid()) {
        m_compiledData.clear();
        m_status = baker.errorMessage().isEmpty()
            ? tr("Shader compilation failed. Check Vulkan GLSL syntax.")
            : baker.errorMessage();
        emit statusChanged();
        return false;
    }

    m_compiledData = shader.serialized();
    if (m_compiledData.isEmpty()) {
        m_status = tr("Compilation succeeded, but the shader package could not be serialized.");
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
