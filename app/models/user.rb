class User < ApplicationRecord
  has_secure_password
  before_validation :downcase_email
  before_validation :downcase_city
  before_validation :strip_params
  has_many :tickets
  has_many :otps
  # has_many :comments


  # validate :emai_validationa
  
  enum :role, {
    user: "user",
    agent: "agent",
    admin: "admin"
  }, default: "user", validate: true

  enum :city, { 
    "solapur": "sur", 
    "pune": "pune", 
    "mumbai": "mumbai", 
    "kolkata": "kok", 
    "bengaluru": "bgr", 
    "chennai": "che",
    "hyderabad": "hyd"
  }, validate: true

  enum :state, {
    "maharashtra": "MH",
    "west bengal": "WB",
    "karnataka": "KA",
    "tamil nadu": "TN",
    "telangana": "TG"
  }, validate: true

  validates :first_name, presence: true, format: { with: /\A[a-zA-Z\s]+\z/, message: "only allows letters and spaces" }, length: { maximum: 25 }, on: :create
  validates :last_name, presence: true, format: { with: /\A[a-zA-Z\s]+\z/, message: "only allows letters and spaces" }, length: { maximum: 25 }, on: :create
  validates :mobile_no, presence: true, uniqueness: true, length: { is: 10 }, numericality: true
  validates :email, presence: true, uniqueness: true, format: { with: /\A([^@\s]+)@((?:[-a-z0-9]+\.)+[a-z]{2,})\z/i }, on: :create
  validates :additional_email, presence: true, format: { with: /\A([^@\s]+)@((?:[-a-z0-9]+\.)+[a-z]{2,})\z/i }, on: :create


  validates :password, length: { minimum: 8 }, presence: true, on: :create
  validates :city, presence: true, on: :create
  validates :state, presence: true, on: :create

  def downcase_email
    self.email = email&.downcase
    self.additional_email = additional_email&.downcase
  end

  def downcase_city
    self.city = city&.downcase
    self.state = state&.downcase
  end

  def strip_params
    self.first_name = first_name&.strip
    self.last_name = last_name&.strip
    self.email = email&.strip
    self.mobile_no = mobile_no&.strip
    self.city = city&.strip
    self.additional_email = additional_email&.strip
  end

  # Checking present roles
  # def is_admin?
  #   self.role == "admin"
  # end

  # def is_agent?
  #   self.role == "agent"
  # end
  
  # def is_user?
  #   self.role == "user"
  # end

  # private

  # def emai_validationa
  #   if email.present? && !email.match?(/\A[a-zA-Z0-9]/)
  #   errors.add(:email, "cannot start with a special character or space")
  #  end
  # end

  # def generate_otp
  #   self.otp = rand(1000..9999)
  #   self.otp_timestamp = Time.current
  #   save!
  # end

  # def valid_otp(input_otp)
  #   unless self.otp == input_otp # && self.otp_timestamp > 10.minutes.ago
  #     false
  #     return
  #   end
  #   true
  # end

end
