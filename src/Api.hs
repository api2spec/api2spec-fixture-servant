{-# LANGUAGE DataKinds #-}
{-# LANGUAGE TypeOperators #-}

module Api where

import Servant
import Types

-- | Main API type combining all endpoints
type API =
       HealthAPI
  :<|> UsersAPI
  :<|> PostsAPI

-- | Health check endpoints
type HealthAPI =
       "health" :> Get '[JSON] HealthStatus
  :<|> "health" :> "ready" :> Get '[JSON] HealthStatus

-- | User CRUD endpoints
type UsersAPI = "users" :>
  (    Get '[JSON] [User]
  :<|> Capture "id" Int :> Get '[JSON] User
  :<|> ReqBody '[JSON] CreateUser :> PostCreated '[JSON] User
  :<|> Capture "id" Int :> ReqBody '[JSON] CreateUser :> Put '[JSON] User
  :<|> Capture "id" Int :> DeleteNoContent
  -- Nested posts under users
  :<|> Capture "userId" Int :> "posts" :> Get '[JSON] [BlogPost]
  )

-- | Post endpoints with query parameters
type PostsAPI = "posts" :>
  (    QueryParam "limit" Int :> QueryParam "offset" Int :> Get '[JSON] [BlogPost]
  :<|> Capture "id" Int :> Get '[JSON] BlogPost
  :<|> ReqBody '[JSON] CreatePost :> PostCreated '[JSON] BlogPost
  :<|> Capture "id" Int :> ReqBody '[JSON] CreatePost :> Put '[JSON] BlogPost
  :<|> Capture "id" Int :> DeleteNoContent
  )

api :: Proxy API
api = Proxy
