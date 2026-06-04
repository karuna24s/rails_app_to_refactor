# frozen_string_literal: true

class User < ApplicationRecord
  # Praise: This is a good example of how to use the has_many and has_one relationships to avoid duplicate queries and keep the code DRY and adding dependent: :destroy to avoid orphaned records.
  has_many :todo_lists, dependent: :destroy, inverse_of: :user
  has_many :todos, through: :todo_lists

  has_one :default_todo_list, ->(user) { user.todo_lists.default }, class_name: 'TodoList'

  validates :name, presence: true
  validates :email, presence: true, format: URI::MailTo::EMAIL_REGEXP, uniqueness: true
  validates :token, presence: true, length: { is: 36 }, uniqueness: true
  validates :password_digest, presence: true, length: { is: 64 }

  # after_create :create_default_todo_list
  # after_commit :send_welcome_email, on: :create

  private
  # Suggestion: we should add error handling to the create_default_todo_list method to avoid orphaned records.
    # def create_default_todo_list
    #   # todo_lists.create!(title: 'Default', default: true)
    # end
# Suggesstion: Use a background job to send the welcome email or use a queuing system like Sidekiq or Resque to send the email asynchronously or use a service object to send the email.
    # def send_welcome_email
    #   UserMailer.with(user: self).welcome.deliver_later
    # end
end
