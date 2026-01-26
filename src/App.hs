{-# LANGUAGE DataKinds #-}
{-# LANGUAGE FlexibleContexts #-}
{-# LANGUAGE OverloadedStrings #-}
{-# LANGUAGE TypeOperators #-}

module App (app, server) where

import Servant

import Api
import Types

-- | The WAI application - exported for testing
app :: Application
app = serve api server

-- | Server implementation
server :: Server API
server = healthServer :<|> usersServer :<|> postsServer

-- Health handlers
healthServer :: Server HealthAPI
healthServer = health :<|> ready
  where
    health = return $ HealthStatus "ok" "0.1.0"
    ready = return $ HealthStatus "ready" "0.1.0"

-- User handlers with proper 404 handling
usersServer :: Server UsersAPI
usersServer = listUsers :<|> getUser :<|> createUser :<|> updateUser :<|> deleteUser :<|> getUserPosts
  where
    listUsers = return sampleUsers

    getUser uid
      | uid `elem` map userId sampleUsers = return $ findUser uid
      | otherwise = throwError err404 { errBody = "User not found" }

    createUser cu
      | createUserName cu == "" = throwError err400 { errBody = "Name is required" }
      | createUserEmail cu == "" = throwError err400 { errBody = "Email is required" }
      | otherwise = return $ User 3 (createUserName cu) (createUserEmail cu)

    updateUser uid cu
      | uid `elem` map userId sampleUsers =
          if createUserName cu == "" || createUserEmail cu == ""
          then throwError err400 { errBody = "Name and email are required" }
          else return $ User uid (createUserName cu) (createUserEmail cu)
      | otherwise = throwError err404 { errBody = "User not found" }

    deleteUser uid
      | uid `elem` map userId sampleUsers = return NoContent
      | otherwise = throwError err404 { errBody = "User not found" }

    getUserPosts uid
      | uid `elem` map userId sampleUsers = return $ filter (\p -> postUserId p == uid) samplePosts
      | otherwise = throwError err404 { errBody = "User not found" }

    findUser uid = head $ filter (\u -> userId u == uid) sampleUsers

-- Post handlers with proper 404 handling
postsServer :: Server PostsAPI
postsServer = listPosts :<|> getPost :<|> createPost :<|> updatePost :<|> deletePost
  where
    listPosts mLimit mOffset =
      let posts = maybe samplePosts (\o -> drop o samplePosts) mOffset
          result = maybe posts (\l -> take l posts) mLimit
      in return result

    getPost pid
      | pid `elem` map postId samplePosts = return $ findPost pid
      | otherwise = throwError err404 { errBody = "Post not found" }

    createPost cp
      | createPostTitle cp == "" = throwError err400 { errBody = "Title is required" }
      | createPostBody cp == "" = throwError err400 { errBody = "Body is required" }
      | otherwise = return $ BlogPost 3 (createPostUserId cp) (createPostTitle cp) (createPostBody cp)

    updatePost pid cp
      | pid `elem` map postId samplePosts =
          if createPostTitle cp == "" || createPostBody cp == ""
          then throwError err400 { errBody = "Title and body are required" }
          else return $ BlogPost pid (createPostUserId cp) (createPostTitle cp) (createPostBody cp)
      | otherwise = throwError err404 { errBody = "Post not found" }

    deletePost pid
      | pid `elem` map postId samplePosts = return NoContent
      | otherwise = throwError err404 { errBody = "Post not found" }

    findPost pid = head $ filter (\p -> postId p == pid) samplePosts

-- Sample data
sampleUsers :: [User]
sampleUsers =
  [ User 1 "Alice" "alice@example.com"
  , User 2 "Bob" "bob@example.com"
  ]

samplePosts :: [BlogPost]
samplePosts =
  [ BlogPost 1 1 "First Post" "Hello world"
  , BlogPost 2 1 "Second Post" "Another post"
  ]
