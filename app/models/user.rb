class User < ApplicationRecord
    has_secure_password
    before_save :downcase_email
     has_many :tickets
    
    enum :role, {
        user: "user",
        agent: "agent",
        admin: "admin"
    }, default: "user"

    validates :name, presence: true, format: { with: /\A[a-zA-Z\s]+\z/, message: "only allows letters and spaces" }, length: { maximum: 50 }
    validates :mobile_no, presence: true, length: { is: 10 }, numericality: true
       validates :email, presence: true, uniqueness: true,
                   format: { with: /\A[a-zA-Z0-9.\-_]+@[a-zA-Z0-9\-.]+\.[a-zA-Z]+\z/,
                    message: "only allows letters, numbers, dots, hyphens, and underscores" }, if: :will_save_change_to_email?

    # validates :email, presence: true, uniqueness: true, format: { with: /\A([^@\s]+)@((?:[-a-z0-9]+\.)+[a-z]{2,})\z/i }
    validates :password, length: { in: 8..12 , message: "password must be in range 8 to 12 "}, on: :create
    validates :city, format: { with: /\A[a-zA-Z\s]+\z/, message: "only allows letters and spaces" }, length: { maximum: 50 }
    
    def downcase_email
      self.email = email.downcase 
    end

    # Checking present roles
    def is_admin?
        self.role == "admin"
    end

    def is_agent?
        self.role == "agent"
    end

    def is_user?
        self.role == "user"
    end
end
