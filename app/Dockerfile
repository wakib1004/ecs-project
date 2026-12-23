# Stage 1: Build stage

FROM golang:1.27-bookworm AS builder

WORKDIR /app

RUN apt-get update \
    && apt-get install -y curl \
    wget \
    && curl -o- https://raw.githubusercontent.com/nvm-sh/nvm/v0.41.0/install.sh | bash \
    && \. "$HOME/.nvm/nvm.sh" \
    && nvm install 26 \
    && wget -qO- https://get.pnpm.io/install.sh | ENV="$HOME/.shrc" SHELL="$(which sh)" sh - \
    && go install github.com/magefile/mage@v1.17.2 \
    && mage -init 

ENV NODE_HOME="/root/.nvm/versions/node/v26.13.1"
ENV PNPM_HOME="/root/.local/share/pnpm"
ENV PATH="${PATH}:${PNPM_HOME}/bin:/root/.nvm:${NODE_HOME}/bin"

COPY go.mod go.sum ./
RUN go mod download

WORKDIR /app/frontend

COPY ./frontend/pnpm-lock.yaml ./frontend/pnpm-workspace.yaml ./frontend/package.json .
RUN pnpm install --frozen-lockfile

COPY ./frontend .
RUN pnpm run build

WORKDIR /app

COPY . .

RUN mage build \
    && mkdir files db \
    && wget  -P /app "https://truststore.pki.rds.amazonaws.com/global/global-bundle.pem"

# Stage 2: Runtime stage

FROM gcr.io/distroless/base-debian13

WORKDIR /app

COPY --chown=nonroot:nonroot --from=builder /app/MyApp ./
COPY --chown=nonroot:nonroot --from=builder /app/files /app/files
COPY --chown=nonroot:nonroot --from=builder /app/db /db
COPY --chown=nonroot:nonroot --from=builder /app/global-bundle.pem /app/global-bundle.pem

ENV VIKUNJA_SERVICE_PUBLICURL="http://localhost:3456"
ENV VIKUNJA_DATABASE_PATH="/db/vikunja.db"

USER nonroot

EXPOSE 3456

ENTRYPOINT ["/app/MyApp"]