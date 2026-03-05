class User < ApplicationRecord
  include Uppercaseable

  # Include default devise modules. Others available are:
  # :confirmable, :lockable, :timeoutable, :trackable and :omniauthable
  devise :database_authenticatable, :registerable,
         :recoverable, :rememberable, :validatable,
         authentication_keys: [:username]

  # Customize Devise to use username instead of email
  validates :username, presence: true, uniqueness: { case_sensitive: false }
  validates :name, presence: true
  validates :email, presence: true, uniqueness: { case_sensitive: false }

  # Override Devise's email requirement
  # Note: email is now required but we still use username for authentication
  def email_required?
    true
  end

  def email_changed?
    super
  end

  def will_save_change_to_email?
    super
  end

  # Override Devise's find_for_authentication to use username
  def self.find_for_database_authentication(warden_conditions)
    conditions = warden_conditions.dup
    if username = conditions.delete(:username)
      where(conditions).where(["lower(username) = :value", { value: username.downcase }]).first
    elsif conditions.has_key?(:username)
      where(conditions).first
    end
  end

  # Helper methods
  def admin?
    is_admin
  end

  def has_permission?(permission)
    return true if admin?
    permissions.is_a?(Array) && permissions.include?(permission.to_s)
  end
end
