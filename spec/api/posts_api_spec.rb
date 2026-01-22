# frozen_string_literal: true

# =============================================================================
# API TESTS - Posts
# =============================================================================
# Example API tests for posts endpoint.
# Demonstrates: Query parameters, nested resources, filtering
# =============================================================================

RSpec.describe 'Posts API', type: :api do
  include Helpers::ApiHelper

  describe 'GET /posts' do
    it 'returns all posts' do
      response = api_get('/posts')

      expect_status(response, 200)
      expect_array_response(response)
    end

    it 'filters posts by userId' do
      response = api_get('/posts', params: { userId: 1 })

      expect_status(response, 200)
      posts = response_body(response)

      # All posts should belong to user 1
      posts.each do |post|
        expect(post[:userId]).to eq(1)
      end
    end
  end

  describe 'GET /posts/:id/comments' do
    it 'returns comments for a post' do
      response = api_get('/posts/1/comments')

      expect_status(response, 200)
      expect_array_response(response)

      comments = response_body(response)
      comments.each do |comment|
        expect(comment[:postId]).to eq(1)
        expect(comment).to have_key(:email)
        expect(comment).to have_key(:body)
      end
    end
  end

  describe 'POST /posts' do
    it 'creates a new post' do
      new_post = {
        title: 'Test Post Title',
        body: 'This is the test post body content.',
        userId: 1
      }

      response = api_post('/posts', body: new_post)

      expect_status(response, 201)
      expect_field_value(response, :title, 'Test Post Title')
      expect_field_value(response, :userId, 1)
    end
  end
end
