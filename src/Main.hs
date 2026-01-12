{-# LANGUAGE DataKinds #-}
{-# LANGUAGE TypeOperators #-}

module Main where

import Network.Wai.Handler.Warp (run)
import Servant

import Api
import Types

main :: IO ()
main = do
  putStrLn "Starting server on port 8080..."
  run 8080 app

app :: Application
app = serve api server

server :: Server API
server = healthServer :<|> usersServer :<|> postsServer

-- Health handlers
healthServer :: Server HealthAPI
healthServer = health :<|> ready
  where
    health = return $ HealthStatus "ok" "0.1.0"
    ready = return $ HealthStatus "ready" "0.1.0"

-- User handlers
usersServer :: Server UsersAPI
usersServer = listUsers :<|> getUser :<|> createUser :<|> updateUser :<|> deleteUser :<|> getUserPosts
  where
    listUsers = return sampleUsers
    getUser uid = return $ User uid "Sample User" "user@example.com"
    createUser cu = return $ User 1 (createUserName cu) (createUserEmail cu)
    updateUser uid cu = return $ User uid (createUserName cu) (createUserEmail cu)
    deleteUser _ = return NoContent
    getUserPosts userId = return [Post 1 userId "Sample Post" "Post body"]

-- Post handlers
postsServer :: Server PostsAPI
postsServer = listPosts :<|> getPost :<|> createPost
  where
    listPosts _limit _offset = return samplePosts
    getPost pid = return $ Post pid 1 "Sample Post" "Post body"
    createPost post = return post

-- Sample data
sampleUsers :: [User]
sampleUsers =
  [ User 1 "Alice" "alice@example.com"
  , User 2 "Bob" "bob@example.com"
  ]

samplePosts :: [Post]
samplePosts =
  [ Post 1 1 "First Post" "Hello world"
  , Post 2 1 "Second Post" "Another post"
  ]
