# frozen_string_literal: true

# =============================================================================
# USER FACTORY
# =============================================================================
# Generates test user data using Faker.
# Useful for creating random test data.
#
# Usage:
#   user = UserFactory.random_user
#   user = UserFactory.checkout_info
# =============================================================================

require 'faker'

module UserFactory
  module_function

  # Generate random user credentials
  def random_user
    {
      username: Faker::Internet.username,
      password: Faker::Internet.password(min_length: 8)
    }
  end

  # Generate random checkout information
  def checkout_info
    {
      first_name: Faker::Name.first_name,
      last_name: Faker::Name.last_name,
      postal_code: Faker::Address.zip_code
    }
  end

  # Generate random address
  def address
    {
      street: Faker::Address.street_address,
      city: Faker::Address.city,
      state: Faker::Address.state,
      zip: Faker::Address.zip_code,
      country: Faker::Address.country
    }
  end

  # Generate random credit card (for testing forms, NOT real)
  def credit_card
    {
      number: Faker::Finance.credit_card(:visa).delete('-'),
      expiry: "#{rand(1..12).to_s.rjust(2, '0')}/#{rand(25..30)}",
      cvv: rand(100..999).to_s
    }
  end

  # Valid Sauce Demo user
  def valid_user
    {
      username: 'standard_user',
      password: 'secret_sauce'
    }
  end

  # Invalid user (locked out)
  def locked_user
    {
      username: 'locked_out_user',
      password: 'secret_sauce'
    }
  end
end
