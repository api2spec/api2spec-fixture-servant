FROM haskell:9.4-slim

WORKDIR /app

# Install dependencies first for caching
COPY api2spec-fixture-servant.cabal ./
RUN cabal update && cabal build --only-dependencies

# Copy source and build
COPY . .
RUN cabal build

# Expose API port
EXPOSE 8080

CMD ["cabal", "run", "api2spec-fixture-servant"]
