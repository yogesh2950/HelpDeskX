class Comment < ApplicationRecord
  belongs_to :ticket
  # belongs_to :user
  before_validation :strip_params
  after_create :create_mention_notifications

  validates :content, length: {maximum: 70}, presence: true

  private

  def create_mention_notifications
    # Find user's firstname starting with @
    regex = /@([a-zA-Z0-9]+ [a-zA-Z0-9]+)/

    first_names = []
    last_names = []

    flt_usr = content.scan(regex).flatten

    flt_usr.each do |usr|
      first_names << usr.split.first
      last_names << usr.split.second
    end

    user_arr = User.where(first_name: first_names, last_name: last_names)
    if user_arr.present?
      user_arr.each do |user|
        SendCommentNotificationJob.perform_later(user)
      end
    else
      puts "User not found"
    end
  end

  def strip_params
    self.content = content&.strip
  end
end
