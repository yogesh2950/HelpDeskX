class Comment < ApplicationRecord
  belongs_to :ticket
  # belongs_to :user

  after_create :create_mention_notifications

  validates :content, length: {maximum: 70}, presence: true

  private

  def create_mention_notifications
    # Find usernames starting with @
    regex = /@([a-zA-Z0-9_]+)/
    content.scan(regex).flatten.uniq.each do |username|
      @user = User.find_by(first_name: username)
      CommentMailer.comment_email(@user).deliver_now
      puts "#{@user} =============="
      puts @user.id
    end
  end
end
