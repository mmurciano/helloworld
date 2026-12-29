FROM jenkins/jenkins:lts-jdk21

USER root
RUN apt-get update && \
    apt-get install -y --no-install-recommends python3 python3-venv curl ca-certificates && \
    rm -rf /var/lib/apt/lists/*

RUN python3 -m venv /opt/python-ci && \
    /opt/python-ci/bin/pip install --no-cache-dir \
        pytest==9.2.0 flask==3.1.3 coverage==7.18.1 flake8==7.5.0 bandit==1.9.4

RUN mkdir -p /opt/wiremock && \
    curl -fsSL https://repo.maven.apache.org/maven2/org/wiremock/wiremock-standalone/3.9.2/wiremock-standalone-3.9.2.jar -o /opt/wiremock/wiremock.jar && \
    echo "77b88dc41c3268e3ce391f3fef222b0cd0696f286d3fc35a84ba22ffcb877012  /opt/wiremock/wiremock.jar" | sha256sum -c -

RUN curl -fsSL https://archive.apache.org/dist/jmeter/binaries/apache-jmeter-5.6.3.tgz -o /tmp/jmeter.tgz && \
    echo "5978a1a35edb5a7d428e270564ff49d2b1b257a65e17a759d259a9283fc17093e522fe46f474a043864aea6910683486340706d745fcdf3db1505fd71e689083  /tmp/jmeter.tgz" | sha512sum -c - && \
    tar -xzf /tmp/jmeter.tgz -C /opt && \
    rm /tmp/jmeter.tgz

ENV PATH="/opt/python-ci/bin:/opt/apache-jmeter-5.6.3/bin:${PATH}"

USER jenkins
