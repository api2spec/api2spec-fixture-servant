{-# LANGUAGE DeriveGeneric #-}

module Types where

import Data.Aeson (FromJSON, ToJSON)
import Data.Text (Text)
import GHC.Generics (Generic)

-- | User type for CRUD operations
data User = User
  { userId :: Int
  , userName :: Text
  , userEmail :: Text
  } deriving (Eq, Show, Generic)

instance ToJSON User
instance FromJSON User

-- | Create user request
data CreateUser = CreateUser
  { createUserName :: Text
  , createUserEmail :: Text
  } deriving (Eq, Show, Generic)

instance ToJSON CreateUser
instance FromJSON CreateUser

-- | Post type for nested resources
data Post = Post
  { postId :: Int
  , postUserId :: Int
  , postTitle :: Text
  , postBody :: Text
  } deriving (Eq, Show, Generic)

instance ToJSON Post
instance FromJSON Post

-- | Health check response
data HealthStatus = HealthStatus
  { status :: Text
  , version :: Text
  } deriving (Eq, Show, Generic)

instance ToJSON HealthStatus
instance FromJSON HealthStatus
