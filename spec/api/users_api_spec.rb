# frozen_string_literal: true

# =============================================================================
# API TESTS - JSONPlaceholder
# =============================================================================
# Example API tests using JSONPlaceholder (free fake API).
# Demonstrates: REST API testing, assertions, HTTP methods
#
# API Documentation: https://jsonplaceholder.typicode.com/
# =============================================================================

RSpec.describe 'Users API', type: :api do
  include Helpers::ApiHelper

  # ===========================================================================
  # GET REQUESTS
  # ===========================================================================

  describe 'GET /users' do
    it 'returns list of users' do
      response = api_get('/users')

      expect_status(response, 200)
      expect_array_response(response)
      expect_array_length(response, 10)
    end

    it 'returns users with required fields' do
      response = api_get('/users')
      user = response_body(response).first

      expect(user).to have_key(:id)
      expect(user).to have_key(:name)
      expect(user).to have_key(:email)
      expect(user).to have_key(:username)
    end
  end

  describe 'GET /users/:id' do
    it 'returns single user by id' do
      response = api_get('/users/1')

      expect_status(response, 200)
      expect_field_value(response, :id, 1)
      expect_response_key(response, :name)
    end

    it 'returns 404 for non-existent user' do
      response = api_get('/users/999')

      expect_status(response, 404)
    end
  end

  # ===========================================================================
  # POST REQUESTS
  # ===========================================================================

  describe 'POST /users' do
    it 'creates a new user' do
      new_user = {
        name: 'John Doe',
        username: 'johndoe',
        email: 'john@example.com'
      }

      response = api_post('/users', body: new_user)

      expect_status(response, 201)
      expect_field_value(response, :name, 'John Doe')
      expect_field_value(response, :email, 'john@example.com')
      expect_response_key(response, :id)
    end

    it 'creates user with factory data' do
      user_data = UserFactory.random_user

      response = api_post('/users', body: {
        name: 'Test User',
        username: user_data[:username],
        email: "#{user_data[:username]}@example.com"
      })

      expect_status(response, 201)
    end
  end

  # ===========================================================================
  # PUT REQUESTS
  # ===========================================================================

  describe 'PUT /users/:id' do
    it 'updates an existing user' do
      updated_data = {
        id: 1,
        name: 'Updated Name',
        username: 'updateduser',
        email: 'updated@example.com'
      }

      response = api_put('/users/1', body: updated_data)

      expect_status(response, 200)
      expect_field_value(response, :name, 'Updated Name')
    end
  end

  # ===========================================================================
  # PATCH REQUESTS
  # ===========================================================================

  describe 'PATCH /users/:id' do
    it 'partially updates a user' do
      response = api_patch('/users/1', body: { name: 'Patched Name' })

      expect_status(response, 200)
      expect_field_value(response, :name, 'Patched Name')
    end
  end

  # ===========================================================================
  # DELETE REQUESTS
  # ===========================================================================

  describe 'DELETE /users/:id' do
    it 'deletes a user' do
      response = api_delete('/users/1')

      expect_status(response, 200)
    end
  end
end
