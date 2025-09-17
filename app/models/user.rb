class User < ApplicationRecord
  has_many :space_users, dependent: :destroy
  has_many :spaces, through: :space_users
end
