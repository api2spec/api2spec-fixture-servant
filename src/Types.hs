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

-- | BlogPost type for nested resources
data BlogPost = BlogPost
  { postId :: Int
  , postUserId :: Int
  , postTitle :: Text
  , postBody :: Text
  } deriving (Eq, Show, Generic)

instance ToJSON BlogPost
instance FromJSON BlogPost

-- | Create post request (without postId field)
data CreatePost = CreatePost
  { createPostUserId :: Int
  , createPostTitle :: Text
  , createPostBody :: Text
  } deriving (Eq, Show, Generic)

instance ToJSON CreatePost
instance FromJSON CreatePost

-- | Health check response
data HealthStatus = HealthStatus
  { status :: Text
  , version :: Text
  } deriving (Eq, Show, Generic)

instance ToJSON HealthStatus
instance FromJSON HealthStatus
