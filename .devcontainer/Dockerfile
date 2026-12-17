# Ambiente de desenvolvimento do Radar: Ubuntu 24.04 + Java 25 (Temurin).
# Node, Docker CLI, kubectl, GitHub CLI e Claude Code vêm das features do devcontainer.json.
# Gradle não é instalado: o build usa o wrapper ./gradlew da raiz, que baixa a versão fixada.
FROM eclipse-temurin:25-jdk AS jdk

FROM mcr.microsoft.com/devcontainers/base:noble

COPY --from=jdk /opt/java/openjdk /opt/java/openjdk
ENV JAVA_HOME=/opt/java/openjdk
ENV PATH="${JAVA_HOME}/bin:${PATH}"
ENV GRADLE_USER_HOME=/home/vscode/.gradle

RUN apt-get update \
    && DEBIAN_FRONTEND=noninteractive apt-get install -y --no-install-recommends \
        postgresql-client \
        jq \
        unzip \
        less \
    && rm -rf /var/lib/apt/lists/*

# Diretórios pré-criados com dono vscode: volumes nomeados novos herdam esse dono
# (cache do Gradle e configuração do Claude Code persistem entre rebuilds).
RUN mkdir -p /home/vscode/.gradle /home/vscode/.claude \
    && chown -R vscode:vscode /home/vscode/.gradle /home/vscode/.claude
