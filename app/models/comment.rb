class Comment < ApplicationRecord
  belongs_to :ticket
  # belongs_to :user
  before_validation :strip_params
  after_commit :create_mention_notifications
  before_update :prevent_update
  before_destroy :prevent_destroy

  validates :content, length: {maximum: 70}, presence: true

  private

  def create_mention_notifications
    regex = /@([a-zA-Z0-9]+ [a-zA-Z0-9]+)/

    first_names = []
    last_names = []

    flt_usr = content.scan(regex).flatten     # ["Yogesh Sutar", "Admin admin"]

    flt_usr.each do |usr|
      first_names << usr.split.first
      last_names << usr.split.second
    end
    # first_names = ["Yogesh", "Admin"]
    # last_names = ["Sutar", "admin"]

    pp "========================"
    pp first_names
    pp "------------"
    pp last_names
    pp User.where(first_name: first_names, last_name: last_names).to_sql
    user_arr = User.where(first_name: first_names, last_name: last_names)   # Active record relation
    if user_arr.present?
      user_arr.each do |user|
        if user.is_active == true
          SendCommentNotificationJob.perform_later(user, self)
        else
          errors.add(:base, "User is not active")
          return
        end
      end
    else
      puts "User not found"
      return
    end
  end

  def prevent_update
    errors.add(:base, "Cannot update comment")
    throw(:abort)
  end

  def prevent_destroy
    errors.add(:base, "Cannot delete comment")
    throw(:abort)
  end

  def strip_params
    self.content = content&.strip
  end
end
