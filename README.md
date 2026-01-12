# api2spec-fixture-servant

Servant (Haskell) API fixture for testing api2spec.

## Development with Docker

```bash
# Build and run
docker compose up app

# Interactive development shell
docker compose run --rm dev

# Inside the container
cabal build
cabal run api2spec-fixture-servant
```

## API Endpoints

- `GET /health` - Health check
- `GET /health/ready` - Readiness check
- `GET /users` - List users
- `GET /users/:id` - Get user by ID
- `POST /users` - Create user
- `PUT /users/:id` - Update user
- `DELETE /users/:id` - Delete user
- `GET /users/:userId/posts` - Get user's posts
- `GET /posts` - List posts (with pagination)
- `GET /posts/:id` - Get post by ID
- `POST /posts` - Create post

## Testing with api2spec

```bash
api2spec generate --framework servant .
```
