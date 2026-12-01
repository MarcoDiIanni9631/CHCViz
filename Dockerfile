# CHCViz: draws the predicate dependency graph of a set of CHCs.
#
# Build:  docker build -t chcviz .
# Run:    docker run --rm --user $(id -u):$(id -g) -v "$PWD":/work chcviz MyContract.sol
#         docker run --rm --user $(id -u):$(id -g) -v "$PWD":/work chcviz MyContract.t.pl

# SWI-Prolog (same base image as HornTest)
ARG SWIPL_VERSION=9.3.32
FROM swipl:${SWIPL_VERSION}

# Python, Graphviz, Java (for Eldarica)
RUN apt-get update && apt-get install -y --no-install-recommends \
        python3 graphviz default-jre-headless curl unzip ca-certificates \
    && rm -rf /var/lib/apt/lists/*

# Logtalk 3.77 (swilgt)
RUN curl -sL https://github.com/LogtalkDotOrg/logtalk3/archive/refs/tags/lgt3770stable.tar.gz | tar -xz -C /tmp \
    && cd /tmp/logtalk3-lgt3770stable/scripts && ./install.sh -p /usr/local \
    && rm -rf /tmp/logtalk3-lgt3770stable
ENV LOGTALKHOME=/usr/local/share/logtalk
ENV LOGTALKUSER=/tmp/logtalk

# solc, for the .sol input (SolCMC query).
# 0.8.26: the SMT-LIB query of newer versions (0.8.29) is not read correctly
ARG SOLC_VERSION=0.8.26
RUN curl -sL -o /usr/local/bin/solc https://github.com/ethereum/solidity/releases/download/v${SOLC_VERSION}/solc-static-linux \
    && chmod +x /usr/local/bin/solc && solc --version | grep -q ${SOLC_VERSION}

# Eldarica 2.1, for the .sol input (SMT-LIB to Prolog)
RUN curl -sL -o /tmp/eld.zip https://github.com/uuverifiers/eldarica/releases/download/v2.1/eldarica-bin-2.1.zip \
    && unzip -q /tmp/eld.zip -d /opt && rm /tmp/eld.zip \
    && { [ -d /opt/eldarica ] || mv /opt/eldarica-* /opt/eldarica; } \
    && test -x /opt/eldarica/eld

# CHCViz
COPY . /opt/CHCViz
RUN install -m 755 /opt/CHCViz/chcviz-docker.sh /usr/local/bin/chcviz

ENV HOME=/tmp
WORKDIR /work
ENTRYPOINT ["chcviz"]
