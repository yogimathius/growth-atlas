if Rails.env.development?
  GraphiQL::Rails.config.headers['Authorization'] = -> (context) {
    "Bearer <your_token_here>"
  }

  GraphiQL::Rails.config.title = "Growth Atlas GraphQL API"
  GraphiQL::Rails.config.logo = "Growth Atlas"
end
