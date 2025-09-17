class SpaceInvitation < ApplicationRecord
  belongs_to :inviter, class_name: "User"
  belongs_to :space
end
