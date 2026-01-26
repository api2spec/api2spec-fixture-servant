{-# LANGUAGE OverloadedStrings #-}
{-# LANGUAGE QuasiQuotes #-}

module ApiSpec (spec) where

import Test.Hspec
import Test.Hspec.Wai
import Test.Hspec.Wai.JSON
import Network.HTTP.Types

import App (app)

spec :: Spec
spec = with (return app) $ do

  -- Health Endpoints
  describe "GET /health" $ do
    it "returns 200 with health status" $ do
      get "/health" `shouldRespondWith` 200

    it "returns JSON with status ok" $ do
      get "/health" `shouldRespondWith` [json|{status: "ok", version: "0.1.0"}|]

  describe "GET /health/ready" $ do
    it "returns 200 with ready status" $ do
      get "/health/ready" `shouldRespondWith` 200

    it "returns JSON with status ready" $ do
      get "/health/ready" `shouldRespondWith` [json|{status: "ready", version: "0.1.0"}|]

  -- Users Endpoints
  describe "GET /users" $ do
    it "returns 200 with user list" $ do
      get "/users" `shouldRespondWith` 200

    it "returns list of users" $ do
      get "/users" `shouldRespondWith`
        [json|[
          {userId: 1, userName: "Alice", userEmail: "alice@example.com"},
          {userId: 2, userName: "Bob", userEmail: "bob@example.com"}
        ]|]

  describe "GET /users/:id" $ do
    it "returns 200 for existing user" $ do
      get "/users/1" `shouldRespondWith` 200

    it "returns user data for existing user" $ do
      get "/users/1" `shouldRespondWith`
        [json|{userId: 1, userName: "Alice", userEmail: "alice@example.com"}|]

    it "returns 404 for non-existent user" $ do
      get "/users/999" `shouldRespondWith` 404

  describe "POST /users" $ do
    it "returns 201 for valid user creation" $ do
      let body = [json|{createUserName: "Charlie", createUserEmail: "charlie@example.com"}|]
      request methodPost "/users" [("Content-Type", "application/json")] body
        `shouldRespondWith` 201

    it "returns created user with assigned id" $ do
      let body = [json|{createUserName: "Charlie", createUserEmail: "charlie@example.com"}|]
      request methodPost "/users" [("Content-Type", "application/json")] body
        `shouldRespondWith` [json|{userId: 3, userName: "Charlie", userEmail: "charlie@example.com"}|]
        { matchStatus = 201 }

    it "returns 400 for empty name" $ do
      let body = [json|{createUserName: "", createUserEmail: "charlie@example.com"}|]
      request methodPost "/users" [("Content-Type", "application/json")] body
        `shouldRespondWith` 400

    it "returns 400 for empty email" $ do
      let body = [json|{createUserName: "Charlie", createUserEmail: ""}|]
      request methodPost "/users" [("Content-Type", "application/json")] body
        `shouldRespondWith` 400

  describe "PUT /users/:id" $ do
    it "returns 200 for valid user update" $ do
      let body = [json|{createUserName: "Alice Updated", createUserEmail: "alice.updated@example.com"}|]
      request methodPut "/users/1" [("Content-Type", "application/json")] body
        `shouldRespondWith` 200

    it "returns updated user data" $ do
      let body = [json|{createUserName: "Alice Updated", createUserEmail: "alice.updated@example.com"}|]
      request methodPut "/users/1" [("Content-Type", "application/json")] body
        `shouldRespondWith` [json|{userId: 1, userName: "Alice Updated", userEmail: "alice.updated@example.com"}|]

    it "returns 404 for non-existent user" $ do
      let body = [json|{createUserName: "Alice Updated", createUserEmail: "alice.updated@example.com"}|]
      request methodPut "/users/999" [("Content-Type", "application/json")] body
        `shouldRespondWith` 404

    it "returns 400 for empty name" $ do
      let body = [json|{createUserName: "", createUserEmail: "alice@example.com"}|]
      request methodPut "/users/1" [("Content-Type", "application/json")] body
        `shouldRespondWith` 400

    it "returns 400 for empty email" $ do
      let body = [json|{createUserName: "Alice", createUserEmail: ""}|]
      request methodPut "/users/1" [("Content-Type", "application/json")] body
        `shouldRespondWith` 400

  describe "DELETE /users/:id" $ do
    it "returns 204 for existing user deletion" $ do
      delete "/users/1" `shouldRespondWith` 204

    it "returns 404 for non-existent user" $ do
      delete "/users/999" `shouldRespondWith` 404

  describe "GET /users/:userId/posts" $ do
    it "returns 200 with posts for existing user" $ do
      get "/users/1/posts" `shouldRespondWith` 200

    it "returns list of posts for user" $ do
      get "/users/1/posts" `shouldRespondWith`
        [json|[
          {postId: 1, postUserId: 1, postTitle: "First Post", postBody: "Hello world"},
          {postId: 2, postUserId: 1, postTitle: "Second Post", postBody: "Another post"}
        ]|]

    it "returns empty list for user with no posts" $ do
      get "/users/2/posts" `shouldRespondWith` [json|[]|]

    it "returns 404 for non-existent user" $ do
      get "/users/999/posts" `shouldRespondWith` 404

  -- Posts Endpoints
  describe "GET /posts" $ do
    it "returns 200 with post list" $ do
      get "/posts" `shouldRespondWith` 200

    it "returns list of posts" $ do
      get "/posts" `shouldRespondWith`
        [json|[
          {postId: 1, postUserId: 1, postTitle: "First Post", postBody: "Hello world"},
          {postId: 2, postUserId: 1, postTitle: "Second Post", postBody: "Another post"}
        ]|]

    it "supports limit query parameter" $ do
      get "/posts?limit=1" `shouldRespondWith`
        [json|[{postId: 1, postUserId: 1, postTitle: "First Post", postBody: "Hello world"}]|]

    it "supports offset query parameter" $ do
      get "/posts?offset=1" `shouldRespondWith`
        [json|[{postId: 2, postUserId: 1, postTitle: "Second Post", postBody: "Another post"}]|]

    it "supports limit and offset together" $ do
      get "/posts?limit=1&offset=1" `shouldRespondWith`
        [json|[{postId: 2, postUserId: 1, postTitle: "Second Post", postBody: "Another post"}]|]

  describe "GET /posts/:id" $ do
    it "returns 200 for existing post" $ do
      get "/posts/1" `shouldRespondWith` 200

    it "returns post data for existing post" $ do
      get "/posts/1" `shouldRespondWith`
        [json|{postId: 1, postUserId: 1, postTitle: "First Post", postBody: "Hello world"}|]

    it "returns 404 for non-existent post" $ do
      get "/posts/999" `shouldRespondWith` 404

  describe "POST /posts" $ do
    it "returns 201 for valid post creation" $ do
      let body = [json|{createPostUserId: 1, createPostTitle: "New Post", createPostBody: "New content"}|]
      request methodPost "/posts" [("Content-Type", "application/json")] body
        `shouldRespondWith` 201

    it "returns created post with assigned id" $ do
      let body = [json|{createPostUserId: 1, createPostTitle: "New Post", createPostBody: "New content"}|]
      request methodPost "/posts" [("Content-Type", "application/json")] body
        `shouldRespondWith` [json|{postId: 3, postUserId: 1, postTitle: "New Post", postBody: "New content"}|]
        { matchStatus = 201 }

    it "returns 400 for empty title" $ do
      let body = [json|{createPostUserId: 1, createPostTitle: "", createPostBody: "New content"}|]
      request methodPost "/posts" [("Content-Type", "application/json")] body
        `shouldRespondWith` 400

    it "returns 400 for empty body" $ do
      let body = [json|{createPostUserId: 1, createPostTitle: "New Post", createPostBody: ""}|]
      request methodPost "/posts" [("Content-Type", "application/json")] body
        `shouldRespondWith` 400

  describe "PUT /posts/:id" $ do
    it "returns 200 for valid post update" $ do
      let body = [json|{createPostUserId: 1, createPostTitle: "Updated Post", createPostBody: "Updated content"}|]
      request methodPut "/posts/1" [("Content-Type", "application/json")] body
        `shouldRespondWith` 200

    it "returns updated post data" $ do
      let body = [json|{createPostUserId: 1, createPostTitle: "Updated Post", createPostBody: "Updated content"}|]
      request methodPut "/posts/1" [("Content-Type", "application/json")] body
        `shouldRespondWith` [json|{postId: 1, postUserId: 1, postTitle: "Updated Post", postBody: "Updated content"}|]

    it "returns 404 for non-existent post" $ do
      let body = [json|{createPostUserId: 1, createPostTitle: "Updated Post", createPostBody: "Updated content"}|]
      request methodPut "/posts/999" [("Content-Type", "application/json")] body
        `shouldRespondWith` 404

    it "returns 400 for empty title" $ do
      let body = [json|{createPostUserId: 1, createPostTitle: "", createPostBody: "Updated content"}|]
      request methodPut "/posts/1" [("Content-Type", "application/json")] body
        `shouldRespondWith` 400

    it "returns 400 for empty body" $ do
      let body = [json|{createPostUserId: 1, createPostTitle: "Updated Post", createPostBody: ""}|]
      request methodPut "/posts/1" [("Content-Type", "application/json")] body
        `shouldRespondWith` 400

  describe "DELETE /posts/:id" $ do
    it "returns 204 for existing post deletion" $ do
      delete "/posts/1" `shouldRespondWith` 204

    it "returns 404 for non-existent post" $ do
      delete "/posts/999" `shouldRespondWith` 404
