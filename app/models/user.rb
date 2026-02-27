class User < ApplicationRecord
    has_secure_password
    before_validation :downcase_email
     has_many :tickets
    
    enum :role, {
        user: "user",
        agent: "agent",
        admin: "admin"
    }, default: "user"

    validates :name, presence: true, format: { with: /\A[a-zA-Z0-9_][a-zA-Z0-9 ]+\z/, message: "name cant start with space and special character  allow onl" }, length: { maximum: 50 }
    validates :mobile_no, presence: true, length: { is: 10 }, numericality: true
    validates :email, presence: true, uniqueness: true, format: { with: /\A([^@\s]+)@((?:[-a-z0-9]+\.)+[a-z]{2,})\z/i }, on: :create
    validates :password, length: { in: 8..12, message: "Passoword should be between 8 to 12 characters" }, presence: true, on: :create
    validates :city, format: { with: /\A[a-zA-Z0-9][a-zA-Z0-9 ]+\z/, message: "only allows letters and spaces" }, length: { maximum: 50 }
    
    def downcase_email
      self.email = email.downcase
    end

    # scope = by_agent, ->(params).where{role: set_agent_params[:role]}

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
